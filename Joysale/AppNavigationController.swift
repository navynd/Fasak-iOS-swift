//
//  AppNavigationController.swift
//  Joysale
//
//  Created by Naveeen on 28/11/25.
//


import UIKit

final class AppNavigationController: UINavigationController, UIGestureRecognizerDelegate {
    var isPopGestureEnabled = true {
        didSet {
            self.interactivePopGestureRecognizer?.isEnabled = isPopGestureEnabled
        }
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        let isArabic = DEFAULT_LANGUAGE_CODE.lowercased().contains("ar")
        if isArabic {
            self.view.semanticContentAttribute = .forceRightToLeft
            self.navigationBar.semanticContentAttribute = .forceRightToLeft
        }else{
            self.view.semanticContentAttribute = .forceLeftToRight
            self.navigationBar.semanticContentAttribute = .forceLeftToRight
        }
        self.setupPopGestures()
    }

    private func setupPopGestures() {
        self.interactivePopGestureRecognizer?.delegate = self
        self.interactivePopGestureRecognizer?.isEnabled = true

        // Always prefer the system's default (left-edge) interactive pop gesture,
        // even for Arabic. No custom right-edge gesture.
    }

    // MARK: UIGestureRecognizerDelegate
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        // Do not begin if at root
        return self.viewControllers.count > 1
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // Avoid simultaneous recognition with internal scroll gestures
        return false
    }
}


