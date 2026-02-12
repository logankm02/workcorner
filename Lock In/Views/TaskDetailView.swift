import SwiftUI
import ActivityKit
import UserNotifications
import SpriteKit

/// Detail view for tracking time on a task
struct TaskDetailView: View {
    let task: Task
    @ObservedObject var taskManager: TaskManager

    @State private var isTracking = false
    @State private var trackingStartTime: Date?
    @State private var timer: Timer?
    @State private var elapsedSeconds: Int = 0
    @State private var currentActivity: Activity<TimerActivityAttributes>?
    @State private var lastSavedMinutes: Int = 0 // Track minutes already saved

    // Timer mode
    @State private var timerMode: TimerMode = .stopwatch
    @State private var timerDuration: Int = 25 // minutes
    @State private var remainingSeconds: Int = 0
    @State private var showTimerPicker = false

    // Garden system
    @StateObject private var gardenManager: GardenManager
    @State private var gardenScene: GardenScene?

    enum TimerMode {
        case stopwatch
        case countdown
    }

    let timerDurations = [5, 10, 15, 20, 25, 30, 45, 60]

    init(task: Task, taskManager: TaskManager) {
        self.task = task
        self.taskManager = taskManager
        _gardenManager = StateObject(wrappedValue: GardenManager(taskId: task.id))
    }

    // Assign color based on task
    var accentColor: Color {
        let colors: [Color] = [
            AppColors.neonCyan,
            AppColors.neonPink,
            AppColors.neonPurple,
            AppColors.neonGreen
        ]
        return colors[abs(task.id.hashValue) % colors.count]
    }

    var body: some View {
        ZStack {
            // Layer 1: SpriteKit Garden Background
            GeometryReader { geometry in
                if let scene = gardenScene {
                    SpriteView(scene: scene, options: [.allowsTransparency])
                        .ignoresSafeArea()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                } else {
                    // Fallback to dark background while scene loads
                    AppColors.darkBG
                        .ignoresSafeArea()
                }
            }
            .onAppear {
                setupGardenScene()
            }

            // Layer 2: Compact Viewport Layout
            VStack(spacing: 0) {
                if isTracking {
                    // === PLAYING MODE ===

                    // Top: Compact HUD
                    VStack(spacing: 8) {
                        Text(task.name.uppercased())
                            .font(.pixel(size: 32))
                            .foregroundColor(.pixelCream)
                            .tracking(3)
                            .shadow(color: .pixelBrown.opacity(0.7), radius: 0, x: 2, y: 2)

                        PixelTimerDisplay(
                            timeString: formatTime(elapsedSeconds),
                            label: "SESSION"
                        )
                    }
                    .padding(.top, 20)

                    // Middle: Empty viewport for garden (60-70% of screen)
                    Spacer()

                    // Bottom: Compact stop button
                    PixelButton(
                        title: "STOP",
                        color: .pause,
                        icon: nil,
                        action: toggleTracking
                    )
                    .padding(.bottom, 40)

                } else {
                    // === PAUSED MODE ===

                    // Top: Compact HUD
                    VStack(spacing: 8) {
                        Text(task.name.uppercased())
                            .font(.pixel(size: 32))
                            .foregroundColor(.pixelCream)
                            .tracking(3)
                            .shadow(color: .pixelBrown.opacity(0.7), radius: 0, x: 2, y: 2)

                        PixelTimerDisplay(
                            timeString: "\(task.totalMinutes) min",
                            label: "TOTAL TIME"
                        )
                    }
                    .padding(.top, 20)

                    // Middle: Empty viewport for garden (60-70% of screen)
                    Spacer()

                    // Bottom: Compact start button
                    PixelButton(
                        title: "START",
                        color: .play,
                        icon: nil,
                        action: toggleTracking
                    )
                    .padding(.bottom, 40)
                }
            }
            .ignoresSafeArea(.keyboard)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onDisappear {
            stopTracking()
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showTimerPicker) {
            TimerDurationPicker(selectedDuration: $timerDuration, accentColor: accentColor)
        }
        .onAppear {
            requestNotificationPermission()

            // DEBUG: Print all available fonts
            print("📝 === AVAILABLE FONTS ===")
            for family in UIFont.familyNames.sorted() {
                let fonts = UIFont.fontNames(forFamilyName: family)
                if !fonts.isEmpty {
                    print("Family: \(family)")
                    for fontName in fonts {
                        print("  → \(fontName)")
                    }
                }
            }
            print("========================")
        }
    }

    private func toggleTracking() {
        if isTracking {
            stopTracking()
        } else {
            startTracking()
        }
    }

    private func startTracking() {
        isTracking = true
        trackingStartTime = Date()
        elapsedSeconds = 0
        lastSavedMinutes = 0 // Reset saved minutes counter

        // Start Live Activity
        startLiveActivity()

        // Stopwatch mode only
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let startTime = trackingStartTime {
                elapsedSeconds = Int(Date().timeIntervalSince(startTime))

                // Save completed minutes (only new minutes since last save)
                let currentMinutes = elapsedSeconds / 60
                if currentMinutes > lastSavedMinutes {
                    let minutesToAdd = currentMinutes - lastSavedMinutes
                    taskManager.addMinutes(minutesToAdd, to: task.id)
                    updateGardenScene() // Update garden with new time
                    lastSavedMinutes = currentMinutes // Track what we've saved
                }

                // Update Live Activity every second
                updateLiveActivity()
            }
        }
    }

