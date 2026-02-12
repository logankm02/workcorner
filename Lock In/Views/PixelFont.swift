import SwiftUI

/// Custom pixel font utilities
extension Font {
    // NOTE: Check console for exact font name from UIFont.familyNames
    // Common names: "Jersey15-Regular" or "Jersey 15" or "Jersey15"
    static func pixel(size: CGFloat) -> Font {
        return Font.custom("Jersey15-Regular", size: size)
    }

    static let pixelTitle = Font.custom("Jersey15-Regular", size: 48)
    static let pixelLarge = Font.custom("Jersey15-Regular", size: 64)
    static let pixelMedium = Font.custom("Jersey15-Regular", size: 32)
    static let pixelSmall = Font.custom("Jersey15-Regular", size: 24)
    static let pixelButton = Font.custom("Jersey15-Regular", size: 28)
}

/// Pixel art color palette
extension Color {
    static let pixelCream = Color(red: 0.96, green: 0.93, blue: 0.85)
    static let pixelBrown = Color(red: 0.4, green: 0.3, blue: 0.2)
}

/// CozyTheme - Semantic palette for "Work Corner" cozy pixel-art aesthetic
extension Color {
    /// Deep Navy/Charcoal - Dark warm blue-grey for card backgrounds (#1A1E26)
    static let cozyBackground = Color(red: 0x1A / 255.0, green: 0x1E / 255.0, blue: 0x26 / 255.0)

    /// Primary Brown - Rich medium-dark oak for borders and buttons (#8B5A2B)
    static let cozyWood = Color(red: 0x8B / 255.0, green: 0x5A / 255.0, blue: 0x2B / 255.0)

    /// Soft Cream - Warm off-white parchment for text (#F5E6CA)
    static let cozyCream = Color(red: 0xF5 / 255.0, green: 0xE6 / 255.0, blue: 0xCA / 255.0)

    /// Earthy Green - Vibrant pixel-art grass green for success/growth (#6DA34D)
    static let cozyGreen = Color(red: 0x6D / 255.0, green: 0xA3 / 255.0, blue: 0x4D / 255.0)

    /// Muted Gold - Magical gold for icons and active states (#E3B505)
    static let cozyGold = Color(red: 0xE3 / 255.0, green: 0xB5 / 255.0, blue: 0x05 / 255.0)
}
