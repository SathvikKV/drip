import UIKit

// Register this as the target for the Action Button shortcut.
// In Info.plist, add:
//   NSUserActivityTypes → ["com.yourname.drip.lasso"]
// In AppDelegate or Scene, handle the activity.

class ActionButtonHandler {

    static let activityType = "com.yourname.drip.lasso"

    static func makeActivity() -> NSUserActivity {
        let activity = NSUserActivity(activityType: activityType)
        activity.title = "Start Drip Lasso"
        activity.isEligibleForPrediction = true
        activity.persistentIdentifier = activityType
        return activity
    }
}
