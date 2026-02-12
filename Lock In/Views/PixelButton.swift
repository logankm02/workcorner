import SwiftUI

/// Pixel art button with custom background images
struct PixelButton: View {
    enum ButtonColor {
        case play
        case pause

        var imageName: String {
            switch self {
            case .play: return "ui_play_button_nature"
            case .pause: return "ui_pause_button_nature"
            }
        }
    }

    let title: String
    let color: ButtonColor
    let icon: String?
    let action: () -> Void

    @State private var isPressed = false

    init(title: String, color: ButtonColor, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.color = color
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: {
            // Haptic feedback
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()

            action()
        }) {
            ZStack {
                // Button background image - compact size
                Image(color.imageName)
                    .resizable()
                    .interpolation(.none) // Preserve pixel art
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 200, height: 80)

                // Button label (text removed - shown on button image)
                EmptyView()
            }
        }
        .buttonStyle(PixelButtonStyle())
    }
}

/// Custom button style for pixel art buttons
struct PixelButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

// Preview
#Preview {
    ZStack {
        Color.black
            .ignoresSafeArea()

        VStack(spacing: 20) {
            PixelButton(title: "START", color: .play, icon: "play.circle.fill") {
                print("Start tapped")
            }

            PixelButton(title: "STOP", color: .pause, icon: "stop.circle.fill") {
                print("Stop tapped")
            }

            PixelButton(title: "START TIMER", color: .play) {
                print("Start timer tapped")
            }
        }
        .padding()
    }
}
