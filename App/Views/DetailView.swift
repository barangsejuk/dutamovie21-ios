import SwiftUI

struct DetailView: View {
    @EnvironmentObject private var catalog: CatalogService
    @EnvironmentObject private var watchlist: WatchlistStore
    @Environment(\.colorScheme) private var scheme

    let item: MediaItem

    @State private var detail: MediaDetail?
    @State private var isLoading = true
    @State private var errorMessage: String?

    @State private var activeEmbedURL: URL?
    @State private var selectedServerID: String?
    @State private var selectedEpisodeID: String?
    @State private var isSwitchingStream = false
    @State private var showFullPlayer = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                headerHero

                if isLoading {
                    StatePlaceholderView(
                        icon: "film",
                        title: "Loading Details",
                        message: "Fetching stream servers and synopsis..."
                    )
                } else if let errorMessage {
                    StatePlaceholderView(
                        icon: "wifi.exclamationmark",
                        title: "Unable to Load Details",
                        message: errorMessage,
                        retryTitle: "Retry"
                    ) {
                        Task { await loadDetail() }
                    }
                } else if let detail {
                    actionBar(detail)

                    if let embedURL = activeEmbedURL {
                        inlinePlayerSection(embedURL: embedURL, detail: detail)
                    }

                    if !detail.episodes.isEmpty {
                        episodesSection(detail.episodes)
                    }

                    synopsisSection(detail.synopsis)

                    if !detail.metadata.isEmpty {
                        metadataSection(detail.metadata)
                    }

                    if !detail.related.isEmpty {
                        relatedSection(detail.related)
                    }
                }
            }
            .padding(.bottom, DesignTokens.Spacing.xl)
        }
        .background(DesignTokens.Colors.canvas(scheme))
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    watchlist.toggleSaved(item)
                } label: {
                    Image(systemName: watchlist.isSaved(item) ? "bookmark.fill" : "bookmark")
                        .foregroundColor(DesignTokens.Colors.crimson)
                }
                .accessibilityLabel(watchlist.isSaved(item) ? "Remove from watchlist" : "Save to watchlist")
            }
        }
        .sheet(isPresented: $showFullPlayer) {
            if let embedURL = activeEmbedURL {
                VideoPlayerSheet(title: item.title, embedURL: embedURL)
            }
        }
        .task {
            watchlist.recordRecent(item)
            await loadDetail()
        }
    }

    private var headerHero: some View {
        HStack(alignment: .top, spacing: DesignTokens.Spacing.lg) {
            PosterCardView(item: item, width: 118)

            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text(item.title)
                    .font(DesignTokens.Typography.sectionHeader)
                    .foregroundColor(DesignTokens.Colors.primaryText(scheme))

                HStack(spacing: DesignTokens.Spacing.xs) {
                    if let quality = item.quality {
                        Text(quality)
                            .font(DesignTokens.Typography.badge)
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(DesignTokens.Colors.crimson)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                    if let rating = item.rating {
                        Text("Rating: \(rating)")
                            .font(DesignTokens.Typography.meta)
                            .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                    }
                }

                if let genres = item.genres {
                    Text(genres)
                        .font(DesignTokens.Typography.meta)
                        .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                        .lineLimit(2)
                }

                if let duration = item.duration {
                    Text("Duration: \(duration)")
                        .font(DesignTokens.Typography.meta)
                        .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, DesignTokens.Spacing.lg)
        .padding(.top, DesignTokens.Spacing.lg)
    }

    private func actionBar(_ detail: MediaDetail) -> some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            if activeEmbedURL != nil {
                Button("WATCH FULLSCREEN") {
                    showFullPlayer = true
                }
                .buttonStyle(CrimsonActionButtonStyle())
            } else if let firstEp = detail.episodes.first {
                Button("WATCH EPISODE 1") {
                    Task { await selectEpisode(firstEp) }
                }
                .buttonStyle(CrimsonActionButtonStyle())
            }

            if let trailerURL = detail.trailerURL {
                Link(destination: trailerURL) {
                    Text("TRAILER")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(GreenSecondaryButtonStyle())
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.lg)
    }

    private func inlinePlayerSection(embedURL: URL, detail: MediaDetail) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            ZStack {
                EmbedWebView(url: embedURL)
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))

                if isSwitchingStream {
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.lg)
                        .fill(Color.black.opacity(0.6))
                    ProgressView().tint(DesignTokens.Colors.pureWhite)
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)

            if !detail.servers.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DesignTokens.Spacing.sm) {
                        ForEach(detail.servers) { server in
                            let isSelected = selectedServerID == server.id
                            Button(server.name) {
                                Task { await selectServer(server) }
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(isSelected ? DesignTokens.Colors.pureWhite : DesignTokens.Colors.primaryText(scheme))
                            .padding(.horizontal, 12)
                            .frame(minHeight: DesignTokens.minimumTapTarget)
                            .background(isSelected ? DesignTokens.Colors.crimson : DesignTokens.Colors.surface(scheme))
                            .overlay(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm)
                                    .stroke(DesignTokens.Colors.hairline(scheme), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                        }
                    }
                    .padding(.horizontal, DesignTokens.Spacing.lg)
                }
            }
        }
    }

    private func episodesSection(_ episodes: [EpisodeItem]) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            Text("Episodes")
                .font(DesignTokens.Typography.sectionHeader)
                .foregroundColor(DesignTokens.Colors.crimson)
                .padding(.horizontal, DesignTokens.Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DesignTokens.Spacing.sm) {
                    ForEach(episodes) { ep in
                        let isSelected = selectedEpisodeID == ep.id
                        Button(ep.label) {
                            Task { await selectEpisode(ep) }
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(isSelected ? DesignTokens.Colors.pureWhite : DesignTokens.Colors.primaryText(scheme))
                        .padding(.horizontal, 12)
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                        .background(isSelected ? DesignTokens.Colors.crimson : DesignTokens.Colors.surface(scheme))
                        .overlay(
                            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm)
                                .stroke(DesignTokens.Colors.hairline(scheme), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.lg)
            }
        }
    }

    private func synopsisSection(_ synopsis: String) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            Text("Synopsis")
                .font(DesignTokens.Typography.sectionHeader)
                .foregroundColor(DesignTokens.Colors.crimson)
            Text(synopsis)
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.primaryText(scheme))
        }
        .padding(DesignTokens.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DesignTokens.Colors.surface(scheme))
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
        .padding(.horizontal, DesignTokens.Spacing.lg)
    }

    private func metadataSection(_ rows: [MediaMetadataRow]) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            Text("Details")
                .font(DesignTokens.Typography.sectionHeader)
                .foregroundColor(DesignTokens.Colors.crimson)
            ForEach(rows) { row in
                HStack(alignment: .top) {
                    Text(row.label)
                        .font(DesignTokens.Typography.meta.weight(.bold))
                        .foregroundColor(DesignTokens.Colors.secondaryText(scheme))
                        .frame(width: 96, alignment: .leading)
                    Text(row.value)
                        .font(DesignTokens.Typography.meta)
                        .foregroundColor(DesignTokens.Colors.primaryText(scheme))
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(DesignTokens.Spacing.lg)
        .background(DesignTokens.Colors.surface(scheme))
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
        .padding(.horizontal, DesignTokens.Spacing.lg)
    }

    private func relatedSection(_ related: [MediaItem]) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text("Related Titles")
                .font(DesignTokens.Typography.sectionHeader)
                .foregroundColor(DesignTokens.Colors.crimson)
                .padding(.horizontal, DesignTokens.Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: DesignTokens.Spacing.md) {
                    ForEach(related) { rel in
                        NavigationLink(destination: DetailView(item: rel)) {
                            PosterCardView(item: rel, width: 118)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.lg)
            }
        }
    }

    private func loadDetail() async {
        isLoading = true
        errorMessage = nil
        do {
            let loaded = try await catalog.fetchDetail(for: item)
            detail = loaded
            selectedServerID = loaded.servers.first?.id
            if let firstEmbed = loaded.embedURLs.first {
                activeEmbedURL = firstEmbed
            } else if let firstEp = loaded.episodes.first {
                await selectEpisode(firstEp)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func selectServer(_ server: ServerOption) async {
        isSwitchingStream = true
        selectedServerID = server.id
        if let embeds = try? await catalog.fetchEmbedURLs(for: server.pageURL), let first = embeds.first {
            activeEmbedURL = first
        }
        isSwitchingStream = false
    }

    private func selectEpisode(_ ep: EpisodeItem) async {
        isSwitchingStream = true
        selectedEpisodeID = ep.id
        if let embeds = try? await catalog.fetchEmbedURLs(for: ep.pageURL), let first = embeds.first {
            activeEmbedURL = first
        }
        isSwitchingStream = false
    }
}
