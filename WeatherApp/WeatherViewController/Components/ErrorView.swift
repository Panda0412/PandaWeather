//
//  ErrorView.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 12.04.2026.
//

import SnapKit
import UIKit

private typealias C = WeatherCardConstants

final class ErrorView: UIView {

    var onRetry: (() -> Void)?

    private lazy var iconView: UIImageView = {
        let icon = UIImageView()
        let config = UIImage.SymbolConfiguration(
            pointSize: 48,
            weight: .thin
        )
        icon.image = UIImage(
            systemName: "cloud.bolt.rain",
            withConfiguration: config
        )
        icon.tintColor = C.Colors.primary
        icon.contentMode = .scaleAspectFit
        return icon
    }()

    private lazy var messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = C.Colors.secondary
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.plain()

        config.title = "Try Again"
        config.baseForegroundColor = C.Colors.primary
        config.contentInsets = NSDirectionalEdgeInsets(
            top: 10,
            leading: 28,
            bottom: 10,
            trailing: 28
        )

        let button = UIButton(configuration: config, primaryAction: nil)
        button.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        button.applyBlurEffectStyle()

        button.addTarget(
            self,
            action: #selector(retryTapped),
            for: .touchUpInside
        )

        return button
    }()

    private lazy var stack: UIStackView = {
        let stack = UIStackView(
            arrangedSubviews: [iconView, messageLabel, retryButton]
        )
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .center
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        backgroundColor = .clear
        isHidden = true
        addSubview(stack)

        iconView.snp.makeConstraints { make in
            make.size.equalTo(64)
        }

        stack.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(40)
        }
    }

    func show(message: String) {
        messageLabel.text = message
        isHidden = false
    }

    @objc private func retryTapped() {
        onRetry?()
    }
}
