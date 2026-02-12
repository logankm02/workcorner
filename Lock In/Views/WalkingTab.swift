import SwiftUI

struct WalkingTab: View {
    @ObservedObject var manager = WalkingProgressManager.shared
    @State private var showingSetupInstructions = false

    var body: some View {
        NavigationView {
            ZStack {
                PixelPalette.background
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    // Garden visualization
                    GardenView(stage: currentStage)
                        .frame(maxHeight: 300)

                    // Stage info
                    VStack(spacing: 8) {
                        Text(currentStage.displayName)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(PixelPalette.text)

                        Text("\(totalMinutes) minutes walked")
                            .font(.caption)
                            .foregroundColor(PixelPalette.textLight)
                    }

                    // Next stage progress
                    if let nextInfo = manager.gardenState.nextStageInfo() {
                        VStack(spacing: 12) {
                            ProgressBar(progress: manager.gardenState.progressToNextStage())

                            Text("\(nextInfo.minutesNeeded) minutes until \(nextInfo.stage.displayName)")
                                .font(.caption)
                                .foregroundColor(PixelPalette.textLight)
                        }
                        .padding(.horizontal, 40)
                    }

                    Spacer()

                    // Walking controls
                    walkingControls
                        .padding(.horizontal, 40)
                        .padding(.bottom, 40)
                }
            }
            .navigationTitle("Garden")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingSetupInstructions = true
                    }) {
                        Image(systemName: "info.circle")
                            .foregroundColor(PixelPalette.uiGreen)
                    }
                }
            }
            .sheet(isPresented: $showingSetupInstructions) {
                SetupInstructionsView()
            }
        }
    }

    @ViewBuilder
    private var walkingControls: some View {
        if manager.isWalking {
            VStack(spacing: 16) {
                // Current session time
                HStack(spacing: 12) {
                    Image(systemName: "figure.walk")
                        .foregroundColor(PixelPalette.uiGreen)

                    Text("\(manager.getCurrentWalkingMinutes()) min")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(PixelPalette.text)

                    Text("walking")
                        .font(.subheadline)
                        .foregroundColor(PixelPalette.textLight)
                }

                Button(action: {
                    manager.stopWalking()
                }) {
                    Text("End Walk")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(PixelPalette.uiGreen)
                        .cornerRadius(8)
                }
            }
        } else {
            Button(action: {
                manager.startWalking()
            }) {
                HStack {
                    Image(systemName: "figure.walk")
                    Text("Start Walking")
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(PixelPalette.uiGreen)
                .cornerRadius(8)
            }
        }
    }

    private var currentStage: GrowthEngine.GrowthStage {
        GrowthEngine.calculateStage(totalMinutes: totalMinutes)
    }

    private var totalMinutes: Int {
        manager.getTotalMinutesWithSession()
    }
}

// MARK: - Progress Bar

struct ProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 4)
                    .fill(PixelPalette.soil.opacity(0.3))
                    .frame(height: 8)

                // Progress fill
                RoundedRectangle(cornerRadius: 4)
                    .fill(PixelPalette.uiGreen)
                    .frame(width: geometry.size.width * progress, height: 8)
            }
        }
        .frame(height: 8)
    }
}

struct WalkingTab_Previews: PreviewProvider {
    static var previews: some View {
        WalkingTab()
    }
}
