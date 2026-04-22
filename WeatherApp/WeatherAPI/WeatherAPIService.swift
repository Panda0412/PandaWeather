//
//  WeatherAPIService.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 06.04.2026.
//

import Foundation

// MARK: - Public API

final class WeatherAPIService {

    private let apiKey: String = "fa8b3df74d4042b9aa7135114252304"
    private let baseURL: String = "https://api.weatherapi.com/v1"
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws
        -> CurrentWeatherResponse
    {
        guard
            let url = buildURL(
                endpoint: "current.json",
                lat: latitude,
                lon: longitude
            )
        else {
            throw WeatherAPIError.invalidURL
        }

        let data = try await performRequest(url: url)
        return try parseCurrentResponse(data)
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws
        -> ForecastResponse
    {
        guard
            let url = buildURL(
                endpoint: "forecast.json",
                lat: latitude,
                lon: longitude,
                days: 3
            )
        else {
            throw WeatherAPIError.invalidURL
        }

        let data = try await performRequest(url: url)
        return try parseForecastResponse(data)
    }

    func fetchWeather(latitude: Double, longitude: Double) async throws
        -> WeatherResponse
    {
        async let current = fetchCurrentWeather(
            latitude: latitude,
            longitude: longitude
        )
        async let forecast = fetchForecast(
            latitude: latitude,
            longitude: longitude
        )

        let (c, f) = try await (current, forecast)

        return WeatherResponse(
            location: c.location,
            current: c.current,
            hourlyForecast: f.hourlyForecast,
            dailyForecast: f.dailyForecast
        )
    }
}

// MARK: - Networking

extension WeatherAPIService {

    fileprivate func buildURL(
        endpoint: String,
        lat: Double,
        lon: Double,
        days: Int? = nil
    ) -> URL? {
        var components = URLComponents(string: "\(baseURL)/\(endpoint)")

        var items: [URLQueryItem] = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "q", value: "\(lat),\(lon)"),
            URLQueryItem(name: "aqi", value: "no"),
            URLQueryItem(name: "alerts", value: "no"),
        ]
        if let days {
            items.append(URLQueryItem(name: "days", value: "\(days)"))
        }

        components?.queryItems = items
        return components?.url
    }

    fileprivate func performRequest(url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)

        if let http = response as? HTTPURLResponse,
            !(200..<300).contains(http.statusCode)
        {
            throw WeatherAPIError.httpError(statusCode: http.statusCode)
        }

        return data
    }
}

// MARK: - Parsing

extension WeatherAPIService {

    fileprivate func parseRoot(_ data: Data) throws -> [String: Any] {
        guard
            let root = try JSONSerialization.jsonObject(with: data)
                as? [String: Any]
        else {
            throw WeatherAPIError.decodingError("Root is not a JSON object.")
        }

        if let errorObj = root["error"] as? [String: Any],
            let code = errorObj["code"] as? Int,
            let message = errorObj["message"] as? String
        {
            throw WeatherAPIError.apiError(code: code, message: message)
        }

        return root
    }

    fileprivate func parseCurrentResponse(_ data: Data) throws
        -> CurrentWeatherResponse
    {
        let root = try parseRoot(data)

        guard
            let locationDict = root["location"] as? [String: Any],
            let currentDict = root["current"] as? [String: Any]
        else {
            throw WeatherAPIError.decodingError(
                "Missing 'location' or 'current' key."
            )
        }

        return CurrentWeatherResponse(
            location: try parseLocation(locationDict),
            current: try parseCurrent(currentDict)
        )
    }

    fileprivate func parseForecastResponse(_ data: Data) throws
        -> ForecastResponse
    {
        let root = try parseRoot(data)

        guard
            let locationDict = root["location"] as? [String: Any],
            let forecastDict = root["forecast"] as? [String: Any],
            let forecastDays = forecastDict["forecastday"] as? [[String: Any]]
        else {
            throw WeatherAPIError.decodingError(
                "Missing 'location' or 'forecast' key."
            )
        }

        let hourlyForecast = try Array(forecastDays.prefix(2)).map {
            try parseDayHourly($0)
        }
        let dailyForecast = try forecastDays.map { try parseDaily($0) }

        return ForecastResponse(
            location: try parseLocation(locationDict),
            hourlyForecast: hourlyForecast,
            dailyForecast: dailyForecast
        )
    }

