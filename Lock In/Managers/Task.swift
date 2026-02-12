import Foundation

/// Visual style for the task's garden/growth system
enum GardenStyle: String, Codable, CaseIterable {
    case nature   // Spawning mechanic: flowers/bushes appear on grass
    case library  // Evolution mechanic: background progressively fills with books

    var displayName: String {
        switch self {
        case .nature: return "Garden"
        case .library: return "Library"
        }
    }
}

/// Represents a time entry for a specific date
struct TimeEntry: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    var minutes: Int

    init(id: UUID = UUID(), date: Date = Date(), minutes: Int) {
        self.id = id
        self.date = date
        self.minutes = minutes
    }

    /// Get the start of the day for this entry
    var dayStart: Date {
        Calendar.current.startOfDay(for: date)
    }
}

/// Represents a task with its own garden progress
struct Task: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var icon: String // SF Symbol name
    var style: GardenStyle // Visual theme for growth system
    var totalMinutes: Int
    var growthStage: GrowthEngine.GrowthStage
    var lastUpdated: Date
    var timeEntries: [TimeEntry]

    init(id: UUID = UUID(), name: String, icon: String = "leaf.fill", style: GardenStyle = .library) {
        self.id = id
        self.name = name
        self.icon = icon
        self.style = style
        self.totalMinutes = 0
        self.growthStage = .empty
        self.lastUpdated = Date()
        self.timeEntries = []
    }

    /// Update task with new minutes and calculate growth
    mutating func addMinutes(_ minutes: Int) {
        totalMinutes += minutes
        lastUpdated = Date()
        growthStage = GrowthEngine.calculateStage(totalMinutes: totalMinutes)

        // Add time entry for today
        let today = Calendar.current.startOfDay(for: Date())
        if let index = timeEntries.firstIndex(where: { Calendar.current.startOfDay(for: $0.date) == today }) {
            // Update existing entry for today
            timeEntries[index].minutes += minutes
        } else {
            // Create new entry for today
            timeEntries.append(TimeEntry(date: Date(), minutes: minutes))
        }
    }

    /// Get cumulative time data for charting
    func getCumulativeData() -> [(date: Date, totalMinutes: Int)] {
        let sortedEntries = timeEntries.sorted { $0.date < $1.date }
        var cumulative: [(date: Date, totalMinutes: Int)] = []
        var runningTotal = 0

        for entry in sortedEntries {
            runningTotal += entry.minutes
            cumulative.append((date: entry.dayStart, totalMinutes: runningTotal))
        }

        return cumulative
    }
}
