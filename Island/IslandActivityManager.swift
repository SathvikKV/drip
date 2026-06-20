import ActivityKit
import Foundation

@MainActor
class IslandActivityManager: ObservableObject {

    private var currentActivity: Activity<DripIslandAttributes>?

    func startActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        guard currentActivity == nil else { return }

        let attributes = DripIslandAttributes(appName: "Drip")
        let state = DripIslandAttributes.ContentState(
            isActive: true,
            statusText: "Ready to lasso"
        )
        let content = ActivityContent(state: state, staleDate: nil)

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
        } catch {
            print("Failed to start Live Activity: \(error)")
        }
    }

    func updateActivity(statusText: String) async {
        let state = DripIslandAttributes.ContentState(
            isActive: true,
            statusText: statusText
        )
        let content = ActivityContent(state: state, staleDate: nil)
        await currentActivity?.update(content)
    }

    func endActivity() async {
        let state = DripIslandAttributes.ContentState(
            isActive: false,
            statusText: "Done"
        )
        let content = ActivityContent(state: state, staleDate: nil)
        await currentActivity?.end(content, dismissalPolicy: .immediate)
        currentActivity = nil
    }
}
