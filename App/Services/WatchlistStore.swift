import Foundation

@MainActor
final class WatchlistStore: ObservableObject {
    @Published private(set) var savedItems: [MediaItem] = []
    @Published private(set) var recentItems: [MediaItem] = []

    private let savedKey = "dm21_saved_items_v1"
    private let recentKey = "dm21_recent_items_v1"

    init() {
        savedItems = load(forKey: savedKey)
        recentItems = load(forKey: recentKey)
    }

    func isSaved(_ item: MediaItem) -> Bool {
        savedItems.contains(where: { $0.id == item.id })
    }

    func toggleSaved(_ item: MediaItem) {
        if let idx = savedItems.firstIndex(where: { $0.id == item.id }) {
            savedItems.remove(at: idx)
        } else {
            savedItems.insert(item, at: 0)
        }
        persist(savedItems, forKey: savedKey)
    }

    func recordRecent(_ item: MediaItem) {
        recentItems.removeAll(where: { $0.id == item.id })
        recentItems.insert(item, at: 0)
        if recentItems.count > 30 {
            recentItems = Array(recentItems.prefix(30))
        }
        persist(recentItems, forKey: recentKey)
    }

    func clearRecent() {
        recentItems.removeAll()
        persist(recentItems, forKey: recentKey)
    }

    private func load(forKey key: String) -> [MediaItem] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([MediaItem].self, from: data) else {
            return []
        }
        return decoded
    }

    private func persist(_ items: [MediaItem], forKey key: String) {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
