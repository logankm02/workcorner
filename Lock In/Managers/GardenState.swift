import Foundation

/// Persistent state of the user's garden
struct GardenState: Codable {

    // MARK: - Properties

    /// Total accumulated walking minutes (lifetime, never decreases)
    var totalMinutesAllTime: Int = 0

    /// Walking minutes accumulated today
    var minutesToday: Int = 0

    /// Last date stats were updated (for daily reset)
    var lastUpdated: Date = Date()

    /// Current growth stage (derived from total minutes)
    var currentStage: GrowthEngine.GrowthStage {
        GrowthEngine.calculateStage(totalMinutes: totalMinutesAllTime)
    }

    // MARK: - Initialization

    init(totalMinutesAllTime: Int = 0, minutesToday: Int = 0, lastUpdated: Date = Date()) {
        self.totalMinutesAllTime = totalMinutesAllTime
        self.minutesToday = minutesToday
        self.lastUpdated = lastUpdated
    }

    // MARK: - Mutations

    /// Add walking minutes to the garden
    /// Minutes are accumulated monotonically (never decrease)
    mutating func addMinutes(_ minutes: Int) {
        guard minutes > 0 else { return }

        totalMinutesAllTime += minutes
        minutesToday += minutes
        lastUpdated = Date()
    }

    /// Reset daily stats if a new day has started
    /// Note: lifetime total is never reset
    mutating func resetIfNewDay() {
        if !Calendar.current.isDateInToday(lastUpdated) {
            minutesToday = 0
            lastUpdated = Date()
        }
    }

    // MARK: - Progress Info

    func nextStageInfo() -> (stage: GrowthEngine.GrowthStage, minutesNeeded: Int)? {
        return GrowthEngine.nextStageInfo(currentMinutes: totalMinutesAllTime)
    }

    func progressToNextStage() -> Double {
        return GrowthEngine.progressToNextStage(currentMinutes: totalMinutesAllTime)
    }
}
