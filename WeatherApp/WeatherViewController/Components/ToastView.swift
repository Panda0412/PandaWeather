//
//  ToastView.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 12.04.2026.
//

import SnapKit
import UIKit

final class ToastView: UIView {

    private lazy var iconView: UIImageView = {
        let icon = UIImageView()

        let config = UIImage.SymbolConfiguration(
            pointSize: 14,
            weight: .semibold
        )
        icon.image = UIImage(
            systemName: "wifi.slash",
            withConfiguration: config
        )

        icon.tintColor = UIColor(red: 1.0, green: 0.85, blue: 0.40, alpha: 1)
        icon.contentMode = .scaleAspectFit
        icon.setContentHuggingPriority(.required, for: .horizontal)

        return icon
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .white
        return label
    }()

    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.75)
        label.numberOfLines = 1
        return label
    }()

    private lazy var textStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 2
        return stack
    }()

    private lazy var contentStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [iconView, textStack])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func present(
        in parentView: UIView,
        title: String,
        subtitle: String? = nil,
        duration: TimeInterval = 4.0
    ) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        subtitleLabel.isHidden = subtitle == nil

        parentView.addSubview(self)

        snp.makeConstraints { make in
            make.top.equalTo(parentView.safeAreaLayoutGuide.snp.top).offset(12)
            make.leading.trailing.equalToSuperview().inset(20)
        }

        transform = CGAffineTransform(translationX: 0, y: -80)
        UIView.animate(
            withDuration: 0.45,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut
        ) {
            self.alpha = 1
            self.transform = .identity
        } completion: { _ in
            UIView.animate(
                withDuration: 0.35,
                delay: duration,
                options: .curveEaseIn
            ) {
                self.alpha = 0
                self.transform = CGAffineTransform(translationX: 0, y: -20)
            } completion: { _ in
                self.removeFromSuperview()
            }
        }
    }

    func dismiss(animated: Bool = true) {
        guard superview != nil else { return }

        if animated {
            UIView.animate(
                withDuration: 0.25,
                animations: {
                    self.alpha = 0
                    self.transform = CGAffineTransform(translationX: 0, y: -20)
                }
            ) { _ in self.removeFromSuperview() }
        } else {
            removeFromSuperview()
        }
    }

    private func setup() {
        let blur = UIBlurEffect(style: .light)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.frame = bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(blurView, at: 0)

        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        clipsToBounds = true
        layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        layer.borderWidth = 0.5

        addSubview(contentStack)
        contentStack.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(10)
            make.leading.trailing.equalToSuperview().inset(14)
        }

        iconView.snp.makeConstraints { $0.size.equalTo(20) }

        alpha = 0
    }
}
