//
//  WeatherViewController.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 06.04.2026.
//

import CoreLocation
import SnapKit
import UIKit

final class WeatherViewController: UIViewController {

    private let viewModel: WeatherViewModel
    private let locationManager = CLLocationManager()

    private let dayGradient: [CGColor] = [
        UIColor(red: 0.12, green: 0.28, blue: 0.72, alpha: 1).cgColor,
        UIColor(red: 0.20, green: 0.44, blue: 0.82, alpha: 1).cgColor,
        UIColor(red: 0.30, green: 0.60, blue: 0.90, alpha: 1).cgColor,
    ]

    private let nightGradient: [CGColor] = [
        UIColor(red: 0.04, green: 0.04, blue: 0.22, alpha: 1).cgColor,
        UIColor(red: 0.08, green: 0.12, blue: 0.40, alpha: 1).cgColor,
        UIColor(red: 0.16, green: 0.22, blue: 0.58, alpha: 1).cgColor,
    ]

    private var currentGradientIsDay: Bool? = nil

    private lazy var gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = dayGradient
        gradient.startPoint = CGPoint(x: 0.3, y: 0)
        gradient.endPoint = CGPoint(x: 0.7, y: 1)
        return gradient
    }()

    private lazy var unitSegment: UISegmentedControl = {
        let control = UISegmentedControl(items: ["°C", "°F"])
        control.selectedSegmentIndex = viewModel.useCelsius ? 0 : 1
        control.selectedSegmentTintColor = .white.withAlphaComponent(
            0.25
        )

        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.white.withAlphaComponent(0.7)
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.white
        ]
        control.setTitleTextAttributes(normalAttributes, for: .normal)
        control.setTitleTextAttributes(selectedAttributes, for: .selected)

        control.backgroundColor = .white.withAlphaComponent(0.12)
        control.layer.borderColor =
            UIColor.white.withAlphaComponent(0.25).cgColor
        control.layer.borderWidth = 0.5
        control.layer.cornerRadius = 8
        control.clipsToBounds = true

        control.addTarget(
            self,
            action: #selector(unitChanged),
            for: .valueChanged
        )

        return control
    }()

    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)

        button.setImage(
            UIImage(systemName: "arrow.clockwise", withConfiguration: config),
            for: .normal
        )
        button.tintColor = .white

        button.addTarget(
            self,
            action: #selector(refreshTapped),
            for: .touchUpInside
        )

        return button
    }()

    private lazy var scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.showsVerticalScrollIndicator = false
        return scroll
    }()

    private lazy var refreshControl: UIRefreshControl = {
        let refresh = UIRefreshControl()
        refresh.tintColor = .white
        refresh.addTarget(
            self,
            action: #selector(pullToRefresh),
            for: .valueChanged
        )
        return refresh
    }()

    private lazy var contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        return stack
    }()

    private lazy var heroView = HeroView()
    private lazy var hourlyCard = HourlyCardView()
    private lazy var dailyCard = DailyCardView()
    private lazy var statsGrid = StatsGridView()
    private lazy var loadingView = LoadingView()
    private lazy var errorView = ErrorView()

    private var activeToast: ToastView?
    private var initialLocationFetched = false

    init(viewModel: WeatherViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupGradient()
        setupLayout()
        setupBindings()
        setupLocation()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    private func setupGradient() {
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func setupLayout() {
        view.addSubview(scrollView)
        view.addSubview(unitSegment)
        view.addSubview(refreshButton)

        scrollView.refreshControl = refreshControl
        scrollView.addSubview(contentStack)

        [heroView, hourlyCard, dailyCard, statsGrid].forEach {
            contentStack.addArrangedSubview($0)
        }

        [loadingView, errorView].forEach { overlay in
            view.addSubview(overlay)
            overlay.snp.makeConstraints { $0.edges.equalToSuperview() }
            overlay.isHidden = true
        }

        unitSegment.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(8)
            make.leading.equalToSuperview().offset(16)
            make.width.equalTo(100)
            make.height.equalTo(32)
        }

        refreshButton.snp.makeConstraints { make in
            make.centerY.equalTo(unitSegment)
            make.trailing.equalToSuperview().offset(-16)
            make.size.equalTo(32)
        }

        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }

        contentStack.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.bottom.equalToSuperview().offset(-32)
            make.leading.trailing.equalToSuperview().inset(16)
            make.width.equalTo(scrollView).offset(-32)
        }

        hideCards()
    }

    private func setupBindings() {
        viewModel.onStateChange = { [weak self] state in
            self?.apply(state: state)
        }
        errorView.onRetry = { [weak self] in
            self?.viewModel.refresh()
        }
    }

    private func setupLocation() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
    }

    @objc private func unitChanged() {
        let wantsCelsius = unitSegment.selectedSegmentIndex == 0
        guard wantsCelsius != viewModel.useCelsius else { return }
        viewModel.toggleUnits()
    }

    @objc private func refreshTapped() {
        refreshButton.imageView?.addSymbolEffect(
            .rotate.byLayer,
            options: .nonRepeating
        )
        viewModel.refresh()
    }

    @objc private func pullToRefresh() {
        viewModel.refresh()
    }

    private func apply(state: WeatherViewState) {
        refreshControl.endRefreshing()

        switch state {

        case .loading:
            hideCards()
            errorView.isHidden = true
            loadingView.isHidden = false

        case .loaded(let model):
            activeToast?.dismiss()
            activeToast = nil
            loadingView.isHidden = true
            errorView.isHidden = true

            configure(with: model)

        case .offlineCache(let model, let cachedAt):
            loadingView.isHidden = true
            errorView.isHidden = true

            configure(with: model)
            showOfflineToast(cachedAt: cachedAt)

        case .error(let message):
            loadingView.isHidden = true
            hideCards()
            errorView.show(message: message)
        }
    }

    private func configure(with model: WeatherDisplayModel) {
        heroView.configure(with: model)
        hourlyCard.configure(with: model.hourlyItems)
        dailyCard.configure(with: model.dailyItems)
        statsGrid.configure(with: model.current)

        animateGradient(isDay: model.current.isDay)
        showCards()
        syncUnitSegment()
    }

    private func syncUnitSegment() {
        let expected = viewModel.useCelsius ? 0 : 1
        if unitSegment.selectedSegmentIndex != expected {
            unitSegment.selectedSegmentIndex = expected
        }
    }

    private func hideCards() {
        [
            unitSegment, refreshButton, heroView, hourlyCard, dailyCard,
            statsGrid,
        ].forEach {
            $0.alpha = 0
            $0.isHidden = true
        }
    }

    private func showCards() {
        [unitSegment, refreshButton].forEach {
            $0.alpha = 1
            $0.isHidden = false
        }

        let views: [UIView] = [heroView, hourlyCard, dailyCard, statsGrid]
        views.forEach { $0.isHidden = false }
        views.enumerated().forEach { index, view in
            UIView.animate(
                withDuration: 0.5,
                delay: Double(index) * 0.1,
                usingSpringWithDamping: 0.85,
                initialSpringVelocity: 0,
                options: [],
                animations: { view.alpha = 1 }
            )
        }
    }

    private func showOfflineToast(cachedAt: Date) {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        let when = formatter.localizedString(for: cachedAt, relativeTo: Date())

        let toast = ToastView()
        activeToast = toast
        toast.present(
            in: view,
            title: "No internet connection",
            subtitle: "Showing data from \(when)",
            duration: 5.0
        )
    }

    private func animateGradient(isDay: Bool) {
        guard currentGradientIsDay != isDay else { return }
        currentGradientIsDay = isDay

        let targetColors = isDay ? dayGradient : nightGradient

        let animation = CABasicAnimation(keyPath: "colors")
        animation.fromValue = gradientLayer.colors
        animation.toValue = targetColors
        animation.duration = 1.2
        animation.fillMode = .forwards
        animation.isRemovedOnCompletion = false

        gradientLayer.add(animation, forKey: "colorChange")

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradientLayer.colors = targetColors
        CATransaction.commit()
    }
}

// MARK: - CLLocationManagerDelegate

extension WeatherViewController: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            viewModel.loadWeather(latitude: 55.7558, longitude: 37.6173)
        default:
            break
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard !initialLocationFetched, let loc = locations.first else { return }
        initialLocationFetched = true
        viewModel.loadWeather(
            latitude: loc.coordinate.latitude,
            longitude: loc.coordinate.longitude
        )
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        viewModel.loadWeather(latitude: 55.7558, longitude: 37.6173)
    }
}
