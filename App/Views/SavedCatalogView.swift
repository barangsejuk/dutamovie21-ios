import SwiftUI

private enum SavedSegment: String, CaseIterable, Identifiable {
    case bookmarks = "Watchlist"
    case recent = "Recently Viewed"

    var id: String { rawValue }
}

struct SavedCatalogView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var catalogStore: CatalogStore

    @State private var selectedSegment: SavedSegment = .bookmarks
    @State private var isConfirmingClear = false

    private var displayedTitles: [CatalogTitle] {
        let base = selectedSegment == .bookmarks
            ? catalogStore.bookmarks
            : catalogStore.recentlyViewed
        if catalogStore.safeCatalogFilter {
            return base.filter { !$0.isRestricted }
        }
        return base
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: DesignTokens.Spacing.md) {
                Picker("Saved View", selection: $selectedSegment) {
                    ForEach(SavedSegment.allCases) { segment in
                        Text(segment.rawValue).tag(segment)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.top, DesignTokens.Spacing.sm)

                if displayedTitles.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        LazyVStack(spacing: DesignTokens.Spacing.sm) {
                            ForEach(displayedTitles) { item in
                                LatestReleaseRowView(
                                    item: item,
                                    isBookmarked: catalogStore.isBookmarked(item),
                                    onToggleBookmark: { catalogStore.toggleBookmark(item) }
                                )
                            }
                        }
                        .padding(.horizontal, DesignTokens.Spacing.lg)
                        .padding(.bottom, DesignTokens.Spacing.xl)
                    }
                }
            }
            .background(DesignTokens.Colors.canvas(colorScheme).ignoresSafeArea())
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !displayedTitles.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") {
                            isConfirmingClear = true
                        }
                    }
                }
            }
            .confirmationDialog(
                selectedSegment == .bookmarks ? "Clear Watchlist?" : "Clear Recently Viewed?",
                isPresented: $isConfirmingClear,
                titleVisibility: .visible
            ) {
                Button(
                    selectedSegment == .bookmarks ? "Clear All Bookmarks" : "Clear History",
                    role: .destructive
                ) {
                    if selectedSegment == .bookmarks {
                        catalogStore.clearBookmarks()
                    } else {
                        catalogStore.clearRecentlyViewed()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .navigationDestination(for: CatalogTitle.self) { title in
                TitleDetailView(item: title)
            }
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        switch selectedSegment {
        case .bookmarks:
            StateMessageView(
                symbol: "bookmark",
                title: "Your Watchlist Is Empty",
                message: "Tap the bookmark icon on any title in Catalog or Browse to save it here."
            )
        case .recent:
            StateMessageView(
                symbol: "clock",
                title: "No Recently Viewed Titles",
                message: "Titles you inspect will appear here for quick return."
            )
        }
    }
}
