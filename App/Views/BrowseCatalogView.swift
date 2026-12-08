import SwiftUI

struct BrowseCatalogView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @EnvironmentObject private var catalogStore: CatalogStore

    @State private var isShowingCountrySheet = false
    @FocusState private var isSearchFocused: Bool

    private var gridColumns: [GridItem] {
        let count = horizontalSizeClass == .regular ? 4 : 2
        return Array(repeating: GridItem(.flexible(), spacing: DesignTokens.Spacing.md), count: count)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: DesignTokens.Spacing.sm) {
                searchBarRow
                    .padding(.horizontal, DesignTokens.Spacing.lg)
                    .padding(.top, DesignTokens.Spacing.sm)

                categoryFilterStrip
                resultsContainer
            }
            .background(DesignTokens.Colors.canvas(colorScheme).ignoresSafeArea())
            .navigationTitle("Browse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingCountrySheet = true
                    } label: {
                        Label(selectedCountryLabel, systemImage: "globe")
                            .font(DesignTokens.Typography.label)
                    }
                }
            }
            .sheet(isPresented: $isShowingCountrySheet) {
                CountryFilterSheet()
            }
            .navigationDestination(for: CatalogTitle.self) { title in
                TitleDetailView(item: title)
            }
        }
    }

    private var selectedCountryLabel: String {
        if let countryID = catalogStore.selectedCountryID,
           let match = catalogStore.countries.first(where: { $0.id == countryID }) {
            return match.name
        }
        return "Country"
    }

    private var searchBarRow: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                    .accessibilityHidden(true)

                TextField("Search title, series, or year", text: $catalogStore.searchText)
                    .font(DesignTokens.Typography.body)
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                    .focused($isSearchFocused)
                    .submitLabel(.search)
                    .onSubmit {
                        Task {
                            await catalogStore.loadBrowse(reset: true)
                        }
                    }

                if !catalogStore.searchText.isEmpty {
                    Button {
                        catalogStore.searchText = ""
                        Task {
                            await catalogStore.loadBrowse(reset: true)
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                            .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear search text")
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.md)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(DesignTokens.Colors.surface(colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
            )

            Button("Search") {
                isSearchFocused = false
                Task {
                    await catalogStore.loadBrowse(reset: true)
                }
            }
            .buttonStyle(CatalogPrimaryButtonStyle())
        }
    }

    private var categoryFilterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                filterChip(
                    title: "All Genres",
                    isSelected: catalogStore.selectedCategoryID == nil
                ) {
                    catalogStore.selectedCategoryID = nil
                    Task {
                        await catalogStore.loadBrowse(reset: true)
                    }
                }

                ForEach(catalogStore.visibleCategories.prefix(18)) { category in
                    let active = catalogStore.selectedCategoryID == category.id
                    filterChip(
                        title: "\(category.name) (\(category.count))",
                        isSelected: active
                    ) {
                        catalogStore.selectedCategoryID = active ? nil : category.id
                        Task {
                            await catalogStore.loadBrowse(reset: true)
                        }
                    }
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .padding(.vertical, DesignTokens.Spacing.xs)
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(DesignTokens.Typography.label.weight(isSelected ? .bold : .semibold))
                .foregroundColor(
                    isSelected
                        ? DesignTokens.Colors.onCrimson
                        : DesignTokens.Colors.primaryText(colorScheme)
                )
                .padding(.horizontal, DesignTokens.Spacing.md)
                .frame(minHeight: DesignTokens.minimumTapTarget)
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                        .fill(
                            isSelected
                                ? DesignTokens.Colors.dutaCrimson
                                : DesignTokens.Colors.surface(colorScheme)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                        .stroke(
                            isSelected
                                ? DesignTokens.Colors.dutaCrimson
                                : DesignTokens.Colors.hairline(colorScheme),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var resultsContainer: some View {
        switch catalogStore.browseStatus {
        case .idle, .loading:
            StateMessageView(
                symbol: "magnifyingglass",
                title: "Searching Catalog",
                message: "Loading matching films and series from arringtonaccuracy.com.",
                isLoading: true
            )
        case .failed(let errorText):
            StateMessageView(
                symbol: "exclamationmark.triangle",
                title: "Search Failed",
                message: errorText,
                actionTitle: "Retry"
            ) {
                Task {
                    await catalogStore.loadBrowse(reset: true)
                }
            }
        case .loaded:
            if catalogStore.browseTitles.isEmpty {
                StateMessageView(
                    symbol: "film",
                    title: "No Matching Titles",
                    message: "No catalog items matched your current search or filters.",
                    actionTitle: "Reset Filters"
                ) {
                    Task {
                        await catalogStore.resetBrowseFilters()
                    }
                }
            } else {
                ScrollView {
                    VStack(spacing: DesignTokens.Spacing.lg) {
                        if catalogStore.selectedCountryID != nil {
                            activeCountryBanner
                        }

                        LazyVGrid(columns: gridColumns, spacing: DesignTokens.Spacing.lg) {
                            ForEach(catalogStore.browseTitles) { item in
                                NavigationLink(value: item) {
                                    PosterTileView(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if catalogStore.hasMoreBrowsePages {
                            Button {
                                Task {
                                    await catalogStore.loadBrowse(reset: false)
                                }
                            } label: {
                                if catalogStore.isLoadingMoreBrowse {
                                    ProgressView()
                                        .tint(DesignTokens.Colors.onCrimson)
                                        .frame(maxWidth: .infinity)
                                } else {
                                    Text("Load More Titles")
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .buttonStyle(CatalogPrimaryButtonStyle())
                            .disabled(catalogStore.isLoadingMoreBrowse)
                        }
                    }
                    .padding(DesignTokens.Spacing.lg)
                }
            }
        }
    }

    private var activeCountryBanner: some View {
        HStack {
            Text("Country filter: \(selectedCountryLabel)")
                .font(DesignTokens.Typography.label)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

            Spacer()

            Button("Clear") {
                catalogStore.selectedCountryID = nil
                Task {
                    await catalogStore.loadBrowse(reset: true)
                }
            }
            .font(DesignTokens.Typography.label)
            .foregroundColor(DesignTokens.Colors.accentText(colorScheme))
            .frame(minWidth: DesignTokens.minimumTapTarget, minHeight: DesignTokens.minimumTapTarget)
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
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

private struct CountryFilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var catalogStore: CatalogStore

    var body: some View {
        NavigationStack {
            List {
                Button {
                    catalogStore.selectedCountryID = nil
                    dismiss()
                    Task {
                        await catalogStore.loadBrowse(reset: true)
                    }
                } label: {
                    HStack {
                        Text("All Countries")
                            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                        Spacer()
                        if catalogStore.selectedCountryID == nil {
                            Image(systemName: "checkmark")
                                .foregroundColor(DesignTokens.Colors.accentText(colorScheme))
                        }
                    }
                    .frame(minHeight: DesignTokens.minimumTapTarget)
                }

                ForEach(catalogStore.countries) { country in
                    Button {
                        catalogStore.selectedCountryID = country.id
                        dismiss()
                        Task {
                            await catalogStore.loadBrowse(reset: true)
                        }
                    } label: {
                        HStack {
                            Text(country.name)
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Spacer()
                            Text("\(country.count)")
                                .font(DesignTokens.Typography.indexMono)
                                .monospacedDigit()
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                            if catalogStore.selectedCountryID == country.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(DesignTokens.Colors.accentText(colorScheme))
                            }
                        }
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                    }
                }
            }
            .navigationTitle("Filter by Country")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}
