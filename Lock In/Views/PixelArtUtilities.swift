import SwiftUI

// MARK: - Color Palette

/// Modern blue-tinted palette
enum AppColors {
    // Blue accents
    static let neonCyan = Color(red: 0.2, green: 0.7, blue: 1.0)        // #3399FF - Bright blue
    static let neonPink = Color(red: 0.6, green: 0.5, blue: 1.0)        // #9980FF - Blue-purple
    static let neonPurple = Color(red: 0.5, green: 0.6, blue: 1.0)      // #8099FF - Light blue
    static let neonGreen = Color(red: 0.3, green: 0.8, blue: 0.9)       // #4DCCEE - Cyan-blue

    // Dark backgrounds
    static let darkBG = Color(red: 0.08, green: 0.1, blue: 0.14)        // #141823 - Dark blue
    static let cardBG = Color(red: 0.12, green: 0.14, blue: 0.20)       // #1E2433 - Card blue
    static let cardBGLight = Color(red: 0.16, green: 0.18, blue: 0.24)  // #292E3D - Light card blue

    // Soft pastels (Animal Crossing influence)
    static let softPeach = Color(red: 0.85, green: 0.88, blue: 1.0)     // #D9E0FF - Soft blue
    static let softMint = Color(red: 0.73, green: 0.88, blue: 0.95)     // #BAE0F2 - Mint blue
    static let softLavender = Color(red: 0.80, green: 0.83, blue: 0.95) // #CCD4F2 - Blue lavender

    // Text
    static let textPrimary = Color.white
    static let textSecondary = Color(red: 0.65, green: 0.70, blue: 0.80) // #A6B3CC - Blue-gray
    static let textMuted = Color(red: 0.45, green: 0.50, blue: 0.60)     // #738099 - Muted blue

    // Primary colors
    static let primary = neonCyan
    static let secondary = neonPink
    static let accent = neonPurple
}

// Legacy alias for backward compatibility
typealias PixelPalette = AppColors
extension AppColors {
    static let background = darkBG
    static let cardBackground = cardBG
    static let text = textPrimary
    static let leafGreen = neonGreen
    static let textLight = textSecondary
    static let skyTop = darkBG
    static let skyBottom = cardBG
    static let soil = Color(red: 0.42, green: 0.27, blue: 0.20)
    static let darkSoil = Color(red: 0.33, green: 0.21, blue: 0.16)
    static let seedBrown = Color(red: 0.55, green: 0.42, blue: 0.31)
    static let sproutGreen = Color(red: 0.60, green: 0.73, blue: 0.42)
    static let darkGreen = Color(red: 0.30, green: 0.50, blue: 0.25)
    static let flowerPink = Color(red: 0.95, green: 0.60, blue: 0.73)
    static let flowerYellow = Color(red: 0.98, green: 0.85, blue: 0.42)
    static let flowerPurple = Color(red: 0.70, green: 0.55, blue: 0.85)
    static let uiGreen = neonGreen
    static let grass = Color(red: 0.60, green: 0.80, blue: 0.45)
    static let grassDark = Color(red: 0.50, green: 0.70, blue: 0.35)
    static let dirtPath = Color(red: 0.70, green: 0.55, blue: 0.40)
    static let treeTrunk = Color(red: 0.45, green: 0.32, blue: 0.22)
    static let berryRed = Color(red: 0.90, green: 0.30, blue: 0.30)
    static let berryBlue = Color(red: 0.40, green: 0.60, blue: 0.85)
}