    fileprivate func parseLocation(_ d: [String: Any]) throws -> WeatherLocation
    {
        guard
            let name = d["name"] as? String,
            let lat = d["lat"] as? Double,
            let lon = d["lon"] as? Double
        else { throw WeatherAPIError.decodingError("Invalid location object.") }

        return WeatherLocation(
            name: name,
            latitude: lat,
            longitude: lon
        )
    }

    fileprivate func parseCurrent(_ d: [String: Any]) throws -> CurrentWeather {
        guard
            let tempC = d["temp_c"] as? Double,
            let tempF = d["temp_f"] as? Double,
            let feelsC = d["feelslike_c"] as? Double,
            let feelsF = d["feelslike_f"] as? Double,
            let condDict = d["condition"] as? [String: Any],
            let windKph = d["wind_kph"] as? Double,
            let windMph = d["wind_mph"] as? Double,
            let windDir = d["wind_dir"] as? String,
            let windDeg = d["wind_degree"] as? Int,
            let humidity = d["humidity"] as? Int,
            let visKm = d["vis_km"] as? Double,
            let uv = d["uv"] as? Double,
            let isDayInt = d["is_day"] as? Int
        else {
            throw WeatherAPIError.decodingError(
                "Invalid current weather object."
            )
        }

        return CurrentWeather(
            tempC: tempC,
            tempF: tempF,
            feelsLikeC: feelsC,
            feelsLikeF: feelsF,
            condition: try parseCondition(condDict),
            windKph: windKph,
            windMph: windMph,
            windDir: windDir,
            windDegree: windDeg,
            humidity: humidity,
            visKm: visKm,
            uvIndex: uv,
            isDay: isDayInt == 1
        )
    }

    fileprivate func parseDayHourly(_ d: [String: Any]) throws
        -> DayHourlyForecast
    {
        guard
            let date = d["date"] as? String,
            let hours = d["hour"] as? [[String: Any]]
        else {
            throw WeatherAPIError.decodingError("Invalid forecastday (hourly).")
        }

        return DayHourlyForecast(
            date: date,
            hours: try hours.map { try parseHour($0) }
        )
    }

    fileprivate func parseHour(_ d: [String: Any]) throws -> HourlyWeather {
        guard
            let time = d["time"] as? String,
            let tempC = d["temp_c"] as? Double,
            let tempF = d["temp_f"] as? Double,
            let condDict = d["condition"] as? [String: Any],
            let windKph = d["wind_kph"] as? Double,
            let windDir = d["wind_dir"] as? String,
            let humidity = d["humidity"] as? Int,
            let rainChance = d["chance_of_rain"] as? Int,
            let visKm = d["vis_km"] as? Double,
            let uv = d["uv"] as? Double,
            let isDayInt = d["is_day"] as? Int
        else { throw WeatherAPIError.decodingError("Invalid hour object.") }

        return HourlyWeather(
            time: time,
            tempC: tempC,
            tempF: tempF,
            condition: try parseCondition(condDict),
            windKph: windKph,
            windDir: windDir,
            humidity: humidity,
            chanceOfRain: rainChance,
            visKm: visKm,
            uvIndex: uv,
            isDay: isDayInt == 1
        )
    }

    fileprivate func parseDaily(_ d: [String: Any]) throws -> DailyForecast {
        guard
            let date = d["date"] as? String,
            let dayDict = d["day"] as? [String: Any]
        else {
            throw WeatherAPIError.decodingError("Invalid forecastday (daily).")
        }

        guard
            let maxC = dayDict["maxtemp_c"] as? Double,
            let maxF = dayDict["maxtemp_f"] as? Double,
            let minC = dayDict["mintemp_c"] as? Double,
            let minF = dayDict["mintemp_f"] as? Double,
            let rainChance = dayDict["daily_chance_of_rain"] as? Int,
            let condDict = dayDict["condition"] as? [String: Any],
            let uv = dayDict["uv"] as? Double
        else {
            throw WeatherAPIError.decodingError("Invalid day/astro object.")
        }

        return DailyForecast(
            date: date,
            maxTempC: maxC,
            maxTempF: maxF,
            minTempC: minC,
            minTempF: minF,
            chanceOfRain: rainChance,
            condition: try parseCondition(condDict),
            uvIndex: uv,
        )
    }

    fileprivate func parseCondition(_ d: [String: Any]) throws
        -> WeatherCondition
    {
        guard
            let text = d["text"] as? String,
            let icon = d["icon"] as? String
        else {
            throw WeatherAPIError.decodingError("Invalid condition object.")
        }

        return WeatherCondition(text: text, iconURL: icon)
    }
}
