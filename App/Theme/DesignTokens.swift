import SwiftUI

/// Cinematic dark-first design tokens combining FlyStream's UI hierarchy
/// with DutaMovie21's crimson (#E50A4A) and gold (#F5A623) brand accents.
enum DesignTokens {
    enum Colors {
        // Brand accents
        static let crimson = Color(hex: 0xE50A4A)
        static let crimsonPressed = Color(hex: 0xA70836)
        static let gold = Color(hex: 0xF5A623)
        // WCAG AA green (5.13:1 with white text)
        static let actionGreen = Color(hex: 0x2E7D32)
        static let actionGreenPressed = Color(hex: 0x1B5E20)

        // Dark-first cinematic surfaces (FlyStream reference)
        static let canvasDark = Color(hex: 0x0E0E12)
        static let surfaceDark = Color(hex: 0x18181E)
        static let elevatedDark = Color(hex: 0x24242C)
        static let inkDark = Color(hex: 0xF5F5F7)
        static let mutedDark = Color(hex: 0xA0A0AC)
        static let borderDark = Color(hex: 0x2E2E38)

        // Light mode surfaces
        static let canvasLight = Color(hex: 0xF5F5F5)
        static let surfaceLight = Color(hex: 0xFFFFFF)
        static let elevatedLight = Color(hex: 0xEAEAEF)
        static let inkLight = Color(hex: 0x18181C)
        static let mutedLight = Color(hex: 0x595962)
        static let borderLight = Color(hex: 0xDCDCE2)

        static let posterScrim = Color.black.opacity(0.78)
        static let badgeScrim = Color.black.opacity(0.75)
        static let glassDark = Color.black.opacity(0.55)
        static let pureWhite = Color.white
        static let playerBlack = Color.black

        static func canvas(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? canvasDark : canvasLight
        }

        static func surface(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? surfaceDark : surfaceLight
        }

        static func elevated(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? elevatedDark : elevatedLight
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
        static let sm: CGFloat = 6
        static let md: CGFloat = 8
        static let lg: CGFloat = 12
    }

    enum Typography {
        static let heroTitle = Font.system(size: 26, weight: .heavy)
        static let brandTitle = Font.system(size: 19, weight: .heavy)
        static let sectionHeader = Font.system(size: 18, weight: .bold)
        static let cardTitle = Font.system(size: 13, weight: .semibold)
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
                RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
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
                RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                    .fill(configuration.isPressed ? DesignTokens.Colors.actionGreenPressed : DesignTokens.Colors.actionGreen)
            )
    }
}

struct GlassActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(DesignTokens.Colors.pureWhite)
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.25 : 0.16))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
    }
}
