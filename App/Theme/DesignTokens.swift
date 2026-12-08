import SwiftUI

/// Editorial Cinema design system tokens synchronized with DESIGN.md and tokens.json.
enum DesignTokens {
    enum Colors {
        // Core fixed tokens from DESIGN.md
        static let cinemaCharcoal = Color(hex: 0x14161A)
        static let surfaceDark = Color(hex: 0x1C1F26)
        static let onDark = Color(hex: 0xF4F4F6)
        static let mutedDark = Color(hex: 0xA8AEBA)

        static let daylightCanvas = Color(hex: 0xF5F5F5)
        static let surfaceLight = Color(hex: 0xFFFFFF)
        static let onLight = Color(hex: 0x212121)
        static let mutedLight = Color(hex: 0x595959)

        static let dutaCrimson = Color(hex: 0xC90941)
        static let dutaCrimsonPressed = Color(hex: 0xA70836)
        static let onCrimson = Color(hex: 0xFFFFFF)
        static let crimsonBrightDark = Color(hex: 0xFF5C8A)

        static let dangerBackground = Color(hex: 0x3B121D)
        static let onDanger = Color(hex: 0xFFD6E0)

        // Structural hairlines & poster mats derived from core palette
        static let hairlineDark = Color(hex: 0x2B303B)
        static let hairlineLight = Color(hex: 0xE2E2E5)
        static let posterMatDark = Color(hex: 0x242832)
        static let posterMatLight = Color(hex: 0xEAEAEF)
        static let posterScrim = Color.black.opacity(0.68)

        static func canvas(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? cinemaCharcoal : daylightCanvas
        }

        static func surface(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? surfaceDark : surfaceLight
        }

        static func elevatedSurface(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? posterMatDark : posterMatLight
        }

        static func primaryText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? onDark : onLight
        }

        static func secondaryText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? mutedDark : mutedLight
        }

        static func accentText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? crimsonBrightDark : dutaCrimson
        }

        static func hairline(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? hairlineDark : hairlineLight
        }

        static func posterMat(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? posterMatDark : posterMatLight
        }
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 5
        static let md: CGFloat = 10
        static let lg: CGFloat = 14
    }

    enum Typography {
        static let displayLarge = Font.system(size: 26, weight: .bold, design: .default)
        static let headline = Font.system(size: 20, weight: .semibold, design: .default)
        static let rowTitle = Font.system(size: 16, weight: .semibold, design: .default)
        static let body = Font.system(size: 15, weight: .regular, design: .default)
        static let label = Font.system(size: 12, weight: .semibold, design: .default)
        static let indexMono = Font.system(size: 13, weight: .semibold, design: .monospaced)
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

/// Primary Duta Crimson CTA button style matching `button-primary` in DESIGN.md.
struct CatalogPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.Typography.body.weight(.semibold))
            .foregroundColor(DesignTokens.Colors.onCrimson)
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(
                        configuration.isPressed
                            ? DesignTokens.Colors.dutaCrimsonPressed
                            : DesignTokens.Colors.dutaCrimson
                    )
            )
    }
}

/// Secondary bordered surface button style for non-primary actions.
struct CatalogSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.Typography.body.weight(.semibold))
            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(DesignTokens.Colors.surface(colorScheme))
                    .opacity(configuration.isPressed ? 0.78 : 1.0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
            )
    }
}
