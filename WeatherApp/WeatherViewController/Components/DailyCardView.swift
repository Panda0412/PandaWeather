//
//  DailyCardView.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 12.04.2026.
//

import SnapKit
import UIKit

private typealias C = WeatherCardConstants

// MARK: - Card

final class DailyCardView: UIView {

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "3-DAY FORECAST"
        label.font = C.Fonts.label
        label.textColor = C.Colors.secondary
        return label
    }()

    private let headerSeparatorLayer: CALayer = {
        let layer = CALayer()
        layer.backgroundColor = C.Colors.separator.cgColor
        return layer
    }()

    private lazy var rowStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        return stack
    }()

    private var rowSeparatorLayers: [CALayer] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        applyBlurEffectStyle()

        addSubview(titleLabel)
        layer.addSublayer(headerSeparatorLayer)
        addSubview(rowStack)

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(C.Offsets.cardTitleTop)
            make.leading.equalToSuperview().offset(C.Offsets.horizontalInset)
        }

        rowStack.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(
                C.Offsets.dailyContentTop
            )
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        headerSeparatorLayer.frame = CGRect(
            x: C.Offsets.horizontalInset,
            y: titleLabel.frame.maxY + C.Offsets.titleToSeparator,
            width: bounds.width - C.Offsets.horizontalInset * 2,
            height: C.Offsets.separatorHeight
        )

        let rows = rowStack.arrangedSubviews.filter { $0 is DailyRow }
        for (i, sepLayer) in rowSeparatorLayers.enumerated() {
            guard i < rows.count - 1 else { break }
            let rowMaxY = rowStack.frame.minY + rows[i].frame.maxY
            sepLayer.frame = CGRect(
                x: C.Offsets.horizontalInset,
                y: rowMaxY,
                width: bounds.width - C.Offsets.horizontalInset * 2,
                height: C.Offsets.separatorHeight
            )
        }
    }

    func configure(with items: [DailyDisplayItem]) {
        rowStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        rowSeparatorLayers.forEach { $0.removeFromSuperlayer() }
        rowSeparatorLayers.removeAll()

        items.enumerated().forEach { index, item in
            let row = DailyRow()
            row.configure(with: item)
            rowStack.addArrangedSubview(row)

            if index < items.count - 1 {
                let sepLayer = CALayer()
                sepLayer.backgroundColor = C.Colors.separator.cgColor
                layer.addSublayer(sepLayer)
                rowSeparatorLayers.append(sepLayer)
            }
        }
    }
}

// MARK: - Row

private final class DailyRow: UIView {

    private lazy var dayLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.dayName
        label.textColor = C.Colors.primary
        return label
    }()

    private lazy var iconView: UIImageView = {
        let icon = UIImageView()
        icon.contentMode = .scaleAspectFit
        return icon
    }()

    private lazy var rainLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.label
        label.textColor = C.Colors.rain
        return label
    }()

    private lazy var lowLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.tempSecondary
        label.textColor = C.Colors.dimmed
        label.textAlignment = .right
        return label
    }()

    private lazy var barView = TempRangeBarView()

    private lazy var highLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.tempPrimary
        label.textColor = C.Colors.primary
        return label
    }()

    private lazy var iconStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [iconView, rainLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = C.Offsets.iconToRain
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        [dayLabel, iconStack, lowLabel, barView, highLabel].forEach {
            addSubview($0)
        }

        snp.makeConstraints { make in
            make.height.equalTo(C.Offsets.dailyRowHeight)
        }

        dayLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(C.Offsets.horizontalInset)
            make.centerY.equalToSuperview()
            make.width.equalTo(C.Offsets.dailyDayLabelWidth)
        }

        iconStack.snp.makeConstraints { make in
            make.leading.equalTo(dayLabel.snp.trailing)
            make.centerY.equalToSuperview()
            make.width.equalTo(C.Offsets.dailyIconStackWidth)
        }

        iconView.snp.makeConstraints { make in
            make.size.equalTo(C.Offsets.iconSize)
        }

        lowLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconStack.snp.trailing).offset(
                C.Offsets.dailyIconToLow
            )
            make.centerY.equalToSuperview()
            make.width.equalTo(C.Offsets.dailyTempLabelWidth)
        }

        highLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-C.Offsets.horizontalInset)
            make.centerY.equalToSuperview()
            make.width.equalTo(C.Offsets.dailyTempLabelWidth)
        }

        barView.snp.makeConstraints { make in
            make.leading.equalTo(lowLabel.snp.trailing).offset(
                C.Offsets.dailyBarPadding
            )
            make.trailing.equalTo(highLabel.snp.leading).offset(
                -C.Offsets.dailyBarPadding
            )
            make.centerY.equalToSuperview()
            make.height.equalTo(C.Offsets.dailyBarHeight)
        }
    }

    func configure(with item: DailyDisplayItem) {
        dayLabel.text = item.dayName
        lowLabel.text = item.low
        highLabel.text = item.high
        rainLabel.text = item.chanceOfRain ?? ""
        rainLabel.isHidden = item.chanceOfRain == nil
        iconView.image = nil

        if let url = item.conditionIconURL {
            loadImage(url: url, into: iconView)
        }

        let range = item.overallMax - item.overallMin
        let low = range > 0 ? (item.tempRangeMin - item.overallMin) / range : 0
        let high = range > 0 ? (item.tempRangeMax - item.overallMin) / range : 1

        barView.setRange(low: CGFloat(low), high: CGFloat(high))
    }
}

// MARK: - RangeBar

private final class TempRangeBarView: UIView {

    private let trackLayer = CALayer()
    private let gradientLayer = CAGradientLayer()
    private let maskLayer = CALayer()

    private var lowFraction: CGFloat = 0
    private var highFraction: CGFloat = 1

    override init(frame: CGRect) {
        super.init(frame: frame)

        trackLayer.backgroundColor = C.Colors.barTrack.cgColor
        trackLayer.cornerRadius = 3

        gradientLayer.colors = [
            C.Colors.barCool.cgColor,
            C.Colors.barMild.cgColor,
            C.Colors.barWarm.cgColor,
            C.Colors.barHot.cgColor,
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)

        maskLayer.backgroundColor = UIColor.white.cgColor
        maskLayer.cornerRadius = 3
        gradientLayer.mask = maskLayer

        layer.addSublayer(trackLayer)
        layer.addSublayer(gradientLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func setRange(low: CGFloat, high: CGFloat) {
        lowFraction = low
        highFraction = high
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        trackLayer.frame = bounds
        gradientLayer.frame = bounds
        maskLayer.frame = CGRect(
            x: bounds.width * lowFraction,
            y: 0,
            width: bounds.width * (highFraction - lowFraction),
            height: bounds.height
        )
    }
}
