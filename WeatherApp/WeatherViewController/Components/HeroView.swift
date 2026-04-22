//
//  HeroView.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 12.04.2026.
//

import SnapKit
import UIKit

final class HeroView: UIView {

    private lazy var locationLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 34, weight: .medium)
        label.textColor = .white
        return label
    }()

    private lazy var tempLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 96, weight: .thin)
        label.textColor = .white
        return label
    }()

    private lazy var feelsLikeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.7)
        return label
    }()

    private lazy var conditionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.9)
        return label
    }()

    private lazy var hiLoLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textColor = .white.withAlphaComponent(0.9)
        return label
    }()

    private lazy var stack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            locationLabel, tempLabel, feelsLikeLabel, conditionLabel, hiLoLabel,
        ])

        stack.axis = .vertical
        stack.alignment = .center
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
        addSubview(stack)

        stack.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(32)
            make.bottom.equalToSuperview().offset(-16)
            make.leading.trailing.equalToSuperview()
        }
    }

    func configure(with model: WeatherDisplayModel) {
        locationLabel.text = model.locationName
        tempLabel.text = model.current.temperature
        feelsLikeLabel.text = model.current.feelsLike
        conditionLabel.text = model.current.conditionText
        hiLoLabel.text = " \(model.current.high)   \(model.current.low)"
    }
}