    private func stopTracking() {
        isTracking = false
        timer?.invalidate()
        timer = nil

        // End Live Activity
        endLiveActivity()

        // Add any remaining partial minutes not yet saved
        if let startTime = trackingStartTime {
            let totalMinutes = Int(Date().timeIntervalSince(startTime) / 60)
            let remainingMinutes = totalMinutes - lastSavedMinutes
            if remainingMinutes > 0 {
                taskManager.addMinutes(remainingMinutes, to: task.id)
            }
        }
        trackingStartTime = nil
        elapsedSeconds = 0
        lastSavedMinutes = 0
    }

    private func formatTime(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Live Activity Methods

    @available(iOS 16.1, *)
    private func startLiveActivity() {
        print("🔵 startLiveActivity called")

        let authInfo = ActivityAuthorizationInfo()
        print("🔵 areActivitiesEnabled: \(authInfo.areActivitiesEnabled)")

        guard authInfo.areActivitiesEnabled else {
            print("❌ Live Activities are not enabled")
            return
        }

        let attributes = TimerActivityAttributes(
            taskName: task.name,
            taskIcon: task.icon,
            taskId: task.id.uuidString
        )

        print("🔵 Creating activity with attributes: \(task.name)")

        let initialState = TimerActivityAttributes.ContentState(
            elapsedSeconds: 0,
            startTime: trackingStartTime ?? Date()
        )

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil),
                pushType: nil
            )
            print("✅ Live Activity started successfully!")
            print("✅ Activity ID: \(currentActivity?.id ?? "unknown")")
            print("✅ Activity state: \(String(describing: currentActivity?.activityState))")
        } catch {
            print("❌ Error starting Live Activity: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
        }
    }

    @available(iOS 16.1, *)
    private func updateLiveActivity() {
        guard let activity = currentActivity else {
            print("⚠️ updateLiveActivity called but currentActivity is nil")
            return
        }

        print("🔄 Updating Live Activity - elapsed: \(elapsedSeconds)s")

        let updatedState = TimerActivityAttributes.ContentState(
            elapsedSeconds: elapsedSeconds,
            startTime: trackingStartTime ?? Date()
        )

        _Concurrency.Task {
            let content = ActivityContent(state: updatedState, staleDate: nil)
            await activity.update(content)
            print("✅ Live Activity updated successfully")
        }
    }

    @available(iOS 16.1, *)
    private func endLiveActivity() {
        guard let activity = currentActivity else {
            print("⚠️ endLiveActivity called but currentActivity is nil")
            return
        }

        print("🛑 Ending Live Activity")

        _Concurrency.Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            print("✅ Live Activity ended successfully")
        }
        currentActivity = nil
    }

    // MARK: - Garden Methods

    private func setupGardenScene() {
        let theme = GardenTheme.theme(for: task)
        let screenSize = UIScreen.main.bounds.size

        // Initialize garden manager with current task time
        gardenManager.updateUnlockedItems(totalMinutes: task.totalMinutes)

        // Create the scene
        let scene = GardenScene(
            size: screenSize,
            theme: theme,
            gardenManager: gardenManager,
            totalMinutes: task.totalMinutes
        )

        scene.scaleMode = .aspectFill
        gardenScene = scene
    }

    private func updateGardenScene() {
        // Update the garden with new time
        if let scene = gardenScene {
            scene.updateGarden(totalMinutes: task.totalMinutes)
        }
    }

    // MARK: - Notification Methods

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("✅ Notification permission granted")
            } else if let error = error {
                print("❌ Notification permission error: \(error.localizedDescription)")
            }
        }
    }

    private func scheduleNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Timer Complete!"
        content.body = "\(task.name) - Your \(timerDuration) minute session is done."
        content.sound = .default
        content.badge = 1

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(timerDuration * 60), repeats: false)
        let request = UNNotificationRequest(identifier: "timer-\(task.id.uuidString)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("✅ Notification scheduled for \(timerDuration) minutes")
            }
        }
    }

    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["timer-\(task.id.uuidString)"])
    }
}

/// Timer duration picker view
struct TimerDurationPicker: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedDuration: Int
    let accentColor: Color

    let durations = [5, 10, 15, 20, 25, 30, 45, 60]

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.darkBG
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(durations, id: \.self) { duration in
                            Button {
                                selectedDuration = duration
                                dismiss()
                            } label: {
                                HStack {
                                    Text("\(duration) minutes")
                                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                                        .foregroundColor(AppColors.textPrimary)

                                    Spacer()

                                    if duration == selectedDuration {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 24))
                                            .foregroundColor(accentColor)
                                    }
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(duration == selectedDuration ? accentColor.opacity(0.1) : AppColors.cardBG)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(duration == selectedDuration ? accentColor.opacity(0.5) : Color.clear, lineWidth: 2)
                                        )
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Timer Duration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColors.darkBG, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(accentColor)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
