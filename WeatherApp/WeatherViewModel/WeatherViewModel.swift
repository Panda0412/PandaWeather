//
//  WeatherViewModel.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 06.04.2026.
//

import Foundation

enum WeatherViewState {
    case loading
    case loaded(WeatherDisplayModel)
    case offlineCache(WeatherDisplayModel, cachedAt: Date)
    case error(String)
}

@MainActor
final class WeatherViewModel {

    var onStateChange: ((WeatherViewState) -> Void)?

    private let service: WeatherAPIService
    private let cache: WeatherCache = .shared

    private(set) var useCelsius: Bool {
        didSet {
            UserDefaults.standard.set(useCelsius, forKey: "useCelsius")
        }
    }

    private(set) var state: WeatherViewState = .loading {
        didSet { onStateChange?(state) }
    }

    private var lastResponse: WeatherResponse?
    private var lastLatitude: Double = 0
    private var lastLongitude: Double = 0

    private var loadTask: Task<Void, Never>?

    private lazy var dateStringFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private lazy var dayNameFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }()

    init(service: WeatherAPIService) {
        self.service = service

        if UserDefaults.standard.object(forKey: "useCelsius") != nil {
            self.useCelsius = UserDefaults.standard.bool(forKey: "useCelsius")
        } else {
            self.useCelsius = true
        }
    }

    func loadWeather(latitude: Double, longitude: Double) {
        lastLatitude = latitude
        lastLongitude = longitude
        loadTask?.cancel()
        state = .loading

        loadTask = Task {
            do {
                let response = try await service.fetchWeather(
                    latitude: latitude,
                    longitude: longitude
                )
                guard !Task.isCancelled else { return }

                cache.save(response, latitude: latitude, longitude: longitude)
                lastResponse = response
                state = .loaded(buildDisplayModel(from: response))
            } catch {
                guard !Task.isCancelled, !(error is CancellationError) else {
                    return
                }

                let isConnectivityError = Self.isNetworkError(error)

                if isConnectivityError,
                    let cached = cache.load(
                        latitude: latitude,
                        longitude: longitude
                    )
                {
                    lastResponse = cached.response
                    state = .offlineCache(
                        buildDisplayModel(from: cached.response),
                        cachedAt: cached.savedAt
                    )
                } else {
                    state = .error(error.localizedDescription)
                }
            }
        }
    }

    func toggleUnits() {
        useCelsius = !useCelsius
        guard let response = lastResponse else { return }

        switch state {
        case .offlineCache(_, let cachedAt):
            state = .offlineCache(
                buildDisplayModel(from: response),
                cachedAt: cachedAt
            )
        default:
            state = .loaded(buildDisplayModel(from: response))
        }
    }

    func refresh() {
        guard lastLatitude != 0 && lastLongitude != 0 else { return }
        loadWeather(latitude: lastLatitude, longitude: lastLongitude)
    }
}

extension WeatherViewModel {

    fileprivate func buildDisplayModel(from response: WeatherResponse)
        -> WeatherDisplayModel
    {
        let current = buildCurrentDisplay(
            current: response.current,
            daily: response.dailyForecast.first
        )
        let hourly = buildHourlyItems(from: response.hourlyForecast)

        let overallMin =
            response.dailyForecast
            .map { useCelsius ? $0.minTempC : $0.minTempF }.min() ?? 0
        let overallMax =
            response.dailyForecast
            .map { useCelsius ? $0.maxTempC : $0.maxTempF }.max() ?? 0

        let daily = response.dailyForecast.enumerated().map { index, day in
            buildDailyItem(
                from: day,
                index: index,
                overallMin: overallMin,
                overallMax: overallMax
            )
        }

        return WeatherDisplayModel(
            locationName: response.location.name,
            current: current,
            hourlyItems: hourly,
            dailyItems: daily
        )
    }

