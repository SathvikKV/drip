import SwiftUI
import SwiftData

@main
struct DripApp: App {

    @StateObject private var islandManager = IslandActivityManager()
    @State private var capturedImage: UIImage? = nil
    @State private var showCaptureSheet = false

    var body: some Scene {
        WindowGroup {
            ContentView(
                islandManager: islandManager,
                capturedImage: $capturedImage,
                showCaptureSheet: $showCaptureSheet
            )
            .onOpenURL { url in
                // Handle deeplink from Action Button shortcut
                if url.scheme == "drip" && url.host == "lasso" {
                    triggerOverlay()
                }
            }
            .onContinueUserActivity(ActionButtonHandler.activityType) { _ in
                triggerOverlay()
            }
        }
        .modelContainer(for: OutfitCapture.self)
    }

    private func triggerOverlay() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else { return }

        OverlayWindowManager.shared.onCapture = { image in
            guard image.size != .zero else { return } // cancelled
            capturedImage = image
            showCaptureSheet = true
        }

        OverlayWindowManager.shared.show(over: scene)
    }
}
