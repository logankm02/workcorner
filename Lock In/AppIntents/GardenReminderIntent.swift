import Foundation
import AppIntents
import UserNotifications

struct GardenReminderIntent: AppIntent {
    static var title: LocalizedStringResource = "Task Reminder"
    static var description = IntentDescription("Reminds you to focus on your tasks when opening social media")

    // Configure to run in background
    static var openAppWhenRun: Bool = false

    @Parameter(title: "App Name")
    var appName: String

    init() {
        self.appName = "Social media"
    }

    init(appName: String) {
        self.appName = appName
    }

    func perform() async throws -> some IntentResult {
        // Send task reminder notification
        let content = UNMutableNotificationContent()
        content.title = "Before You Scroll..."
        content.body = ""
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // Send immediately
        )

        try await UNUserNotificationCenter.current().add(request)

        return .result()
    }
}

// AppShortcutsProvider to make the intent easily discoverable
struct GardenReminderShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GardenReminderIntent(appName: "Instagram"),
            phrases: [
                "Remind me to work in \(.applicationName)",
                "Task reminder in \(.applicationName)"
            ],
            shortTitle: "Task Reminder",
            systemImageName: "bell.fill"
        )
    }
}
