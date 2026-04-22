//
//  WeatherAPIError.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 06.04.2026.
//

import Foundation

enum WeatherAPIError: Error, LocalizedError {
    case invalidURL
    case httpError(statusCode: Int)
    case decodingError(String)
    case apiError(code: Int, message: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid request URL."
        case .httpError(let code):
            return "HTTP error: status \(code)"
        case .decodingError(let detail):
            return "Failed to parse response: \(detail)"
        case .apiError(let code, let msg):
            return "API error \(code): \(msg)"
        }
    }
}
