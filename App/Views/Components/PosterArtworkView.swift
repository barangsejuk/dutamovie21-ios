import SwiftUI

struct PosterArtworkView: View {
    @Environment(\.colorScheme) private var colorScheme

    let url: URL?
    let monogram: String
    let cornerRadius: CGFloat

    init(
        url: URL?,
        monogram: String,
        cornerRadius: CGFloat = DesignTokens.Radius.sm
    ) {
        self.url = url
        self.monogram = monogram
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        ZStack {
            DesignTokens.Colors.posterMat(colorScheme)

            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        fallbackMonogram
                    case .empty:
                        ProgressView()
                            .tint(DesignTokens.Colors.dutaCrimson)
                    @unknown default:
                        fallbackMonogram
                    }
                }
            } else {
                fallbackMonogram
            }
        }
        .aspectRatio(2.0 / 3.0, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
    }

    private var fallbackMonogram: some View {
        VStack(spacing: DesignTokens.Spacing.xs) {
            Text(monogram)
                .font(DesignTokens.Typography.displayLarge)
                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
            Image(systemName: "film")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
        }
        .accessibilityHidden(true)
    }
}
