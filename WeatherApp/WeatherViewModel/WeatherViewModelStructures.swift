//
//  ViewModelStructures.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 06.04.2026.
//

import Foundation

struct WeatherDisplayModel {
    let locationName: String
    let current: CurrentDisplayModel
    let hourlyItems: [HourlyDisplayItem]
    let dailyItems: [DailyDisplayItem]
}

struct CurrentDisplayModel {
    let temperature: String
    let feelsLike: String
    let conditionText: String
    let high: String
    let low: String
    let humidity: String
    let windSpeed: String
    let windDirection: String
    let windDegree: Int
    let uvIndex: String
    let uvLabel: String
    let visibility: String
    let isDay: Bool
}

struct HourlyDisplayItem {
    let time: String
    let temperature: String
    let conditionIconURL: URL?
    let chanceOfRain: String?
    let isNow: Bool
}

struct DailyDisplayItem {
    let dayName: String
    let conditionIconURL: URL?
    let high: String
    let low: String
    let chanceOfRain: String?
    let tempRangeMin: Double
    let tempRangeMax: Double
    let overallMin: Double
    let overallMax: Double
}
