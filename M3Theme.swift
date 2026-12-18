import SwiftUI
import UIKit

extension Color {
    init(light: UInt32, dark: UInt32) {
        self.init(UIColor { trait in
            let hex = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

/// Material 3 baseline color roles (light / dark).
enum M3 {
    static let surface = Color(light: 0xFEF7FF, dark: 0x141218)
    static let surfaceContainer = Color(light: 0xF3EDF7, dark: 0x211F26)
    static let surfaceContainerHigh = Color(light: 0xECE6F0, dark: 0x2B2930)
    static let onSurface = Color(light: 0x1D1B20, dark: 0xE6E0E9)
    static let onSurfaceVariant = Color(light: 0x49454F, dark: 0xCAC4D0)

    static let primary = Color(light: 0x6750A4, dark: 0xD0BCFF)
    static let onPrimary = Color(light: 0xFFFFFF, dark: 0x381E72)

    static let secondaryContainer = Color(light: 0xE8DEF8, dark: 0x4A4458)
    static let onSecondaryContainer = Color(light: 0x1D192B, dark: 0xE8DEF8)

    static let tertiaryContainer = Color(light: 0xFFD8E4, dark: 0x633B48)
    static let onTertiaryContainer = Color(light: 0x31111D, dark: 0xFFD8E4)

    static let error = Color(light: 0xB3261E, dark: 0xF2B8B5)
}
