import ActivityKit
import SwiftUI
import WidgetKit

/// Live Activity widget for the timer
@available(iOS 16.1, *)
struct TimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerActivityAttributes.self) { context in
            // Lock Screen view
            LockScreenTimerView(context: context)
                .activityBackgroundTint(AppColors.cardBG)
                .activitySystemActionForegroundColor(AppColors.neonCyan)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded view
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        Image(systemName: context.attributes.taskIcon)
                            .foregroundColor(AppColors.neonCyan)
                        Text(context.attributes.taskName)
                            .font(.headline)
                    }
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Text(formatTime(context.state.elapsedSeconds))
                        .font(.system(.title2, design: .monospaced))
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.neonCyan)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(AppColors.neonCyan)
                        Text("Timer Running")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } compactLeading: {
                // Compact leading view (left side of Dynamic Island)
                Image(systemName: context.attributes.taskIcon)
                    .foregroundColor(AppColors.neonCyan)
            } compactTrailing: {
                // Compact trailing view (right side of Dynamic Island)
                Text(formatTimeCompact(context.state.elapsedSeconds))
                    .font(.system(.caption, design: .monospaced))
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.neonCyan)
            } minimal: {
                // Minimal view (when multiple Live Activities)
                Image(systemName: "timer")
                    .foregroundColor(AppColors.neonCyan)
            }
        }
    }

    private func formatTime(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func formatTimeCompact(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        return "\(minutes)m"
    }
}

/// Lock Screen timer view
@available(iOS 16.1, *)
struct LockScreenTimerView: View {
    let context: ActivityViewContext<TimerActivityAttributes>

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: context.attributes.taskIcon)
                .font(.title2)
                .foregroundColor(AppColors.neonCyan)
                .frame(width: 40, height: 40)
                .background(AppColors.neonCyan.opacity(0.2))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.taskName)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text("Timer Running")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Timer display
            Text(formatTime(context.state.elapsedSeconds))
                .font(.system(.title, design: .monospaced))
                .fontWeight(.bold)
                .foregroundColor(AppColors.neonCyan)
        }
        .padding()
        .background(AppColors.cardBG)
    }

    private func formatTime(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
