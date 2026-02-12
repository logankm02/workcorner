import SwiftUI

struct StatsTab: View {
    @ObservedObject var manager = WalkingProgressManager.shared

    var body: some View {
        NavigationView {
            ZStack {
                PixelPalette.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 30) {
                        // Today's progress
                        StatCard(
                            title: "today",
                            value: "\(manager.gardenState.minutesToday)",
                            subtitle: "minutes"
                        )

                        // Lifetime total
                        StatCard(
                            title: "all time",
                            value: "\(totalMinutes)",
                            subtitle: "minutes"
                        )

                        // Current stage
                        VStack(spacing: 16) {
                            Text("current stage")
                                .font(.caption)
                                .foregroundColor(PixelPalette.textLight)
                                .textCase(.lowercase)

                            VStack(spacing: 8) {
                                GardenView(stage: manager.gardenState.currentStage)
                                    .frame(height: 200)

                                Text(manager.gardenState.currentStage.displayName)
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(PixelPalette.text)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.5))
                            )
                        }
                        .padding(.horizontal, 20)

                        // Growth history
                        VStack(alignment: .leading, spacing: 12) {
                            Text("growth stages unlocked")
                                .font(.caption)
                                .foregroundColor(PixelPalette.textLight)
                                .textCase(.lowercase)
                                .padding(.horizontal, 20)

                            VStack(spacing: 0) {
                                ForEach(GrowthEngine.GrowthStage.allCases.filter({ $0 != .empty }), id: \.self) { stage in
                                    StageRow(
                                        stage: stage,
                                        isUnlocked: totalMinutes >= stage.minutesRequired
                                    )
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.5))
                            )
                            .padding(.horizontal, 20)
                        }

                        // Info
                        if manager.isWalking {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(PixelPalette.uiGreen)
                                    .frame(width: 8, height: 8)

                                Text("walking now")
                                    .font(.caption)
                                    .foregroundColor(PixelPalette.textLight)
                            }
                        }

                        Text("progress is saved forever")
                            .font(.caption2)
                            .foregroundColor(PixelPalette.textLight)
                            .padding(.bottom, 40)
                    }
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Progress")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var totalMinutes: Int {
        manager.getTotalMinutesWithSession()
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.caption)
                .foregroundColor(PixelPalette.textLight)
                .textCase(.lowercase)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(PixelPalette.text)

                Text(subtitle)
                    .font(.title3)
                    .foregroundColor(PixelPalette.textLight)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.5))
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Stage Row

struct StageRow: View {
    let stage: GrowthEngine.GrowthStage
    let isUnlocked: Bool

    var body: some View {
        HStack {
            // Checkmark or lock
            Image(systemName: isUnlocked ? "checkmark.circle.fill" : "lock.circle.fill")
                .foregroundColor(isUnlocked ? PixelPalette.uiGreen : PixelPalette.textLight.opacity(0.5))
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(stage.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isUnlocked ? PixelPalette.text : PixelPalette.textLight)

                Text("\(stage.minutesRequired) minutes")
                    .font(.caption2)
                    .foregroundColor(PixelPalette.textLight)
            }

            Spacer()
        }
        .padding()
        .background(
            isUnlocked ? Color.clear : Color.black.opacity(0.02)
        )
    }
}

struct StatsTab_Previews: PreviewProvider {
    static var previews: some View {
        StatsTab()
    }
}
