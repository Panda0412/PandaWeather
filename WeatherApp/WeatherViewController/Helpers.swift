//
//  Helpers.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 07.04.2026.
//

import Foundation
import UIKit

private let imageCache = NSCache<NSURL, UIImage>()

func loadImage(url: URL, into imageView: UIImageView) {
    if let cached = imageCache.object(forKey: url as NSURL) {
        imageView.image = cached
        return
    }
    Task {
        guard let (data, _) = try? await URLSession.shared.data(from: url),
            let image = UIImage(data: data)
        else { return }
        imageCache.setObject(image, forKey: url as NSURL)
        await MainActor.run { imageView.image = image }
    }
}

extension UIView {
    func applyBlurEffectStyle() {
        let blur = UIBlurEffect(style: .light)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.frame = bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurView.tag = 999
        blurView.isUserInteractionEnabled = false
        blurView.alpha = 0.3

        viewWithTag(999)?.removeFromSuperview()
        insertSubview(blurView, at: 0)

        backgroundColor = .white.withAlphaComponent(0.1)
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        clipsToBounds = true
        layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        layer.borderWidth = 0.5
    }
}
