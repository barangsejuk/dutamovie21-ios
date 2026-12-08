import SwiftUI

/// Measured design tokens derived from arringtonaccuracy.com (DESIGN.md)
/// with WCAG AA contrast adjustments for secondary green and muted metadata.
enum DesignTokens {
    enum Colors {
        // Core palette from DESIGN.md
        static let crimson = Color(hex: 0xE50A4A)
        static let crimsonPressed = Color(hex: 0xA70836)
        // Darkened from #5CB85C (2.48:1) to #2E7D32 (5.13:1) for WCAG AA white text
        static let actionGreen = Color(hex: 0x2E7D32)
        static let actionGreenPressed = Color(hex: 0x1B5E20)

        static let canvasLight = Color(hex: 0xF5F5F5)
        static let surfaceLight = Color(hex: 0xFFFFFF)
        static let inkLight = Color(hex: 0x212121)
        // Darkened from #999999 (2.85:1) to #595959 (7.0:1) for WCAG AA readability
        static let mutedLight = Color(hex: 0x595959)
        static let borderLight = Color(hex: 0xDDDDDD)

        static let canvasDark = Color(hex: 0x161618)
        static let surfaceDark = Color(hex: 0x222226)
        static let elevatedDark = Color(hex: 0x2C2C32)
        static let inkDark = Color(hex: 0xF5F5F5)
        static let mutedDark = Color(hex: 0xB0B0B6)
        static let borderDark = Color(hex: 0x383840)

        static let posterScrim = Color.black.opacity(0.72)
        static let badgeScrim = Color.black.opacity(0.75)
        static let pureWhite = Color.white
        static let playerBlack = Color.black

        static func canvas(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? canvasDark : canvasLight
        }

        static func surface(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? surfaceDark : surfaceLight
        }

        static func elevated(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? elevatedDark : Color(hex: 0xEEEEEE)
        }

        static func primaryText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? inkDark : inkLight
        }

        static func secondaryText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? mutedDark : mutedLight
        }

        static func hairline(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? borderDark : borderLight
        }
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 6
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
    }

    enum Radius {
        static let sm: CGFloat = 4
        static let md: CGFloat = 5
        static let lg: CGFloat = 10
    }

    enum Typography {
        static let brandTitle = Font.system(size: 18, weight: .bold)
        static let sectionHeader = Font.system(size: 17, weight: .bold)
        static let cardTitle = Font.system(size: 14, weight: .semibold)
        static let body = Font.system(size: 15, weight: .regular)
        static let meta = Font.system(size: 12, weight: .medium)
        static let badge = Font.system(size: 11, weight: .bold)
    }

    static let minimumTapTarget: CGFloat = 44
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

struct CrimsonActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(DesignTokens.Colors.pureWhite)
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(configuration.isPressed ? DesignTokens.Colors.crimsonPressed : DesignTokens.Colors.crimson)
            )
    }
}

struct GreenSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(DesignTokens.Colors.pureWhite)
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(configuration.isPressed ? DesignTokens.Colors.actionGreenPressed : DesignTokens.Colors.actionGreen)
            )
    }
}
