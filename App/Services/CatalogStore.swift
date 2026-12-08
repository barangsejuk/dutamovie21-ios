import Foundation
import SwiftUI

enum CatalogPresetID {
    static let boxOfficeCategory = 1088
    static let serialTVCategory = 1073
    static let animationCategory = 1113
    static let indonesiaCountry = 2610
}

@MainActor
final class CatalogStore: ObservableObject {
    @Published var appearancePreference: AppearancePreference {
        didSet { persistAppearance() }
    }

    @Published var safeCatalogFilter: Bool {
        didSet {
            UserDefaults.standard.set(safeCatalogFilter, forKey: Keys.safeFilter)
        }
    }

    // Home catalog shelves
    @Published var homeStatus: LoadStatus = .idle
    @Published private(set) var rawBoxOffice: [CatalogTitle] = []
    @Published private(set) var rawSeries: [CatalogTitle] = []
    @Published private(set) var rawAnimation: [CatalogTitle] = []
    @Published private(set) var rawIndonesia: [CatalogTitle] = []
    @Published private(set) var rawLatest: [CatalogTitle] = []

    // Taxonomies
    @Published private(set) var allCategories: [CatalogCategory] = []
    @Published private(set) var countries: [CatalogCountry] = []

    // Browse & Search
    @Published var browseStatus: LoadStatus = .idle
    @Published private(set) var rawBrowseTitles: [CatalogTitle] = []
    @Published var searchText: String = ""
    @Published var selectedCategoryID: Int? = nil
    @Published var selectedCountryID: Int? = nil
    @Published private(set) var browsePage: Int = 1
    @Published private(set) var browseTotalPages: Int = 1
    @Published private(set) var isLoadingMoreBrowse: Bool = false

    // Local persistence
    @Published private(set) var bookmarks: [CatalogTitle] = []
    @Published private(set) var recentlyViewed: [CatalogTitle] = []

    private let service = WordPressCatalogService.shared
    private var hasStarted = false

    private enum Keys {
        static let appearance = "dutamovie21.appearance"
        static let safeFilter = "dutamovie21.safeFilter"
        static let bookmarks = "dutamovie21.bookmarks"
        static let recents = "dutamovie21.recents"
    }

    init() {
        if let rawMode = UserDefaults.standard.string(forKey: Keys.appearance),
           let mode = AppearancePreference(rawValue: rawMode) {
            self.appearancePreference = mode
        } else {
            self.appearancePreference = .system
        }

        if UserDefaults.standard.object(forKey: Keys.safeFilter) != nil {
            self.safeCatalogFilter = UserDefaults.standard.bool(forKey: Keys.safeFilter)
        } else {
            self.safeCatalogFilter = true
        }

        self.bookmarks = Self.loadCodable([CatalogTitle].self, key: Keys.bookmarks) ?? []
        self.recentlyViewed = Self.loadCodable([CatalogTitle].self, key: Keys.recents) ?? []
    }

    // MARK: - Filtered Accessors

    var boxOfficeTitles: [CatalogTitle] { applySafeFilter(rawBoxOffice) }
    var seriesTitles: [CatalogTitle] { applySafeFilter(rawSeries) }
    var animationTitles: [CatalogTitle] { applySafeFilter(rawAnimation) }
    var indonesiaTitles: [CatalogTitle] { applySafeFilter(rawIndonesia) }
    var latestTitles: [CatalogTitle] { applySafeFilter(rawLatest) }
    var browseTitles: [CatalogTitle] { applySafeFilter(rawBrowseTitles) }

    var spotlightTitle: CatalogTitle? {
        boxOfficeTitles.first ?? latestTitles.first
    }

    var visibleCategories: [CatalogCategory] {
        if safeCatalogFilter {
            return allCategories.filter { !$0.isRestricted }
        }
        return allCategories
    }

    var hasMoreBrowsePages: Bool {
        browsePage < browseTotalPages
    }

    // MARK: - Lifecycle & Loading

    func startIfNeeded() async {
        guard !hasStarted else { return }
        hasStarted = true
        await loadHomeCatalog(force: false)
    }

