//
//  WeatherCardConstants.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 13.04.2026.
//

import UIKit

enum WeatherCardConstants {

    // MARK: - Colors

    enum Colors {
        static let primary: UIColor = .white
        static let secondary: UIColor = .white.withAlphaComponent(0.6)
        static let dimmed: UIColor = .white.withAlphaComponent(0.55)
        static let subtitle: UIColor = .white.withAlphaComponent(0.75)

        static let separator: UIColor = .white.withAlphaComponent(0.35)

        static let rain: UIColor = UIColor(
            red: 0.40,
            green: 0.80,
            blue: 1.00,
            alpha: 1
        )

        static let accentUV: UIColor = UIColor(
            red: 1.00,
            green: 0.78,
            blue: 0.25,
            alpha: 1
        )
        static let accentHumidity: UIColor = UIColor(
            red: 0.40,
            green: 0.80,
            blue: 1.00,
            alpha: 1
        )
        static let accentWind: UIColor = UIColor(
            red: 0.65,
            green: 0.90,
            blue: 0.75,
            alpha: 1
        )
        static let accentVisibility: UIColor = UIColor(
            red: 0.80,
            green: 0.70,
            blue: 1.00,
            alpha: 1
        )

        static let barCool: UIColor = UIColor(
            red: 0.35,
            green: 0.70,
            blue: 1.00,
            alpha: 1
        )
        static let barMild: UIColor = UIColor(
            red: 0.40,
            green: 0.88,
            blue: 0.60,
            alpha: 1
        )
        static let barWarm: UIColor = UIColor(
            red: 1.00,
            green: 0.80,
            blue: 0.20,
            alpha: 1
        )
        static let barHot: UIColor = UIColor(
            red: 1.00,
            green: 0.45,
            blue: 0.15,
            alpha: 1
        )
        static let barTrack: UIColor = .white.withAlphaComponent(0.18)
    }

    // MARK: - Fonts

    enum Fonts {
        static let label: UIFont = .systemFont(ofSize: 11, weight: .semibold)
        static let time: UIFont = .systemFont(ofSize: 13, weight: .semibold)
        static let timeNow: UIFont = .systemFont(ofSize: 13, weight: .bold)
        static let tempPrimary: UIFont = .systemFont(
            ofSize: 15,
            weight: .semibold
        )
        static let tempSecondary: UIFont = .systemFont(
            ofSize: 15,
            weight: .regular
        )
        static let dayName: UIFont = .systemFont(ofSize: 17, weight: .medium)
        static let subtitle: UIFont = .systemFont(ofSize: 13, weight: .regular)
        static let statValue: UIFont = .systemFont(
            ofSize: 28,
            weight: .semibold
        )
    }

    // MARK: - Offsets

    enum Offsets {
        static let cardTitleTop: CGFloat = 12
        static let horizontalInset: CGFloat = 16
        static let titleToSeparator: CGFloat = 10
        static let separatorHeight: CGFloat = 0.5
        static let tilePadding: CGFloat = 14
        static let cellPadding: CGFloat = 4
        static let cellInset: CGFloat = 10
        static let iconSize: CGFloat = 28
        static let iconToRain: CGFloat = 2
        static let gridSpacing: CGFloat = 12

        static let hourlyCellMinWidth: CGFloat = 52
        static let hourlyCellHeight: CGFloat = 108
        static let hourlyScrollViewTop: CGFloat = 22
        static let dailyContentTop: CGFloat = 10
        static let hourlyScrollViewInset: CGFloat = 12
        static let hourlyTimeToIcon: CGFloat = 6
        static let hourlyRainLabelHeight: CGFloat = 16

        static let dailyRowHeight: CGFloat = 52
        static let dailyDayLabelWidth: CGFloat = 96
        static let dailyIconStackWidth: CGFloat = 36
        static let dailyIconToLow: CGFloat = 8
        static let dailyTempLabelWidth: CGFloat = 32
        static let dailyBarPadding: CGFloat = 6
        static let dailyBarHeight: CGFloat = 6

        static let statIconSize: CGFloat = 14
        static let statIconToTitle: CGFloat = 5
        static let statTitleRowHeight: CGFloat = 18
        static let statTitleToValue: CGFloat = 8
        static let statValueHeight: CGFloat = 36
        static let statValueToSubtitle: CGFloat = 4
    }
}
