import Foundation
import CoreGraphics

/// Configuration for interval-based progression (e.g., Library theme)
struct ProgressionConfig {
    let intervalMinutes: Int  // Minutes between each image change
    let images: [String]      // Ordered array of image names

    /// Calculate current image index based on total minutes
    func imageIndex(totalMinutes: Int) -> Int {
        let calculatedIndex = totalMinutes / intervalMinutes
        return min(calculatedIndex, images.count - 1) // Cap at last image
    }

    /// Get current image name based on total minutes
    func currentImage(totalMinutes: Int) -> String {
        let index = imageIndex(totalMinutes: totalMinutes)
        return images[index]
    }
}

/// Defines the visual theme and layout for a task's garden
struct GardenTheme {
    let style: GardenStyle
    let backgroundImageName: String
    let plantableCoordinates: [CGPoint]

    // Evolution-style progression config (e.g., for Library)
    let progressionConfig: ProgressionConfig?

    /// Nature theme: spawning mechanic with flowers/bushes
    static let nature = GardenTheme(
        style: .nature,
        backgroundImageName: "bg_isometric_nature",
        plantableCoordinates: [
            CGPoint(x: 120, y: 180),
            CGPoint(x: 200, y: 200),
            CGPoint(x: 280, y: 180),
            CGPoint(x: 160, y: 260),
            CGPoint(x: 240, y: 260),
            CGPoint(x: 120, y: 340),
            CGPoint(x: 200, y: 360),
            CGPoint(x: 280, y: 340),
            CGPoint(x: 160, y: 420),
            CGPoint(x: 240, y: 420),
            CGPoint(x: 120, y: 500),
            CGPoint(x: 200, y: 520),
            CGPoint(x: 280, y: 500),
            CGPoint(x: 160, y: 580),
            CGPoint(x: 240, y: 580)
        ],
        progressionConfig: nil
    )

    /// Library theme: evolution mechanic with progressive backgrounds every 10 minutes
    static let library = GardenTheme(
        style: .library,
        backgroundImageName: "lib_00", // Initial state
        plantableCoordinates: [
            CGPoint(x: 100, y: 200),
            CGPoint(x: 180, y: 220),
            CGPoint(x: 260, y: 200),
            CGPoint(x: 140, y: 280),
            CGPoint(x: 220, y: 280),
            CGPoint(x: 100, y: 360),
            CGPoint(x: 180, y: 380),
            CGPoint(x: 260, y: 360),
            CGPoint(x: 140, y: 440),
            CGPoint(x: 220, y: 440),
            CGPoint(x: 100, y: 520),
            CGPoint(x: 180, y: 540),
            CGPoint(x: 260, y: 520)
        ],
        progressionConfig: ProgressionConfig(
            intervalMinutes: 15,  // Update every 15 minutes
            images: [
                "lib_00", "lib_01", "lib_02", "lib_03", "lib_04",
                "lib_05", "lib_06", "lib_07", "lib_08", "lib_09",
                "lib_10", "lib_11", "lib_12", "lib_13", "lib_14",
                "lib_15", "lib_16", "lib_17", "lib_18", "lib_19"
            ]
        )
    )

    /// Get theme based on task's selected style
    static func theme(for task: Task) -> GardenTheme {
        switch task.style {
        case .nature:
            return .nature
        case .library:
            return .library
        }
    }
}
