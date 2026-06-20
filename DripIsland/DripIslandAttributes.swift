import ActivityKit
import Foundation

struct DripIslandAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var isActive: Bool
        var statusText: String
    }
    var appName: String
}
