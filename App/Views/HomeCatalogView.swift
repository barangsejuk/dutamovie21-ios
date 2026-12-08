import SwiftUI

struct HomeCatalogView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var catalogStore: CatalogStore

    let onOpenBrowse: (_ categoryID: Int?, _ countryID: Int?) -> Void

    var body: some View {
        NavigationStack {
            Group {
                switch catalogStore.homeStatus {
                case .idle, .loading:
                    if catalogStore.latestTitles.isEmpty {
                        StateMessageView(
                            symbol: "film",
                            title: "Loading Catalog",
                            message: "Fetching the latest releases, Box-Office highlights, and regional shelves from arringtonaccuracy.com.",
                            isLoading: true
                        )
                    } else {
                        catalogScrollContent
                    }
                case .failed(let errorText):
                    if catalogStore.latestTitles.isEmpty {
                        StateMessageView(
                            symbol: "exclamationmark.triangle",
                            title: "Catalog Unavailable",
                            message: errorText,
                            actionTitle: "Retry"
                        ) {
                            Task {
                                await catalogStore.loadHomeCatalog(force: true)
                            }
                        }
                    } else {
                        catalogScrollContent
                    }
                case .loaded:
                    if catalogStore.latestTitles.isEmpty && catalogStore.boxOfficeTitles.isEmpty {
                        StateMessageView(
                            symbol: "film.stack",
                            title: "No Titles Visible",
                            message: "No catalog entries matched your current filter settings. Try refreshing or adjusting Safe Catalog Filter in Settings.",
                            actionTitle: "Refresh Catalog"
                        ) {
                            Task {
                                await catalogStore.loadHomeCatalog(force: true)
                            }
                        }
                    } else {
                        catalogScrollContent
                    }
                }
            }
            .background(DesignTokens.Colors.canvas(colorScheme).ignoresSafeArea())
            .navigationBarHidden(true)
            .navigationDestination(for: CatalogTitle.self) { title in
                TitleDetailView(item: title)
            }
        }
    }

    private var catalogScrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xl) {
                headerBar
                    .padding(.horizontal, DesignTokens.Spacing.lg)

                if case .failed(let errorText) = catalogStore.homeStatus {
                    inlineErrorBanner(errorText)
                        .padding(.horizontal, DesignTokens.Spacing.lg)
                }

                if let spotlight = catalogStore.spotlightTitle {
                    FeaturedSpotlightCard(
                        item: spotlight,
                        isBookmarked: catalogStore.isBookmarked(spotlight),
                        onToggleBookmark: { catalogStore.toggleBookmark(spotlight) }
                    )
                    .padding(.horizontal, DesignTokens.Spacing.lg)
                }

                if !catalogStore.boxOfficeTitles.isEmpty {
                    posterShelf(
                        title: "Box-Office",
                        items: catalogStore.boxOfficeTitles,
                        categoryID: CatalogPresetID.boxOfficeCategory,
                        countryID: nil
                    )
                }

                if !catalogStore.seriesTitles.isEmpty {
                    posterShelf(
                        title: "Serial TV",
                        items: catalogStore.seriesTitles,
                        categoryID: CatalogPresetID.serialTVCategory,
                        countryID: nil
                    )
                }

                if !catalogStore.animationTitles.isEmpty {
                    posterShelf(
                        title: "Animation & Anime",
                        items: catalogStore.animationTitles,
                        categoryID: CatalogPresetID.animationCategory,
                        countryID: nil
                    )
                }

                if !catalogStore.indonesiaTitles.isEmpty {
                    posterShelf(
                        title: "Indonesian Cinema",
                        items: catalogStore.indonesiaTitles,
                        categoryID: nil,
                        countryID: CatalogPresetID.indonesiaCountry
                    )
                }

                if !catalogStore.latestTitles.isEmpty {
                    latestUpdatesSection
                        .padding(.horizontal, DesignTokens.Spacing.lg)
                }
            }
            .padding(.top, DesignTokens.Spacing.sm)
            .padding(.bottom, DesignTokens.Spacing.xxl)
        }
        .refreshable {
            await catalogStore.loadHomeCatalog(force: true)
        }
    }

    private var headerBar: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(DesignTokens.Colors.dutaCrimson)
                    .frame(width: 4, height: 26)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text("Dutamovie21")
                        .font(DesignTokens.Typography.displayLarge)
                        .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

                    Text("arringtonaccuracy.com catalog")
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                }
            }

            Spacer()

            Button {
                Task {
                    await catalogStore.loadHomeCatalog(force: true)
                }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                    .background(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                            .fill(DesignTokens.Colors.surface(colorScheme))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                            .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Refresh catalog")
        }
    }

    private func inlineErrorBanner(_ message: String) -> some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(DesignTokens.Colors.onDanger)
                .accessibilityHidden(true)

            Text(message)
                .font(DesignTokens.Typography.label)
                .foregroundColor(DesignTokens.Colors.onDanger)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button("Retry") {
                Task {
                    await catalogStore.loadHomeCatalog(force: true)
                }
            }
            .font(DesignTokens.Typography.label)
            .foregroundColor(DesignTokens.Colors.onDanger)
            .frame(minWidth: DesignTokens.minimumTapTarget, minHeight: DesignTokens.minimumTapTarget)
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .padding(.vertical, DesignTokens.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                .fill(DesignTokens.Colors.dangerBackground)
        )
    }

    private func posterShelf(
        title: String,
        items: [CatalogTitle],
        categoryID: Int?,
        countryID: Int?
    ) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack {
                Text(title)
                    .font(DesignTokens.Typography.headline)
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

                Spacer()

                Button {
                    onOpenBrowse(categoryID, countryID)
                } label: {
                    Text("See All")
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.accentText(colorScheme))
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: DesignTokens.Spacing.md) {
                    ForEach(items) { item in
                        NavigationLink(value: item) {
                            PosterTileView(item: item, width: 132)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.lg)
            }
        }
    }

    private var latestUpdatesSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack {
                Text("Latest Releases")
                    .font(DesignTokens.Typography.headline)
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

                Spacer()

                Button {
                    onOpenBrowse(nil, nil)
                } label: {
                    Text("Browse All")
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.accentText(colorScheme))
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
            }

            LazyVStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(catalogStore.latestTitles) { item in
                    LatestReleaseRowView(
                        item: item,
                        isBookmarked: catalogStore.isBookmarked(item),
                        onToggleBookmark: { catalogStore.toggleBookmark(item) }
                    )
                }
            }
        }
    }
}
