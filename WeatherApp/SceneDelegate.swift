//
//  SceneDelegate.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 06.04.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        window = UIWindow(windowScene: windowScene)

        let service = WeatherAPIService()
        let viewModel = WeatherViewModel(service: service)
        let viewController = WeatherViewController(viewModel: viewModel)

        window?.rootViewController = viewController
        window?.makeKeyAndVisible()
    }
}
