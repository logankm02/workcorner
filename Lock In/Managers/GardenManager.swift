import Foundation
import Combine

/// Manages garden state and persistence for each task
@MainActor
class GardenManager: ObservableObject {
    @Published var plantsUnlocked: Int = 0
    @Published var decorationsUnlocked: Int = 0

    private let taskId: UUID
    private let userDefaults = UserDefaults.standard

    init(taskId: UUID) {
        self.taskId = taskId
        loadGardenState()
    }

    /// Calculate how many plants should be unlocked based on total time
    func updateUnlockedItems(totalMinutes: Int) {
        // 1 plant every 30 minutes
        let newPlantsUnlocked = totalMinutes / 30

        if newPlantsUnlocked != plantsUnlocked {
            plantsUnlocked = newPlantsUnlocked
            saveGardenState()
        }

        // 1 decoration every 2 hours (120 minutes)
        let newDecorationsUnlocked = totalMinutes / 120

        if newDecorationsUnlocked != decorationsUnlocked {
            decorationsUnlocked = newDecorationsUnlocked
            saveGardenState()
        }
    }

    /// Save garden state to UserDefaults
    private func saveGardenState() {
        let key = "garden_data_\(taskId.uuidString)"
        let data: [String: Int] = [
            "plantsUnlocked": plantsUnlocked,
            "decorationsUnlocked": decorationsUnlocked
        ]

        if let encoded = try? JSONEncoder().encode(data) {
            userDefaults.set(encoded, forKey: key)
        }
    }

    /// Load garden state from UserDefaults
    private func loadGardenState() {
        let key = "garden_data_\(taskId.uuidString)"

        guard let data = userDefaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return
        }

        plantsUnlocked = decoded["plantsUnlocked"] ?? 0
        decorationsUnlocked = decoded["decorationsUnlocked"] ?? 0
    }

    /// Get the stage of a plant based on its index
    func getPlantStage(index: Int, totalMinutes: Int) -> Int {
        // Each plant grows through stages as you accumulate more time
        let minutesPerStage = 15
        let plantStartTime = index * 30 // Plant unlocks every 30 min
        let minutesSincePlantUnlock = max(0, totalMinutes - plantStartTime)
        let stage = min(3, minutesSincePlantUnlock / minutesPerStage) // 0-3 stages

        return stage
    }

    /// Check if should show unlock animation for new plant
    func shouldShowUnlockAnimation(previousMinutes: Int, currentMinutes: Int) -> Bool {
        let previousPlants = previousMinutes / 30
        let currentPlants = currentMinutes / 30
        return currentPlants > previousPlants
    }
}
