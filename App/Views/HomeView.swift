import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var catalog: CatalogService
    @Environment(\.colorScheme) private var scheme
    @AppStorage("dm21_appearance") private var appearanceRaw: String = AppAppearance.system.rawValue
    @Binding var selectedTab: RootTab

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                brandHeader

                if catalog.isLoadingHome && catalog.homeSections.isEmpty {
                    StatePlaceholderView(
                        icon: "film",
                        title: "Loading Catalog",
                        message: "Fetching movies and series from DutaMovie21..."
                    )
                } else if let error = catalog.homeError, catalog.homeSections.isEmpty {
                    StatePlaceholderView(
                        icon: "wifi.exclamationmark",
                        title: "Unable to Load",
                        message: error,
                        retryTitle: "Retry"
                    ) {
                        Task { await catalog.loadHome(force: true) }
                    }
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: DesignTokens.Spacing.xl) {
                            quickCategoryStrip

                            ForEach(catalog.homeSections) { section in
                                sectionBlock(section)
                            }

                            if !catalog.trendingItems.isEmpty {
                                trendingBlock
                            }
                        }
                        .padding(.vertical, DesignTokens.Spacing.lg)
                    }
                    .refreshable {
                        await catalog.loadHome(force: true)
                    }
                }
            }
            .background(DesignTokens.Colors.canvas(scheme))
            .navigationBarHidden(true)
            .task {
                await catalog.loadHome()
            }
        }
    }

    private var brandHeader: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            HStack(spacing: 0) {
                Text("DUTAMOVIE")
                    .font(DesignTokens.Typography.brandTitle)
                    .foregroundColor(DesignTokens.Colors.pureWhite)
                Text("21")
                    .font(DesignTokens.Typography.brandTitle)
                    .foregroundColor(Color(hex: 0xF5A623))
            }

            Spacer()

            Button {
                selectedTab = .search
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignTokens.Colors.pureWhite)
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
            }
            .accessibilityLabel("Search movies and series")

            Menu {
                ForEach(AppAppearance.allCases, id: \.rawValue) { mode in
                    Button {
                        appearanceRaw = mode.rawValue
                    } label: {
                        HStack {
                            Text(mode.rawValue)
                            if appearanceRaw == mode.rawValue {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                Image(systemName: scheme == .dark ? "moon.fill" : "sun.max.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignTokens.Colors.pureWhite)
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
            }
            .accessibilityLabel("Change appearance theme")
        }
        .padding(.horizontal, DesignTokens.Spacing.lg)
        .padding(.vertical, DesignTokens.Spacing.xs)
        .background(DesignTokens.Colors.crimson)
    }

    private var quickCategoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(CategoryRoute.all.prefix(8)) { route in
                    NavigationLink(destination: CategoryArchiveView(route: route)) {
                        Text(route.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                            .padding(.horizontal, DesignTokens.Spacing.md)
                            .frame(minHeight: 36)
                            .background(DesignTokens.Colors.surface(scheme))
                            .overlay(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.md)
                                    .stroke(DesignTokens.Colors.hairline(scheme), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)
        }
    }

    private func sectionBlock(_ section: HomeSection) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack(alignment: .center) {
                Text(section.title)
                    .font(DesignTokens.Typography.sectionHeader)
                    .foregroundColor(DesignTokens.Colors.crimson)
                    .lineLimit(1)

                Spacer()

                if let moreURL = section.moreURL {
                    NavigationLink(
                        destination: CategoryArchiveView(
                            route: CategoryRoute(id: section.id, title: section.title, url: moreURL, group: .main)
                        )
                    ) {
                        Text("SEE MORE")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(DesignTokens.Colors.actionGreen)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                    .frame(minHeight: DesignTokens.minimumTapTarget)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: DesignTokens.Spacing.md) {
                    ForEach(section.items) { item in
                        NavigationLink(destination: DetailView(item: item)) {
                            PosterCardView(item: item, width: 126)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.lg)
            }
        }
    }

    private var trendingBlock: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text("Trending Today")
                .font(DesignTokens.Typography.sectionHeader)
                .foregroundColor(DesignTokens.Colors.crimson)
                .padding(.horizontal, DesignTokens.Spacing.lg)

            VStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(Array(catalog.trendingItems.prefix(10).enumerated()), id: \.element.id) { index, item in
                    NavigationLink(destination: DetailView(item: item)) {
                        HStack(spacing: DesignTokens.Spacing.md) {
                            Text("\(index + 1)")
                                .font(.system(size: 15, weight: .bold, design: .monospaced))
                                .foregroundColor(DesignTokens.Colors.crimson)
                                .frame(width: 26, alignment: .center)

                            AsyncImage(url: item.posterURL) { phase in
                                if case .success(let image) = phase {
                                    image.resizable().scaledToFill()
                                } else {
                                    Color(hex: 0x2C2C32)
                                }
                            }
                            .frame(width: 44, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))

                            Text(item.title)
                                .font(DesignTokens.Typography.cardTitle)
                                .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                        }
                        .padding(DesignTokens.Spacing.sm)
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                        .background(DesignTokens.Colors.surface(scheme))
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)
        }
    }
}
