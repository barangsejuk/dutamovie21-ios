import SwiftUI

struct FeaturedSpotlightCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let item: CatalogTitle
    let isBookmarked: Bool
    let onToggleBookmark: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            if horizontalSizeClass == .regular {
                HStack(alignment: .top, spacing: DesignTokens.Spacing.lg) {
                    PosterArtworkView(
                        url: item.posterURL,
                        monogram: item.monogram,
                        cornerRadius: DesignTokens.Radius.sm
                    )
                    .frame(width: 164)

                    detailsColumn
                }
            } else {
                HStack(alignment: .top, spacing: DesignTokens.Spacing.md) {
                    PosterArtworkView(
                        url: item.posterURL,
                        monogram: item.monogram,
                        cornerRadius: DesignTokens.Radius.sm
                    )
                    .frame(width: 112)

                    detailsColumn
                }
            }
        }
        .padding(DesignTokens.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.lg, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.lg, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
    }

    private var detailsColumn: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                Text("Featured")
                    .font(DesignTokens.Typography.label)
                    .foregroundColor(DesignTokens.Colors.onCrimson)
                    .padding(.horizontal, DesignTokens.Spacing.sm)
                    .padding(.vertical, DesignTokens.Spacing.xs)
                    .background(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                            .fill(DesignTokens.Colors.dutaCrimson)
                    )

                if let quality = item.qualityLabel, !quality.isEmpty {
                    Text(quality)
                        .font(DesignTokens.Typography.indexMono)
                        .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                        .padding(.horizontal, DesignTokens.Spacing.sm)
                        .padding(.vertical, DesignTokens.Spacing.xs)
                        .background(
                            RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                                .fill(DesignTokens.Colors.elevatedSurface(colorScheme))
                        )
                }

                Spacer()

                Button(action: onToggleBookmark) {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(
                            isBookmarked
                                ? DesignTokens.Colors.accentText(colorScheme)
                                : DesignTokens.Colors.secondaryText(colorScheme)
                        )
                        .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isBookmarked ? "Remove bookmark for \(item.title)" : "Bookmark \(item.title)")
            }

            Text(item.title)
                .font(DesignTokens.Typography.headline)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                .lineLimit(2)

            if !item.primarySubtitle.isEmpty {
                Text(item.primarySubtitle)
                    .font(DesignTokens.Typography.label)
                    .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                    .lineLimit(2)
            }

            Text(item.synopsis)
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                .lineLimit(3)

            NavigationLink(value: item) {
                HStack(spacing: DesignTokens.Spacing.xs) {
                    Text("Inspect Title")
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(CatalogPrimaryButtonStyle())
            .padding(.top, DesignTokens.Spacing.xs)
        }
    }
}

struct PosterTileView: View {
    @Environment(\.colorScheme) private var colorScheme

    let item: CatalogTitle
    let width: CGFloat?

    init(item: CatalogTitle, width: CGFloat? = nil) {
        self.item = item
        self.width = width
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            ZStack(alignment: .topTrailing) {
                PosterArtworkView(
                    url: item.posterURL,
                    monogram: item.monogram,
                    cornerRadius: DesignTokens.Radius.sm
                )

                if let quality = item.qualityLabel, !quality.isEmpty {
                    Text(quality)
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                                .fill(DesignTokens.Colors.posterScrim)
                        )
                        .padding(6)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(DesignTokens.Typography.body.weight(.semibold))
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if !item.genres.isEmpty || item.releaseYear != nil {
                    Text(tileMetaLine)
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        .lineLimit(1)
                }
            }
        }
        .frame(width: width, alignment: .topLeading)
        .contentShape(Rectangle())
    }

    private var tileMetaLine: String {
        var parts: [String] = []
        if let year = item.releaseYear {
            parts.append(year)
        }
        if let firstGenre = item.genres.first {
            parts.append(firstGenre)
        }
        return parts.joined(separator: " • ")
    }
}

struct LatestReleaseRowView: View {
    @Environment(\.colorScheme) private var colorScheme

    let item: CatalogTitle
    let isBookmarked: Bool
    let onToggleBookmark: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: DesignTokens.Spacing.md) {
            NavigationLink(value: item) {
                HStack(alignment: .top, spacing: DesignTokens.Spacing.md) {
                    PosterArtworkView(
                        url: item.posterURL,
                        monogram: item.monogram,
                        cornerRadius: DesignTokens.Radius.sm
                    )
                    .frame(width: 68)

                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                        Text(item.title)
                            .font(DesignTokens.Typography.rowTitle)
                            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)

                        if !item.primarySubtitle.isEmpty {
                            Text(item.primarySubtitle)
                                .font(DesignTokens.Typography.label)
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                                .lineLimit(2)
                        }

                        HStack(spacing: DesignTokens.Spacing.sm) {
                            if let quality = item.qualityLabel, !quality.isEmpty {
                                Text(quality)
                                    .font(DesignTokens.Typography.indexMono)
                                    .foregroundColor(DesignTokens.Colors.accentText(colorScheme))
                            }

                            Text(item.formattedDate)
                                .font(DesignTokens.Typography.indexMono)
                                .monospacedDigit()
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                        .padding(.top, 2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)

            Button(action: onToggleBookmark) {
                Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(
                        isBookmarked
                            ? DesignTokens.Colors.accentText(colorScheme)
                            : DesignTokens.Colors.secondaryText(colorScheme)
                    )
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isBookmarked ? "Remove bookmark for \(item.title)" : "Bookmark \(item.title)")
        }
        .padding(DesignTokens.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
    }
}
