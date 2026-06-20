import UIKit
import SwiftUI

class OverlayWindowManager {

    static let shared = OverlayWindowManager()
    private var overlayWindow: UIWindow?
    var onCapture: ((UIImage) -> Void)?

    private init() {}

    func show(over scene: UIWindowScene) {
        guard overlayWindow == nil else { return }

        // Take a screenshot of the current screen as the frozen background
        let screenshot = captureCurrentScreen(scene: scene)

        let window = UIWindow(windowScene: scene)
        window.windowLevel = .statusBar + 1
        window.backgroundColor = .clear
        window.isOpaque = false

        let rootView = LassoOverlayView(backgroundImage: screenshot) { [weak self] croppedImage in
            self?.dismiss()
            self?.onCapture?(croppedImage)
        }
        window.rootViewController = UIHostingController(rootView: rootView)
        window.rootViewController?.view.backgroundColor = .clear
        window.makeKeyAndVisible()
        overlayWindow = window
    }

    func dismiss() {
        overlayWindow?.isHidden = true
        overlayWindow = nil
    }

    private func captureCurrentScreen(scene: UIWindowScene) -> UIImage {
        let renderer = UIGraphicsImageRenderer(bounds: UIScreen.main.bounds)
        return renderer.image { ctx in
            // Render all windows below our overlay
            for window in scene.windows {
                window.layer.render(in: ctx.cgContext)
            }
        }
    }
}
