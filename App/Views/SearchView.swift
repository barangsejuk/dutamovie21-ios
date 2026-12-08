import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var catalog: CatalogService
    @Environment(\.colorScheme) private var scheme

    @State private var query = ""
    @State private var results: [MediaItem] = []
    @State private var isSearching = false
    @State private var hasSearched = false
    @State private var errorMessage: String?

    private let columns = [
        GridItem(.adaptive(minimum: 112, maximum: 150), spacing: DesignTokens.Spacing.md)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    TextField("Search movies or series...", text: $query)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.search)
                        .onSubmit {
                            Task { await performSearch() }
                        }

                    Button("Search") {
                        Task { await performSearch() }
                    }
                    .buttonStyle(CrimsonActionButtonStyle())
                    .disabled(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSearching)
                }
                .padding(DesignTokens.Spacing.lg)
                .background(DesignTokens.Colors.surface(scheme))

                Divider()

                if isSearching {
                    StatePlaceholderView(
                        icon: "magnifyingglass",
                        title: "Searching",
                        message: "Looking up \"\(query)\"..."
                    )
                } else if let errorMessage {
                    StatePlaceholderView(
                        icon: "wifi.exclamationmark",
                        title: "Search Failed",
                        message: errorMessage,
                        retryTitle: "Retry"
                    ) {
                        Task { await performSearch() }
                    }
                } else if !hasSearched {
                    StatePlaceholderView(
                        icon: "film.stack",
                        title: "Find Movies and Series",
                        message: "Enter a title, actor, or keyword above."
                    )
                } else if results.isEmpty {
                    StatePlaceholderView(
                        icon: "magnifyingglass",
                        title: "No Results",
                        message: "No titles matched \"\(query)\"."
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: DesignTokens.Spacing.md) {
                            ForEach(results) { item in
                                NavigationLink(destination: DetailView(item: item)) {
                                    PosterCardView(item: item, width: 112)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(DesignTokens.Spacing.lg)
                    }
                }
            }
            .background(DesignTokens.Colors.canvas(scheme))
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func performSearch() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isSearching = true
        errorMessage = nil
        hasSearched = true
        do {
            results = try await catalog.search(query: trimmed)
        } catch {
            errorMessage = error.localizedDescription
        }
        isSearching = false
    }
}
