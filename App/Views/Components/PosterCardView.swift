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

            LinearGradient(
                colors: [Color.clear, DesignTokens.Colors.posterScrim],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 68)

            Text(item.title)
                .font(DesignTokens.Typography.cardTitle)
                .foregroundColor(DesignTokens.Colors.pureWhite)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 7)
                .padding(.bottom, 7)

            VStack {
                HStack(alignment: .top, spacing: 4) {
                    if let rating = item.rating {
                        Text(rating)
                            .font(DesignTokens.Typography.badge)
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(DesignTokens.Colors.badgeScrim)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                    Spacer(minLength: 4)
                    if let quality = item.quality {
                        Text(quality)
                            .font(DesignTokens.Typography.badge)
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(DesignTokens.Colors.crimson)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                }
                .padding(6)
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
            Color(hex: 0x1E1E26)
            Image(systemName: "film")
                .font(.title2)
                .foregroundColor(Color(hex: 0x7A7A86))
        }
    }
}

struct LoadingCardView: View {
    @Environment(\.colorScheme) private var scheme
    var width: CGFloat = 128

    var body: some View {
        RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
            .fill(DesignTokens.Colors.elevated(scheme))
            .frame(width: width, height: width * 1.5)
            .overlay(
                VStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 3)
                        .fill(DesignTokens.Colors.hairline(scheme))
                        .frame(height: 12)
                        .padding(8)
                }
            )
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
