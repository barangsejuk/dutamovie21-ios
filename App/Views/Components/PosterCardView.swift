import SwiftUI

struct PosterCardView: View {
    let item: MediaItem
    var width: CGFloat = 128

    private var height: CGFloat { width * 1.5 }

    var body: some View {
        ZStack(alignment: .bottom) {
            AsyncImage(url: item.posterURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    posterFallback
                case .empty:
                    posterFallback
                        .overlay(ProgressView().tint(DesignTokens.Colors.pureWhite))
                @unknown default:
                    posterFallback
                }
            }
            .frame(width: width, height: height)
            .clipped()

            // Bottom dark scrim for title readability
            LinearGradient(
                colors: [Color.clear, DesignTokens.Colors.posterScrim],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 64)

            Text(item.title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(DesignTokens.Colors.pureWhite)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 6)
                .padding(.bottom, 6)

            // Top badges
            VStack {
                HStack(alignment: .top, spacing: 4) {
                    if let rating = item.rating {
                        Text(rating)
                            .font(DesignTokens.Typography.badge)
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 3)
                            .background(DesignTokens.Colors.badgeScrim)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                    Spacer(minLength: 4)
                    if let quality = item.quality {
                        Text(quality)
                            .font(DesignTokens.Typography.badge)
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 3)
                            .background(DesignTokens.Colors.crimson)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                }
                .padding(5)
                Spacer()
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(item.title)
    }

    private var posterFallback: some View {
        ZStack {
            Color(hex: 0x222226)
            Image(systemName: "film")
                .font(.title2)
                .foregroundColor(Color(hex: 0x888890))
        }
    }
}

struct StatePlaceholderView: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let title: String
    let message: String
    var retryTitle: String? = nil
    var retryAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 36, weight: .medium))
                .foregroundColor(DesignTokens.Colors.crimson)
            Text(title)
                .font(DesignTokens.Typography.sectionHeader)
                .foregroundColor(DesignTokens.Colors.primaryText(scheme))
            Text(message)
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignTokens.Spacing.xl)

            if let retryTitle, let retryAction {
                Button(retryTitle, action: retryAction)
                    .buttonStyle(CrimsonActionButtonStyle())
                    .padding(.top, DesignTokens.Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 40)
    }
}
