//
//  HourlyCardView.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 12.04.2026.
//

import SnapKit
import UIKit

private typealias C = WeatherCardConstants

// MARK: - Card

final class HourlyCardView: UIView {

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "HOURLY FORECAST"
        label.font = C.Fonts.label
        label.textColor = C.Colors.secondary
        return label
    }()

    private let separatorLayer: CALayer = {
        let layer = CALayer()
        layer.backgroundColor = C.Colors.separator.cgColor
        return layer
    }()

    private lazy var hourlyScrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        return scroll
    }()

    private lazy var stack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 4
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        applyBlurEffectStyle()

        addSubview(titleLabel)
        layer.addSublayer(separatorLayer)
        addSubview(hourlyScrollView)
        hourlyScrollView.addSubview(stack)

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(C.Offsets.cardTitleTop)
            make.leading.equalToSuperview().offset(C.Offsets.horizontalInset)
        }

        hourlyScrollView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(
                C.Offsets.hourlyScrollViewTop
            )
            make.leading.trailing.bottom.equalToSuperview().inset(
                C.Offsets.hourlyScrollViewInset
            )
            make.height.equalTo(C.Offsets.hourlyCellHeight)
        }

        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        separatorLayer.frame = CGRect(
            x: C.Offsets.horizontalInset,
            y: titleLabel.frame.maxY + C.Offsets.titleToSeparator,
            width: bounds.width - C.Offsets.horizontalInset * 2,
            height: C.Offsets.separatorHeight
        )
    }

    func configure(with items: [HourlyDisplayItem]) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        items.forEach { item in
            let cell = HourlyCell()
            cell.configure(with: item)
            stack.addArrangedSubview(cell)
        }
    }
}

// MARK: - Cell

private final class HourlyCell: UIView {

    private lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.time
        label.textColor = C.Colors.primary.withAlphaComponent(0.9)
        label.textAlignment = .center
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
        label.textAlignment = .center
        return label
    }()

    private lazy var tempLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.tempPrimary
        label.textColor = C.Colors.primary
        label.textAlignment = .center
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        [timeLabel, iconView, rainLabel, tempLabel].forEach { addSubview($0) }

        snp.makeConstraints { make in
            make.width.greaterThanOrEqualTo(C.Offsets.hourlyCellMinWidth)
        }

        timeLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(C.Offsets.cellPadding)
            make.leading.trailing.equalToSuperview().inset(C.Offsets.cellInset)
            make.centerX.equalToSuperview()
        }

        iconView.snp.makeConstraints { make in
            make.top.equalTo(timeLabel.snp.bottom).offset(
                C.Offsets.hourlyTimeToIcon
            )
            make.centerX.equalToSuperview()
            make.size.equalTo(C.Offsets.iconSize)
        }

        rainLabel.snp.makeConstraints { make in
            make.top.equalTo(iconView.snp.bottom).offset(C.Offsets.iconToRain)
            make.centerX.equalToSuperview()
            make.height.equalTo(C.Offsets.hourlyRainLabelHeight)
        }

        tempLabel.snp.makeConstraints { make in
            make.top.equalTo(rainLabel.snp.bottom).offset(C.Offsets.iconToRain)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-C.Offsets.cellPadding)
        }
    }

    func configure(with item: HourlyDisplayItem) {
        timeLabel.text = item.time
        tempLabel.text = item.temperature
        rainLabel.text = item.chanceOfRain ?? ""
        timeLabel.font = item.isNow ? C.Fonts.timeNow : C.Fonts.time
        iconView.image = nil

        if let url = item.conditionIconURL {
            loadImage(url: url, into: iconView)
        }
    }
}
