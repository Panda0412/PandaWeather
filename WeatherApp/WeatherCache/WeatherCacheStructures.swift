//
//  WeatherCacheStructures.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 13.04.2026.
//

struct CodableWeatherResponse: Codable {
    private let location: CodableLocation
    private let current: CodableCurrent
    private let hourlyForecast: [CodableDayHourly]
    private let dailyForecast: [CodableDaily]

    init(_ r: WeatherResponse) {
        location = CodableLocation(r.location)
        current = CodableCurrent(r.current)
        hourlyForecast = r.hourlyForecast.map { CodableDayHourly($0) }
        dailyForecast = r.dailyForecast.map { CodableDaily($0) }
    }

    func toWeatherResponse() -> WeatherResponse {
        WeatherResponse(
            location: location.toModel(),
            current: current.toModel(),
            hourlyForecast: hourlyForecast.map { $0.toModel() },
            dailyForecast: dailyForecast.map { $0.toModel() }
        )
    }
}

private struct CodableLocation: Codable {
    let name: String
    let latitude, longitude: Double

    init(_ m: WeatherLocation) {
        name = m.name
        latitude = m.latitude
        longitude = m.longitude
    }

    func toModel() -> WeatherLocation {
        WeatherLocation(
            name: name,
            latitude: latitude,
            longitude: longitude
        )
    }
}

private struct CodableCondition: Codable {
    let text, iconURL: String

    init(_ m: WeatherCondition) {
        text = m.text
        iconURL = m.iconURL
    }

    func toModel() -> WeatherCondition {
        WeatherCondition(text: text, iconURL: iconURL)
    }
}

private struct CodableCurrent: Codable {
    let tempC, tempF, feelsLikeC, feelsLikeF: Double
    let condition: CodableCondition
    let windKph, windMph: Double
    let windDir: String
    let windDegree: Int
    let humidity: Int
    let visKm, uvIndex: Double
    let isDay: Bool

    init(_ m: CurrentWeather) {
        tempC = m.tempC
        tempF = m.tempF
        feelsLikeC = m.feelsLikeC
        feelsLikeF = m.feelsLikeF
        condition = CodableCondition(m.condition)
        windKph = m.windKph
        windMph = m.windMph
        windDir = m.windDir
        windDegree = m.windDegree
        humidity = m.humidity
        visKm = m.visKm
        uvIndex = m.uvIndex
        isDay = m.isDay
    }

    func toModel() -> CurrentWeather {
        CurrentWeather(
            tempC: tempC,
            tempF: tempF,
            feelsLikeC: feelsLikeC,
            feelsLikeF: feelsLikeF,
            condition: condition.toModel(),
            windKph: windKph,
            windMph: windMph,
            windDir: windDir,
            windDegree: windDegree,
            humidity: humidity,
            visKm: visKm,
            uvIndex: uvIndex,
            isDay: isDay
        )
    }
}

private struct CodableHour: Codable {
    let time: String
    let tempC, tempF: Double
    let condition: CodableCondition
    let windKph: Double
    let windDir: String
    let humidity: Int
    let chanceOfRain: Int
    let visKm, uvIndex: Double
    let isDay: Bool

    init(_ m: HourlyWeather) {
        time = m.time
        tempC = m.tempC
        tempF = m.tempF
        condition = CodableCondition(m.condition)
        windKph = m.windKph
        windDir = m.windDir
        humidity = m.humidity
        chanceOfRain = m.chanceOfRain
        visKm = m.visKm
        uvIndex = m.uvIndex
        isDay = m.isDay
    }

    func toModel() -> HourlyWeather {
        HourlyWeather(
            time: time,
            tempC: tempC,
            tempF: tempF,
            condition: condition.toModel(),
            windKph: windKph,
            windDir: windDir,
            humidity: humidity,
            chanceOfRain: chanceOfRain,
            visKm: visKm,
            uvIndex: uvIndex,
            isDay: isDay
        )
    }
}

private struct CodableDayHourly: Codable {
    let date: String
    let hours: [CodableHour]

    init(_ m: DayHourlyForecast) {
        date = m.date
        hours = m.hours.map { CodableHour($0) }
    }

    func toModel() -> DayHourlyForecast {
        DayHourlyForecast(date: date, hours: hours.map { $0.toModel() })
    }
}

private struct CodableDaily: Codable {
    let date: String
    let maxTempC, maxTempF, minTempC, minTempF: Double
    let chanceOfRain: Int
    let condition: CodableCondition
    let uvIndex: Double

    init(_ m: DailyForecast) {
        date = m.date
        maxTempC = m.maxTempC
        maxTempF = m.maxTempF
        minTempC = m.minTempC
        minTempF = m.minTempF
        chanceOfRain = m.chanceOfRain
        condition = CodableCondition(m.condition)
        uvIndex = m.uvIndex
    }

    func toModel() -> DailyForecast {
        DailyForecast(
            date: date,
            maxTempC: maxTempC,
            maxTempF: maxTempF,
            minTempC: minTempC,
            minTempF: minTempF,
            chanceOfRain: chanceOfRain,
            condition: condition.toModel(),
            uvIndex: uvIndex,
        )
    }
}
