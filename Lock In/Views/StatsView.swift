import SwiftUI
import Charts

/// Statistics view showing time tracking data with charts
struct StatsView: View {
    let task: Task
    @ObservedObject var taskManager: TaskManager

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
            // Dark background
            AppColors.darkBG
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: task.icon)
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(accentColor)

                        Text(task.name)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.textPrimary)

                        Text("Statistics")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding(.top, 20)

                    // Total time card
                    VStack(spacing: 12) {
                        Text("TOTAL TIME")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.textMuted)
                            .tracking(1.5)

                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(task.totalMinutes)")
                                .font(.system(size: 56, weight: .bold, design: .rounded))
                                .foregroundColor(accentColor)

                            Text("min")
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                                .foregroundColor(AppColors.textSecondary)
                        }

                        if task.totalMinutes >= 60 {
                            Text("(\(formatHours(task.totalMinutes)))")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(AppColors.textSecondary)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(AppColors.cardBG)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(accentColor.opacity(0.2), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal)

                    // Cumulative time chart
                    if !task.timeEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("CUMULATIVE TIME")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.textMuted)
                                .tracking(1.5)
                                .padding(.horizontal)

                            Chart {
                                ForEach(task.getCumulativeData(), id: \.date) { dataPoint in
                                    LineMark(
                                        x: .value("Date", dataPoint.date),
                                        y: .value("Minutes", dataPoint.totalMinutes)
                                    )
                                    .foregroundStyle(accentColor)
                                    .lineStyle(StrokeStyle(lineWidth: 3))

                                    AreaMark(
                                        x: .value("Date", dataPoint.date),
                                        y: .value("Minutes", dataPoint.totalMinutes)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [accentColor.opacity(0.3), accentColor.opacity(0.05)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )

                                    PointMark(
                                        x: .value("Date", dataPoint.date),
                                        y: .value("Minutes", dataPoint.totalMinutes)
                                    )
                                    .foregroundStyle(accentColor)
                                    .symbolSize(50)
                                }
                            }
                            .frame(height: 250)
                            .chartXAxis {
                                AxisMarks(values: .automatic) { _ in
                                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                        .foregroundStyle(AppColors.textMuted.opacity(0.2))
                                    AxisValueLabel()
                                        .foregroundStyle(AppColors.textSecondary)
                                        .font(.system(size: 10, weight: .medium))
                                }
                            }
                            .chartYAxis {
                                AxisMarks(values: .automatic) { _ in
                                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                        .foregroundStyle(AppColors.textMuted.opacity(0.2))
                                    AxisValueLabel()
                                        .foregroundStyle(AppColors.textSecondary)
                                        .font(.system(size: 10, weight: .medium))
                                }
                            }
                            .padding()
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(AppColors.cardBG)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(accentColor.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal)

                        // Recent entries
                        VStack(alignment: .leading, spacing: 16) {
                            Text("RECENT ACTIVITY")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.textMuted)
                                .tracking(1.5)

                            ForEach(task.timeEntries.sorted(by: { $0.date > $1.date }).prefix(7)) { entry in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(formatDate(entry.date))
                                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                                            .foregroundColor(AppColors.textPrimary)

                                        Text(formatTime(entry.date))
                                            .font(.system(size: 12, weight: .medium, design: .rounded))
                                            .foregroundColor(AppColors.textSecondary)
                                    }

                                    Spacer()

                                    HStack(spacing: 4) {
                                        Text("\(entry.minutes)")
                                            .font(.system(size: 18, weight: .bold, design: .rounded))
                                            .foregroundColor(accentColor)

                                        Text("min")
                                            .font(.system(size: 12, weight: .medium, design: .rounded))
                                            .foregroundColor(AppColors.textSecondary)
                                    }
                                }
                                .padding(.vertical, 8)

                                if entry.id != task.timeEntries.sorted(by: { $0.date > $1.date }).prefix(7).last?.id {
                                    Divider()
                                        .background(AppColors.textMuted.opacity(0.2))
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(AppColors.cardBG)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(accentColor.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal)
                    } else {
                        // Empty state
                        VStack(spacing: 16) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 48))
                                .foregroundColor(AppColors.textMuted)

                            Text("No data yet")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(AppColors.textSecondary)

                            Text("Start tracking time to see your progress")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(AppColors.textMuted)
                                .multilineTextAlignment(.center)
                        }
                        .padding(40)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(AppColors.cardBG)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(AppColors.textMuted.opacity(0.2), lineWidth: 1)
                                        .strokeBorder(
                                            style: StrokeStyle(lineWidth: 2, dash: [8])
                                        )
                                )
                        )
                        .padding(.horizontal)
                    }

                    Spacer(minLength: 40)
                }
                .padding(.top)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppColors.darkBG, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .preferredColorScheme(.dark)
    }

    private func formatHours(_ minutes: Int) -> String {
        let hours = Double(minutes) / 60.0
        return String(format: "%.1f hours", hours)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
