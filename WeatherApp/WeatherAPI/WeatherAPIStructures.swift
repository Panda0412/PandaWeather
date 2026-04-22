//
//  WeatherAPIStructures.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 06.04.2026.
//

import Foundation

struct CurrentWeatherResponse {
    let location: WeatherLocation
    let current: CurrentWeather
}

struct ForecastResponse {
    let location: WeatherLocation
    let hourlyForecast: [DayHourlyForecast]
    let dailyForecast: [DailyForecast]
}

struct WeatherResponse {
    let location: WeatherLocation
    let current: CurrentWeather
    let hourlyForecast: [DayHourlyForecast]
    let dailyForecast: [DailyForecast]
}

struct WeatherLocation {
    let name: String
    let latitude: Double
    let longitude: Double
}

struct WeatherCondition {
    let text: String
    let iconURL: String

    var httpsIconURL: URL? {
        let full = iconURL.hasPrefix("//") ? "https:" + iconURL : iconURL
        return URL(string: full)
    }
}

struct CurrentWeather {
    let tempC: Double
    let tempF: Double
    let feelsLikeC: Double
    let feelsLikeF: Double
    let condition: WeatherCondition
    let windKph: Double
    let windMph: Double
    let windDir: String
    let windDegree: Int
    let humidity: Int
    let visKm: Double
    let uvIndex: Double
    let isDay: Bool
}

struct DayHourlyForecast {
    let date: String
    let hours: [HourlyWeather]
}

struct HourlyWeather {
    let time: String
    let tempC: Double
    let tempF: Double
    let condition: WeatherCondition
    let windKph: Double
    let windDir: String
    let humidity: Int
    let chanceOfRain: Int
    let visKm: Double
    let uvIndex: Double
    let isDay: Bool
}

struct DailyForecast {
    let date: String
    let maxTempC: Double
    let maxTempF: Double
    let minTempC: Double
    let minTempF: Double
    let chanceOfRain: Int
    let condition: WeatherCondition
    let uvIndex: Double
}
