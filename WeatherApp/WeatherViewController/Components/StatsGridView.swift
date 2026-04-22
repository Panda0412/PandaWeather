//
//  StatsGridView.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 12.04.2026.
//

import SnapKit
import UIKit

private typealias C = WeatherCardConstants

// MARK: - Grid

final class StatsGridView: UIView {

    private lazy var humidityTile = StatTileView()
    private lazy var windTile = StatTileView()
    private lazy var uvTile = StatTileView()
    private lazy var visibilityTile = StatTileView()

    private lazy var topRow: UIStackView = makeRow([humidityTile, windTile])
    private lazy var bottomRow: UIStackView = makeRow([uvTile, visibilityTile])

    private lazy var outerStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [topRow, bottomRow])
        stack.axis = .vertical
        stack.spacing = C.Offsets.gridSpacing
        stack.distribution = .fillEqually
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(outerStack)
        outerStack.snp.makeConstraints { $0.edges.equalToSuperview() }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func configure(with model: CurrentDisplayModel) {
        humidityTile.configure(
            icon: "humidity.fill",
            title: "HUMIDITY",
            value: model.humidity,
            subtitle: .none,
            accentColor: C.Colors.accentHumidity
        )

        windTile.configure(
            icon: "wind",
            title: "WIND",
            value: model.windSpeed,
            subtitle: .wind(
                direction: model.windDirection,
                degree: model.windDegree
            ),
            accentColor: C.Colors.accentWind
        )

        uvTile.configure(
            icon: "sun.max.fill",
            title: "UV INDEX",
            value: model.uvIndex,
            subtitle: .text(model.uvLabel),
            accentColor: C.Colors.accentUV
        )

        visibilityTile.configure(
            icon: "eye.fill",
            title: "VISIBILITY",
            value: model.visibility,
            subtitle: .none,
            accentColor: C.Colors.accentVisibility
        )
    }

    private func makeRow(_ tiles: [UIView]) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: tiles)
        stack.axis = .horizontal
        stack.spacing = C.Offsets.gridSpacing
        stack.distribution = .fillEqually
        return stack
    }
}

// MARK: - Tile

private final class StatTileView: UIView {

    enum Subtitle {
        case none
        case text(String)
        case wind(direction: String, degree: Int)
    }

    private lazy var iconView: UIImageView = {
        let icon = UIImageView()
        icon.contentMode = .scaleAspectFit
        return icon
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.label
        return label
    }()

    private lazy var titleRow: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel])
        stack.axis = .horizontal
        stack.spacing = C.Offsets.statIconToTitle
        stack.alignment = .center
        return stack
    }()

    private lazy var valueLabel: UILabel = {
        let label = UILabel()
        label.font = C.Fonts.statValue
        label.textColor = C.Colors.primary
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        return label
    }()

    private var subtitleView: UIView? {
        didSet {
            oldValue?.removeFromSuperview()
            guard let view = subtitleView else { return }

            addSubview(view)
            view.snp.makeConstraints { make in
                make.top.equalTo(valueLabel.snp.bottom).offset(
                    C.Offsets.statValueToSubtitle
                )
                make.leading.trailing.equalToSuperview().inset(
                    C.Offsets.horizontalInset
                )
                make.bottom.equalToSuperview().inset(C.Offsets.tilePadding)
            }
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        applyBlurEffectStyle()
        [titleRow, valueLabel].forEach { addSubview($0) }

        iconView.snp.makeConstraints { make in
            make.size.equalTo(C.Offsets.statIconSize)
        }

        titleRow.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(C.Offsets.tilePadding)
            make.leading.trailing.equalToSuperview().inset(
                C.Offsets.horizontalInset
            )
            make.height.equalTo(C.Offsets.statTitleRowHeight)
        }

        valueLabel.snp.makeConstraints { make in
            make.top.equalTo(titleRow.snp.bottom).offset(
                C.Offsets.statTitleToValue
            )
            make.leading.trailing.equalToSuperview().inset(
                C.Offsets.horizontalInset
            )
            make.height.equalTo(C.Offsets.statValueHeight)
        }
    }

    func configure(
        icon: String,
        title: String,
        value: String,
        subtitle: Subtitle,
        accentColor: UIColor
    ) {
        let config = UIImage.SymbolConfiguration(
            pointSize: 12,
            weight: .semibold
        )
        iconView.image = UIImage(systemName: icon, withConfiguration: config)
        iconView.tintColor = accentColor

        titleLabel.text = title
        titleLabel.textColor = accentColor.withAlphaComponent(0.85)

        valueLabel.text = value

        subtitleView = makeSubtitleView(for: subtitle)
    }

    private func makeSubtitleView(for subtitle: Subtitle) -> UIView? {
        switch subtitle {
        case .none:
            return nil

        case .text(let string):
            let label = UILabel()
            label.text = string
            label.font = C.Fonts.subtitle
            label.textColor = C.Colors.subtitle
            label.numberOfLines = 2
            return label

        case .wind(let direction, let degree):
            return makeWindSubtitleView(direction: direction, degree: degree)
        }
    }

    private func makeWindSubtitleView(direction: String, degree: Int) -> UIView
    {
        let arrowConfig = UIImage.SymbolConfiguration(
            pointSize: 13,
            weight: .semibold
        )
        let arrowView = UIImageView(
            image: UIImage(
                systemName: "arrow.down",
                withConfiguration: arrowConfig
            )
        )

        arrowView.tintColor = C.Colors.subtitle
        arrowView.contentMode = .scaleAspectFit
        arrowView.setContentHuggingPriority(.required, for: .horizontal)
        arrowView.snp.makeConstraints { $0.size.equalTo(16) }

        arrowView.transform = CGAffineTransform(
            rotationAngle: CGFloat(degree) * .pi / 180
        )

        let label = UILabel()
        label.text = direction
        label.font = C.Fonts.subtitle
        label.textColor = C.Colors.subtitle

        let stack = UIStackView(arrangedSubviews: [arrowView, label])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center

        return stack
    }
}
