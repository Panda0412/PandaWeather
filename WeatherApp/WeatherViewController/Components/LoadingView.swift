//
//  LoadingView.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 12.04.2026.
//

import SnapKit
import UIKit

private typealias C = WeatherCardConstants

final class LoadingView: UIView {

    private lazy var spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = C.Colors.primary
        return spinner
    }()

    private lazy var label: UILabel = {
        let label = UILabel()
        label.text = "Fetching weather…"
        label.font = C.Fonts.subtitle
        label.textColor = C.Colors.secondary
        return label
    }()

    private lazy var stack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [spinner, label])
        stack.axis = .vertical
        stack.spacing = 12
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
        spinner.startAnimating()
        addSubview(stack)

        stack.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
}
