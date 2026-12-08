import SwiftUI

struct TitleDetailView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var catalogStore: CatalogStore

    let item: CatalogTitle

    @State private var isShowingSafari = false

    private var bookmarked: Bool {
        catalogStore.isBookmarked(item)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                headerSection
                actionSection
                if !item.genres.isEmpty {
                    tagSection(title: "Genres", values: item.genres)
                }
                synopsisSection
                if !item.directors.isEmpty || !item.cast.isEmpty || !item.countries.isEmpty {
                    creditsSection
                }
                sourceNotice
            }
            .padding(DesignTokens.Spacing.lg)
        }
        .background(DesignTokens.Colors.canvas(colorScheme).ignoresSafeArea())
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isShowingSafari) {
            if let url = item.linkURL {
                SafariWebView(url: url)
                    .ignoresSafeArea()
            }
        }
        .onAppear {
            catalogStore.recordView(item)
        }
    }

    private var headerSection: some View {
        HStack(alignment: .top, spacing: DesignTokens.Spacing.lg) {
            PosterArtworkView(
                url: item.posterURL,
                monogram: item.monogram,
                cornerRadius: DesignTokens.Radius.sm
            )
            .frame(width: 132)

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text(item.title)
                    .font(DesignTokens.Typography.headline)
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

                HStack(spacing: DesignTokens.Spacing.sm) {
                    if let year = item.releaseYear, !year.isEmpty {
                        metadataBadge(year, highlighted: false)
                    }
                    if let quality = item.qualityLabel, !quality.isEmpty {
                        metadataBadge(quality, highlighted: true)
                    }
                }

                if !item.countries.isEmpty {
                    Text(item.countries.joined(separator: ", "))
                        .font(DesignTokens.Typography.body)
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                }

                Text("Updated \(item.formattedDate)")
                    .font(DesignTokens.Typography.indexMono)
                    .monospacedDigit()
                    .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
            }
        }
        .padding(DesignTokens.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
    }

    private var actionSection: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            if item.linkURL != nil {
                Button {
                    isShowingSafari = true
                } label: {
                    Label("Open Official Listing", systemImage: "safari")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CatalogPrimaryButtonStyle())
            }

            HStack(spacing: DesignTokens.Spacing.sm) {
                Button {
                    catalogStore.toggleBookmark(item)
                } label: {
                    Label(
                        bookmarked ? "Saved in Watchlist" : "Bookmark",
                        systemImage: bookmarked ? "bookmark.fill" : "bookmark"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(CatalogSecondaryButtonStyle())

                if let url = item.linkURL {
                    ShareLink(item: url) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(CatalogSecondaryButtonStyle())
                }
            }
        }
    }

    private func tagSection(title: String, values: [String]) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            Text(title)
                .font(DesignTokens.Typography.rowTitle)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    ForEach(values, id: \.self) { value in
                        Text(value)
                            .font(DesignTokens.Typography.label)
                            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            .padding(.horizontal, DesignTokens.Spacing.md)
                            .padding(.vertical, DesignTokens.Spacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                    .fill(DesignTokens.Colors.surface(colorScheme))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                    .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
                            )
                    }
                }
            }
        }
    }

    private var synopsisSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            Text("Synopsis")
                .font(DesignTokens.Typography.rowTitle)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

            Text(item.synopsis)
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DesignTokens.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
    }

    private var creditsSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text("Credits & Origin")
                .font(DesignTokens.Typography.rowTitle)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

            if !item.directors.isEmpty {
                creditRow(label: "Director", value: item.directors.joined(separator: ", "))
            }
            if !item.cast.isEmpty {
                creditRow(label: "Cast", value: item.cast.joined(separator: ", "))
            }
            if !item.countries.isEmpty {
                creditRow(label: "Country", value: item.countries.joined(separator: ", "))
            }
        }
        .padding(DesignTokens.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
    }

    private func creditRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(DesignTokens.Typography.label)
                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
            Text(value)
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
        }
    }

    private var sourceNotice: some View {
        Text("Metadata fetched from the public WordPress catalog on arringtonaccuracy.com.")
            .font(DesignTokens.Typography.label)
            .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func metadataBadge(_ text: String, highlighted: Bool) -> some View {
        Text(text)
            .font(DesignTokens.Typography.indexMono)
            .monospacedDigit()
            .foregroundColor(highlighted ? DesignTokens.Colors.onCrimson : DesignTokens.Colors.primaryText(colorScheme))
            .padding(.horizontal, DesignTokens.Spacing.sm)
            .padding(.vertical, DesignTokens.Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                    .fill(highlighted ? DesignTokens.Colors.dutaCrimson : DesignTokens.Colors.elevatedSurface(colorScheme))
            )
    }
}
