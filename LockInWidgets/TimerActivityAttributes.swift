import ActivityKit
import Foundation

/// Attributes for the timer Live Activity
struct TimerActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic state that updates
        var elapsedSeconds: Int
        var startTime: Date
    }

    // Static attributes that don't change
    var taskName: String
    var taskIcon: String
    var taskId: String
}
