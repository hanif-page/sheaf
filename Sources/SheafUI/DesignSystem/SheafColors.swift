#if os(iOS)
import SwiftUI
import UIKit

/// Canonical Light/Dark color tokens sliced directly from Figma `01 Foundations` (`2:170`)
/// and `04 Screens: Dark` (`2:30200`). This is the only file allowed to declare hex values.
public enum SheafColors {
    public static let bgPrimary = dynamic(light: 0xFFFFFF, dark: 0x000000)
    public static let bgSecondary = dynamic(light: 0xF2F2F7, dark: 0x1C1C1E)
    public static let bgTertiary = dynamic(light: 0xFFFFFF, dark: 0x2C2C2E)
    public static let bgCanvas = dynamic(light: 0xECEAE6, dark: 0x121212)
    public static let fillQuaternary = dynamic(light: 0x747480, lightAlpha: 0.10, dark: 0x767680, darkAlpha: 0.18)

    public static let labelPrimary = dynamic(light: 0x000000, dark: 0xFFFFFF)
    public static let labelSecondary = dynamic(light: 0x3C3C43, lightAlpha: 0.60, dark: 0xEBEBF5, darkAlpha: 0.60)
    public static let labelTertiary = dynamic(light: 0x3C3C43, lightAlpha: 0.30, dark: 0xEBEBF5, darkAlpha: 0.30)
    public static let separator = dynamic(light: 0x3C3C43, lightAlpha: 0.29, dark: 0x545458, darkAlpha: 0.60)

    /// Brand "Wheat" accent.
    public static let accent = dynamic(light: 0xA0661A, dark: 0xE0A84A)
    public static let accentOn = dynamic(light: 0xFFFFFF, dark: 0x1A1205)
    public static let accentSoft = dynamic(light: 0xA0661A, lightAlpha: 0.12, dark: 0xE0A84A, darkAlpha: 0.16)

    public static let statusSuccess = dynamic(light: 0x248A3D, dark: 0x30D158)
    public static let statusWarning = dynamic(light: 0xC93400, dark: 0xFF9F0A)
    public static let statusDanger = dynamic(light: 0xD70015, dark: 0xFF453A)
    public static let statusInfo = dynamic(light: 0x0040DD, dark: 0x409CFF)

    /// Document thumbnails remain pure white paper in both Light and Dark modes.
    public static let pagePaper = Color(uiColor: .white)
    public static let pageShadow = dynamic(light: 0x000000, lightAlpha: 0.12, dark: 0x000000, darkAlpha: 0.40)
    public static let scrim = dynamic(light: 0x000000, lightAlpha: 0.40, dark: 0x000000, darkAlpha: 0.60)

    public static let cropHandle = Color(uiColor: rgb(0xE0A84A, alpha: 1.0))
    public static let cropMask = dynamic(light: 0x000000, lightAlpha: 0.50, dark: 0x000000, darkAlpha: 0.65)

    private static func dynamic(
        light: UInt32,
        lightAlpha: CGFloat = 1.0,
        dark: UInt32,
        darkAlpha: CGFloat = 1.0
    ) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? rgb(dark, alpha: darkAlpha)
                : rgb(light, alpha: lightAlpha)
        })
    }

    private static func rgb(_ hex: UInt32, alpha: CGFloat) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255.0,
            green: CGFloat((hex >> 8) & 0xFF) / 255.0,
            blue: CGFloat(hex & 0xFF) / 255.0,
            alpha: alpha
        )
    }
}
#endif
