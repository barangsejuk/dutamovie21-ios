import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var catalog: CatalogService
    @EnvironmentObject private var watchlist: WatchlistStore
    @Environment(\.colorScheme) private var scheme
    @AppStorage("dm21_appearance") private var appearanceRaw: String = AppAppearance.dark.rawValue
    @Binding var selectedTab: RootTab

    @State private var showMenuSheet = false
    @State private var selectedMenuRoute: CategoryRoute?
    @State private var showMenuRoute = false

    private var heroItem: MediaItem? {
        catalog.homeSections.first?.items.first ?? catalog.latestItems.first
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                DesignTokens.Colors.canvas(scheme).ignoresSafeArea()

                if catalog.isLoadingHome && catalog.homeSections.isEmpty {
                    loadingSkeleton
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
                            if let hero = heroItem {
                                heroBanner(hero)
                            } else {
                                Color.clear.frame(height: 64)
                            }

                            quickCategoryStrip

                            if !watchlist.recentItems.isEmpty {
                                continueWatchingShelf
                            }

                            ForEach(catalog.homeSections) { section in
                                sectionBlock(section)
                            }

                            if !catalog.trendingItems.isEmpty {
                                trendingBlock
                            }
                        }
                        .padding(.bottom, DesignTokens.Spacing.xl)
                    }
                    .ignoresSafeArea(edges: .top)
                    .refreshable {
                        await catalog.loadHome(force: true)
                    }
                }

                floatingHeader
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showMenuRoute) {
                if let route = selectedMenuRoute {
                    CategoryArchiveView(route: route)
                }
            }
            .sheet(isPresented: $showMenuSheet) {
                MenuSheetView(
                    selectedRoute: $selectedMenuRoute,
                    showMenuRoute: $showMenuRoute,
                    appearanceRaw: $appearanceRaw
                )
            }
            .task {
                await catalog.loadHome()
            }
        }
    }

    private var floatingHeader: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            Button {
                showMenuSheet = true
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(DesignTokens.Colors.pureWhite)
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                    .background(DesignTokens.Colors.glassDark)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Open categories menu")

            HStack(spacing: 0) {
                Text("DUTAMOVIE")
                    .font(DesignTokens.Typography.brandTitle)
                    .foregroundColor(DesignTokens.Colors.pureWhite)
                Text("21")
                    .font(DesignTokens.Typography.brandTitle)
                    .foregroundColor(DesignTokens.Colors.gold)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(DesignTokens.Colors.glassDark)
            .clipShape(Capsule())

            Spacer()

            Button {
                selectedTab = .search
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignTokens.Colors.pureWhite)
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                    .background(DesignTokens.Colors.glassDark)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Search movies and series")
        }
        .padding(.horizontal, DesignTokens.Spacing.lg)
        .padding(.top, 6)
    }

    private func heroBanner(_ item: MediaItem) -> some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: item.posterURL) { phase in
                if case .success(let image) = phase {
                    image.resizable().scaledToFill()
                } else {
                    Color(hex: 0x1A1A22)
                }
            }
            .frame(height: 410)
            .frame(maxWidth: .infinity)
            .clipped()

            LinearGradient(
                colors: [
                    Color.black.opacity(0.45),
                    Color.black.opacity(0.15),
                    DesignTokens.Colors.canvas(scheme).opacity(0.85),
                    DesignTokens.Colors.canvas(scheme)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 410)

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                HStack(spacing: DesignTokens.Spacing.xs) {
                    if let quality = item.quality {
                        Text(quality)
                            .font(DesignTokens.Typography.badge)
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(DesignTokens.Colors.crimson)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                    if let rating = item.rating {
                        Text("★ \(rating)")
                            .font(DesignTokens.Typography.badge)
                            .foregroundColor(DesignTokens.Colors.gold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(DesignTokens.Colors.badgeScrim)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                }

                Text(item.title)
                    .font(DesignTokens.Typography.heroTitle)
                    .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                    .lineLimit(2)

                if let genres = item.genres {
                    Text(genres)
                        .font(DesignTokens.Typography.meta)
                        .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                        .lineLimit(1)
                }

                HStack(spacing: DesignTokens.Spacing.md) {
                    NavigationLink(destination: DetailView(item: item)) {
                        HStack(spacing: 6) {
                            Image(systemName: "play.fill")
                            Text("Watch Now")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(CrimsonActionButtonStyle())

                    Button {
                        watchlist.toggleSaved(item)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: watchlist.isSaved(item) ? "checkmark" : "plus")
                            Text(watchlist.isSaved(item) ? "Saved" : "My List")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(GlassActionButtonStyle())
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .padding(.bottom, DesignTokens.Spacing.md)
        }
    }

    private var quickCategoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(CategoryRoute.all.filter { $0.group == .main || $0.id == "semi-all" }) { route in
                    NavigationLink(destination: CategoryArchiveView(route: route)) {
                        Text(route.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                            .padding(.horizontal, DesignTokens.Spacing.md)
                            .frame(minHeight: 38)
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

    private var continueWatchingShelf: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text("Continue Watching")
                .font(DesignTokens.Typography.sectionHeader)
                .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                .padding(.horizontal, DesignTokens.Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: DesignTokens.Spacing.md) {
                    ForEach(watchlist.recentItems.prefix(12)) { item in
                        NavigationLink(destination: DetailView(item: item)) {
                            PosterCardView(item: item, width: 122)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.lg)
            }
        }
    }

    private func sectionBlock(_ section: HomeSection) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            HStack(alignment: .center) {
                Text(section.title)
                    .font(DesignTokens.Typography.sectionHeader)
                    .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                    .lineLimit(1)

                Spacer()

                if let moreURL = section.moreURL {
                    NavigationLink(
                        destination: CategoryArchiveView(
                            route: CategoryRoute(id: section.id, title: section.title, url: moreURL, group: .main)
                        )
                    ) {
                        HStack(spacing: 4) {
                            Text("See All")
                            Image(systemName: "chevron.right")
                                .font(.caption2.weight(.bold))
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(DesignTokens.Colors.crimson)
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
                .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                .padding(.horizontal, DesignTokens.Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: DesignTokens.Spacing.md) {
                    ForEach(Array(catalog.trendingItems.prefix(10).enumerated()), id: \.element.id) { index, item in
                        NavigationLink(destination: DetailView(item: item)) {
                            HStack(alignment: .bottom, spacing: -12) {
                                Text("\(index + 1)")
                                    .font(.system(size: 56, weight: .black))
                                    .foregroundColor(DesignTokens.Colors.crimson.opacity(0.9))
                                    .zIndex(1)

                                PosterCardView(item: item, width: 116)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.lg)
            }
        }
    }

    private var loadingSkeleton: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xl) {
                Rectangle()
                    .fill(DesignTokens.Colors.elevated(scheme))
                    .frame(height: 380)

                ForEach(0..<3, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(DesignTokens.Colors.elevated(scheme))
                            .frame(width: 140, height: 18)
                            .padding(.horizontal, DesignTokens.Spacing.lg)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: DesignTokens.Spacing.md) {
                                ForEach(0..<4, id: \.self) { _ in
                                    LoadingCardView(width: 126)
                                }
                            }
                            .padding(.horizontal, DesignTokens.Spacing.lg)
                        }
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}

struct MenuSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @Binding var selectedRoute: CategoryRoute?
    @Binding var showMenuRoute: Bool
    @Binding var appearanceRaw: String

    @State private var expandSemi = true
    @State private var expandGenre = false
    @State private var expandCountry = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CategoryRoute.all.filter { $0.group == .main }) { route in
                        menuButton(route.title, icon: iconFor(route.id)) {
                            selectedRoute = route
                            showMenuRoute = true
                            dismiss()
                        }
                    }
                }

                Section {
                    DisclosureGroup("Semi", isExpanded: $expandSemi) {
                        ForEach(CategoryRoute.all.filter { $0.group == .semi }) { route in
                            menuButton(route.title, icon: nil) {
                                selectedRoute = route
                                showMenuRoute = true
                                dismiss()
                            }
                        }
                    }
                    .tint(DesignTokens.Colors.crimson)
                }

                Section {
                    DisclosureGroup("Genre", isExpanded: $expandGenre) {
                        ForEach(CategoryRoute.all.filter { $0.group == .genre }) { route in
                            menuButton(route.title, icon: nil) {
                                selectedRoute = route
                                showMenuRoute = true
                                dismiss()
                            }
                        }
                    }
                    .tint(DesignTokens.Colors.crimson)

                    DisclosureGroup("Country", isExpanded: $expandCountry) {
                        ForEach(CategoryRoute.all.filter { $0.group == .country }) { route in
                            menuButton(route.title, icon: nil) {
                                selectedRoute = route
                                showMenuRoute = true
                                dismiss()
                            }
                        }
                    }
                    .tint(DesignTokens.Colors.crimson)
                }

                Section("Appearance") {
                    Picker("Theme", selection: $appearanceRaw) {
                        ForEach(AppAppearance.allCases, id: \.rawValue) { mode in
                            Text(mode.rawValue).tag(mode.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("DUTAMOVIE21")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                    }
                    .accessibilityLabel("Close menu")
                }
            }
        }
    }

    private func menuButton(_ title: String, icon: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: DesignTokens.Spacing.md) {
                if let icon {
                    Image(systemName: icon)
                        .foregroundColor(DesignTokens.Colors.crimson)
                        .frame(width: 22)
                }
                Text(title)
                    .font(DesignTokens.Typography.body.weight(.medium))
                    .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
            }
            .frame(minHeight: DesignTokens.minimumTapTarget)
        }
    }

    private func iconFor(_ id: String) -> String {
        switch id {
        case "movie", "box-office": return "film"
        case "serial-tv": return "tv"
        case "kelas-bintang": return "star.fill"
        case "jav-hd": return "play.rectangle.fill"
        case "animasi": return "sparkles.tv"
        default: return "tag"
        }
    }
}
