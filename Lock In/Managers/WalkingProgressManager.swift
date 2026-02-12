import Foundation
import SwiftUI
import Combine

/// Manages walking sessions and garden progress
class WalkingProgressManager: ObservableObject {
    static let shared = WalkingProgressManager()

    // MARK: - Published State

    @Published var isWalking: Bool = false
    @Published var walkingStartTime: Date?
    @Published var gardenState: GardenState = GardenState()

    // MARK: - Private Properties

    private var timer: Timer?
    private let userDefaults = UserDefaults.standard
    private let gardenStateKey = "gardenState"

    // MARK: - Initialization

    init() {
        loadState()
        gardenState.resetIfNewDay()
        saveState()
    }

    // MARK: - Persistence

    private func loadState() {
        // Load garden state
        if let data = userDefaults.data(forKey: gardenStateKey),
           let decoded = try? JSONDecoder().decode(GardenState.self, from: data) {
            gardenState = decoded
        }

        // Load walking session state
        isWalking = userDefaults.bool(forKey: "isWalking")
        if let startTimeInterval = userDefaults.object(forKey: "walkingStartTime") as? TimeInterval {
            walkingStartTime = Date(timeIntervalSince1970: startTimeInterval)
        }
    }

    private func saveState() {
        // Save garden state
        if let encoded = try? JSONEncoder().encode(gardenState) {
            userDefaults.set(encoded, forKey: gardenStateKey)
        }

        // Save walking session state
        userDefaults.set(isWalking, forKey: "isWalking")
        if let startTime = walkingStartTime {
            userDefaults.set(startTime.timeIntervalSince1970, forKey: "walkingStartTime")
        } else {
            userDefaults.removeObject(forKey: "walkingStartTime")
        }
    }

    // MARK: - Walking Session Management

    func startWalking() {
        isWalking = true
        walkingStartTime = Date()
        saveState()
        startTimer()
    }

    func stopWalking() {
        if let startTime = walkingStartTime {
            let elapsedMinutes = Int(Date().timeIntervalSince(startTime) / 60)
            gardenState.addMinutes(elapsedMinutes)
        }

        isWalking = false
        walkingStartTime = nil
        saveState()
        stopTimer()
    }

    /// Get current walking session duration in minutes
    func getCurrentWalkingMinutes() -> Int {
        guard let startTime = walkingStartTime, isWalking else {
            return 0
        }
        return Int(Date().timeIntervalSince(startTime) / 60)
    }

    /// Get total minutes including current session
    func getTotalMinutesWithSession() -> Int {
        return gardenState.totalMinutesAllTime + getCurrentWalkingMinutes()
    }

    // MARK: - Timer

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.objectWillChange.send()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
