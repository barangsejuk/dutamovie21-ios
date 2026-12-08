import SwiftUI

struct SavedView: View {
    @EnvironmentObject private var watchlist: WatchlistStore
    @Environment(\.colorScheme) private var scheme
    @State private var segment = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Saved Filter", selection: $segment) {
                    Text("Watchlist (\(watchlist.savedItems.count))").tag(0)
                    Text("Recent (\(watchlist.recentItems.count))").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(DesignTokens.Spacing.lg)

                let items = segment == 0 ? watchlist.savedItems : watchlist.recentItems

                if items.isEmpty {
                    StatePlaceholderView(
                        icon: segment == 0 ? "bookmark" : "clock",
                        title: segment == 0 ? "Watchlist Is Empty" : "No Recent History",
                        message: segment == 0
                            ? "Tap Save on any movie or series to bookmark it here."
                            : "Titles you open will appear here for quick access."
                    )
                } else {
                    List {
                        ForEach(items) { item in
                            NavigationLink(destination: DetailView(item: item)) {
                                HStack(spacing: DesignTokens.Spacing.md) {
                                    AsyncImage(url: item.posterURL) { phase in
                                        if case .success(let image) = phase {
                                            image.resizable().scaledToFill()
                                        } else {
                                            Color(hex: 0x2C2C32)
                                        }
                                    }
                                    .frame(width: 48, height: 72)
                                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.title)
                                            .font(DesignTokens.Typography.cardTitle)
                                            .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                                            .lineLimit(2)

                                        HStack(spacing: 6) {
                                            if let quality = item.quality {
                                                Text(quality)
                                                    .font(DesignTokens.Typography.badge)
                                                    .foregroundColor(DesignTokens.Colors.pureWhite)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(DesignTokens.Colors.crimson)
                                                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                                            }
                                            if let rating = item.rating {
                                                Text("Rating: \(rating)")
                                                    .font(DesignTokens.Typography.meta)
                                                    .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .listRowBackground(DesignTokens.Colors.surface(scheme))
                        }
                        .onDelete { offsets in
                            if segment == 0 {
                                for idx in offsets {
                                    watchlist.toggleSaved(items[idx])
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(DesignTokens.Colors.canvas(scheme))
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if segment == 1 && !watchlist.recentItems.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear") {
                            watchlist.clearRecent()
                        }
                        .foregroundColor(DesignTokens.Colors.crimson)
                    }
                }
            }
        }
    }
}
