import SwiftUI

/// Pixel art timer display with wooden sign background
struct PixelTimerDisplay: View {
    let timeString: String
    let label: String?

    init(timeString: String, label: String? = nil) {
        self.timeString = timeString
        self.label = label
    }

    var body: some View {
        ZStack {
            // Wooden sign background - compact HUD size
            Image("ui_timer_board_nature")
                .interpolation(.none) // Preserve pixel art
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 250, height: 100)

            // Timer text layered on top
            VStack(spacing: 4) {
                if let label = label {
                    Text(label)
                        .font(.pixel(size: 12))
                        .foregroundColor(.pixelBrown)
                        .tracking(1)
                }

                Text(timeString)
                    .font(.pixel(size: 24))
                    .foregroundColor(.pixelCream)
                    .tracking(2)
                    .shadow(color: .pixelBrown.opacity(0.5), radius: 0, x: 2, y: 2)
            }
        }
    }
}

// Preview
#Preview {
    ZStack {
        Color.black
            .ignoresSafeArea()

        VStack(spacing: 20) {
            PixelTimerDisplay(timeString: "25:00", label: "TIME LEFT")
            PixelTimerDisplay(timeString: "42:15", label: "TOTAL TIME")
            PixelTimerDisplay(timeString: "00:00")
        }
    }
}
