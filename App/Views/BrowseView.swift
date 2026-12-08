import SwiftUI

struct BrowseView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var selectedGroup: CategoryRoute.GroupKind = .main

    private var routesForGroup: [CategoryRoute] {
        CategoryRoute.all.filter { $0.group == selectedGroup }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Category Group", selection: $selectedGroup) {
                    ForEach(CategoryRoute.GroupKind.allCases, id: \.self) { group in
                        Text(group.rawValue).tag(group)
                    }
                }
                .pickerStyle(.segmented)
                .padding(DesignTokens.Spacing.lg)

                List(routesForGroup) { route in
                    NavigationLink(destination: CategoryArchiveView(route: route)) {
                        HStack {
                            Text(route.title)
                                .font(DesignTokens.Typography.body.weight(.medium))
                                .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                            Spacer()
                        }
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                    }
                    .listRowBackground(DesignTokens.Colors.surface(scheme))
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .background(DesignTokens.Colors.canvas(scheme))
            .navigationTitle("Browse Catalog")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct CategoryArchiveView: View {
    @EnvironmentObject private var catalog: CatalogService
    @Environment(\.colorScheme) private var scheme
    let route: CategoryRoute

    @State private var items: [MediaItem] = []
    @State private var page = 1
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var hasMore = true
    @State private var errorMessage: String?

    private let columns = [
        GridItem(.adaptive(minimum: 112, maximum: 150), spacing: DesignTokens.Spacing.md)
    ]

    var body: some View {
        Group {
            if isLoading && items.isEmpty {
                StatePlaceholderView(
                    icon: "film",
                    title: "Loading \(route.title)",
                    message: "Fetching titles from DutaMovie21..."
                )
            } else if let errorMessage, items.isEmpty {
                StatePlaceholderView(
                    icon: "wifi.exclamationmark",
                    title: "Failed to Load",
                    message: errorMessage,
                    retryTitle: "Retry"
                ) {
                    Task { await loadInitial() }
                }
            } else if items.isEmpty {
                StatePlaceholderView(
                    icon: "tray",
                    title: "No Titles Found",
                    message: "This category currently has no items."
                )
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: DesignTokens.Spacing.md) {
                        ForEach(items) { item in
                            NavigationLink(destination: DetailView(item: item)) {
                                PosterCardView(item: item, width: 112)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(DesignTokens.Spacing.lg)

                    if hasMore {
                        Button {
                            Task { await loadNextPage() }
                        } label: {
                            if isLoadingMore {
                                ProgressView().tint(DesignTokens.Colors.pureWhite)
                            } else {
                                Text("Load More")
                            }
                        }
                        .buttonStyle(GreenSecondaryButtonStyle())
                        .disabled(isLoadingMore)
                        .padding(.bottom, DesignTokens.Spacing.xl)
                    }
                }
                .refreshable {
                    await loadInitial()
                }
            }
        }
        .background(DesignTokens.Colors.canvas(scheme))
        .navigationTitle(route.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if items.isEmpty {
                await loadInitial()
            }
        }
    }

    private func loadInitial() async {
        isLoading = true
        errorMessage = nil
        page = 1
        do {
            let fetched = try await catalog.fetchArchive(url: route.url, page: 1)
            items = fetched
            hasMore = !fetched.isEmpty
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func loadNextPage() async {
        guard !isLoadingMore else { return }
        isLoadingMore = true
        let nextPage = page + 1
        do {
            let fetched = try await catalog.fetchArchive(url: route.url, page: nextPage)
            let existingIDs = Set(items.map(\.id))
            let unique = fetched.filter { !existingIDs.contains($0.id) }
            if unique.isEmpty {
                hasMore = false
            } else {
                items.append(contentsOf: unique)
                page = nextPage
            }
        } catch {
            hasMore = false
        }
        isLoadingMore = false
    }
}