    fileprivate func buildCurrentDisplay(
        current: CurrentWeather,
        daily: DailyForecast?
    ) -> CurrentDisplayModel {
        let temp = useCelsius ? current.tempC : current.tempF
        let feels = useCelsius ? current.feelsLikeC : current.feelsLikeF
        let high =
            useCelsius ? (daily?.maxTempC ?? temp) : (daily?.maxTempF ?? temp)
        let low =
            useCelsius ? (daily?.minTempC ?? temp) : (daily?.minTempF ?? temp)
        let windSpeed = useCelsius ? current.windKph : current.windMph
        let windUnit = useCelsius ? "km/h" : "mph"
        let visUnit = useCelsius ? "km" : "mi"
        let vis = useCelsius ? current.visKm : current.visKm * 0.621371

        return CurrentDisplayModel(
            temperature: " \(formatTemp(temp))",
            feelsLike: " Feels like \(formatTemp(feels))",
            conditionText: current.condition.text,
            high: "Max: \(formatTemp(high))",
            low: "Min: \(formatTemp(low))",
            humidity: "\(current.humidity)%",
            windSpeed: "\(Int(windSpeed)) \(windUnit)",
            windDirection: current.windDir,
            windDegree: current.windDegree,
            uvIndex: "\(Int(current.uvIndex))",
            uvLabel: uvLabel(for: current.uvIndex),
            visibility: String(format: "%.0f \(visUnit)", vis),
            isDay: current.isDay
        )
    }

    fileprivate func buildHourlyItems(from days: [DayHourlyForecast])
        -> [HourlyDisplayItem]
    {
        let now = Date()
        let calendar = Calendar.current
        let currentHour = calendar.component(.hour, from: now)
        let todayString = formatDateString(from: now)
        var foundCurrent = false

        return days.flatMap { day in
            day.hours.compactMap { hour in
                let isToday = day.date == todayString
                let hourNum = extractHour(from: hour.time)

                if isToday && hourNum < currentHour { return nil }

                let isNow: Bool
                if isToday && hourNum == currentHour && !foundCurrent {
                    isNow = true
                    foundCurrent = true
                } else {
                    isNow = false
                }

                let timeLabel =
                    isNow ? "Now" : String(format: "%02d:00", hourNum)
                let rain = hour.chanceOfRain > 0 ? "\(hour.chanceOfRain)%" : nil
                let temp = useCelsius ? hour.tempC : hour.tempF

                return HourlyDisplayItem(
                    time: timeLabel,
                    temperature: formatTemp(temp),
                    conditionIconURL: hour.condition.httpsIconURL,
                    chanceOfRain: rain,
                    isNow: isNow
                )
            }
        }
    }

    fileprivate func buildDailyItem(
        from day: DailyForecast,
        index: Int,
        overallMin: Double,
        overallMax: Double
    ) -> DailyDisplayItem {
        let high = useCelsius ? day.maxTempC : day.maxTempF
        let low = useCelsius ? day.minTempC : day.minTempF
        let rain = day.chanceOfRain > 0 ? "\(day.chanceOfRain)%" : nil

        let dayName: String
        switch index {
        case 0: dayName = "Today"
        case 1: dayName = "Tomorrow"
        default:
            if let date = dateStringFormatter.date(from: day.date) {
                dayName = dayNameFormatter.string(from: date)
            } else {
                dayName = day.date
            }
        }

        return DailyDisplayItem(
            dayName: dayName,
            conditionIconURL: day.condition.httpsIconURL,
            high: formatTemp(high),
            low: formatTemp(low),
            chanceOfRain: rain,
            tempRangeMin: low,
            tempRangeMax: high,
            overallMin: overallMin,
            overallMax: overallMax
        )
    }

    fileprivate func formatTemp(_ value: Double) -> String {
        "\(Int(value.rounded()))°"
    }

    fileprivate func formatDateString(from date: Date) -> String {
        dateStringFormatter.string(from: date)
    }

    fileprivate func extractHour(from timeString: String) -> Int {
        let parts = timeString.split(separator: " ")
        guard parts.count == 2 else { return 0 }
        return Int(parts[1].split(separator: ":").first ?? "0") ?? 0
    }

    fileprivate func uvLabel(for index: Double) -> String {
        switch index {
        case 0..<3: return "Low"
        case 3..<6: return "Moderate"
        case 6..<8: return "High"
        case 8..<11: return "Very High"
        default: return "Extreme"
        }
    }

    private static func isNetworkError(_ error: Error) -> Bool {
        if error is WeatherAPIError { return false }

        let nsError = error as NSError
        let connectivityCodes: Set<Int> = [
            NSURLErrorNotConnectedToInternet,
            NSURLErrorNetworkConnectionLost,
            NSURLErrorTimedOut,
            NSURLErrorCannotConnectToHost,
            NSURLErrorCannotFindHost,
            NSURLErrorDNSLookupFailed,
            NSURLErrorInternationalRoamingOff,
            NSURLErrorCallIsActive,
            NSURLErrorDataNotAllowed,
        ]

        return nsError.domain == NSURLErrorDomain
            && connectivityCodes.contains(nsError.code)
    }
}