    func loadHomeCatalog(force: Bool) async {
        if !force && homeStatus == .loaded && !rawLatest.isEmpty {
            return
        }
        homeStatus = .loading

        do {
            async let catsTask = service.fetchCategories()
            async let countriesTask = service.fetchCountries()
            async let boxOfficeTask = service.fetchPosts(page: 1, perPage: 14, categoryID: CatalogPresetID.boxOfficeCategory)
            async let seriesTask = service.fetchPosts(page: 1, perPage: 14, categoryID: CatalogPresetID.serialTVCategory)
            async let animationTask = service.fetchPosts(page: 1, perPage: 14, categoryID: CatalogPresetID.animationCategory)
            async let indonesiaTask = service.fetchPosts(page: 1, perPage: 14, countryID: CatalogPresetID.indonesiaCountry)
            async let latestTask = service.fetchPosts(page: 1, perPage: 20)

            let (cats, countryList, boxOffice, series, animation, indonesia, latest) = try await (
                catsTask,
                countriesTask,
                boxOfficeTask,
                seriesTask,
                animationTask,
                indonesiaTask,
                latestTask
            )

            self.allCategories = cats
            self.countries = countryList
            self.rawBoxOffice = boxOffice.titles
            self.rawSeries = series.titles
            self.rawAnimation = animation.titles
            self.rawIndonesia = indonesia.titles
            self.rawLatest = latest.titles
            self.homeStatus = .loaded

            if rawBrowseTitles.isEmpty {
                self.rawBrowseTitles = latest.titles
                self.browseTotalPages = latest.totalPages
                self.browsePage = 1
                self.browseStatus = .loaded
            }
        } catch {
            self.homeStatus = .failed(error.localizedDescription)
        }
    }

    func loadBrowse(reset: Bool) async {
        if reset {
            browsePage = 1
            browseStatus = .loading
        } else {
            guard !isLoadingMoreBrowse && hasMoreBrowsePages else { return }
            isLoadingMoreBrowse = true
        }

        let targetPage = reset ? 1 : (browsePage + 1)

        do {
            let result = try await service.fetchPosts(
                page: targetPage,
                perPage: 20,
                categoryID: selectedCategoryID,
                countryID: selectedCountryID,
                searchQuery: searchText
            )
            if reset {
                rawBrowseTitles = result.titles
            } else {
                let existingIDs = Set(rawBrowseTitles.map(\.id))
                let unique = result.titles.filter { !existingIDs.contains($0.id) }
                rawBrowseTitles.append(contentsOf: unique)
            }
            browsePage = targetPage
            browseTotalPages = result.totalPages
            browseStatus = .loaded
        } catch {
            if reset {
                browseStatus = .failed(error.localizedDescription)
            }
        }

        isLoadingMoreBrowse = false
    }

    func openFilteredBrowse(categoryID: Int?, countryID: Int?) async {
        selectedCategoryID = categoryID
        selectedCountryID = countryID
        searchText = ""
        await loadBrowse(reset: true)
    }

    func resetBrowseFilters() async {
        searchText = ""
        selectedCategoryID = nil
        selectedCountryID = nil
        await loadBrowse(reset: true)
    }

    // MARK: - Bookmarks & History

    func isBookmarked(_ item: CatalogTitle) -> Bool {
        bookmarks.contains { $0.id == item.id }
    }

    func toggleBookmark(_ item: CatalogTitle) {
        if let idx = bookmarks.firstIndex(where: { $0.id == item.id }) {
            bookmarks.remove(at: idx)
        } else {
            bookmarks.insert(item, at: 0)
        }
        Self.saveCodable(bookmarks, key: Keys.bookmarks)
    }

    func clearBookmarks() {
        bookmarks = []
        Self.saveCodable(bookmarks, key: Keys.bookmarks)
    }

    func recordView(_ item: CatalogTitle) {
        recentlyViewed.removeAll { $0.id == item.id }
        recentlyViewed.insert(item, at: 0)
        if recentlyViewed.count > 40 {
            recentlyViewed = Array(recentlyViewed.prefix(40))
        }
        Self.saveCodable(recentlyViewed, key: Keys.recents)
    }

    func clearRecentlyViewed() {
        recentlyViewed = []
        Self.saveCodable(recentlyViewed, key: Keys.recents)
    }

    func clearAllCaches() {
        service.clearURLCache()
    }

    // MARK: - Helpers

    private func applySafeFilter(_ titles: [CatalogTitle]) -> [CatalogTitle] {
        guard safeCatalogFilter else { return titles }
        return titles.filter { !$0.isRestricted }
    }

    private func persistAppearance() {
        UserDefaults.standard.set(appearancePreference.rawValue, forKey: Keys.appearance)
    }

    private static func loadCodable<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func saveCodable<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
