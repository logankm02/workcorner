import SwiftUI

/// Simple gradient background view
/// TODO: Add back pixel-art garden visualization when ready
struct GardenView: View {
    let stage: GrowthEngine.GrowthStage

    var body: some View {
        // Simple gradient background
        LinearGradient(
            colors: [PixelPalette.skyTop, PixelPalette.skyBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        /* FUTURE FEATURE: Animated pixel-art garden
        ZStack {
            LinearGradient(
                colors: [PixelPalette.skyTop, PixelPalette.skyBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Animated garden GIF background
            AnimatedGIFView(gifName: "background-garden")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
        }
        */
    }
}

struct GardenView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            ForEach(GrowthEngine.GrowthStage.allCases, id: \.self) { stage in
                VStack {
                    Text(stage.displayName)
                        .font(.caption)
                    GardenView(stage: stage)
                        .frame(height: 250)
                }
            }
        }
    }
}
