import Foundation

struct MediaItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let pageURL: URL
    let posterURL: URL?
    let quality: String?
    let rating: String?
    let genres: String?
    let duration: String?
    let isSeries: Bool

    init(
        title: String,
        pageURL: URL,
        posterURL: URL? = nil,
        quality: String? = nil,
        rating: String? = nil,
        genres: String? = nil,
        duration: String? = nil
    ) {
        self.id = pageURL.absoluteString
        self.title = title
        self.pageURL = pageURL
        self.posterURL = posterURL
        self.quality = quality
        self.rating = rating
        self.genres = genres
        self.duration = duration
        self.isSeries = pageURL.path.contains("/tv/")
    }
}

struct HomeSection: Identifiable, Hashable {
    let id: String
    let title: String
    let moreURL: URL?
    let items: [MediaItem]
}

struct CategoryRoute: Identifiable, Hashable {
    let id: String
    let title: String
    let url: URL
    let group: GroupKind

    enum GroupKind: String, CaseIterable {
        case main = "Main"
        case genre = "Genre"
        case country = "Country"
    }

    static let all: [CategoryRoute] = [
        CategoryRoute(id: "movie", title: "Movie", url: URL(string: "https://arringtonaccuracy.com/movie/")!, group: .main),
        CategoryRoute(id: "box-office", title: "Box Office", url: URL(string: "https://arringtonaccuracy.com/box-office")!, group: .main),
        CategoryRoute(id: "serial-tv", title: "Serial TV", url: URL(string: "https://arringtonaccuracy.com/serial-tv-terbaru/")!, group: .main),
        CategoryRoute(id: "animasi", title: "Anime & Animasi", url: URL(string: "https://arringtonaccuracy.com/animasi/")!, group: .main),
        CategoryRoute(id: "lk21", title: "LK21", url: URL(string: "https://arringtonaccuracy.com/tag/lk21/")!, group: .main),
        CategoryRoute(id: "rebahin", title: "Rebahin", url: URL(string: "https://arringtonaccuracy.com/rebahin")!, group: .main),
        CategoryRoute(id: "dunia21", title: "Dunia21", url: URL(string: "https://arringtonaccuracy.com/dunia21")!, group: .main),
        CategoryRoute(id: "idlix", title: "IDLIX", url: URL(string: "https://arringtonaccuracy.com/idlix")!, group: .main),

        CategoryRoute(id: "action", title: "Action", url: URL(string: "https://arringtonaccuracy.com/action/")!, group: .genre),
        CategoryRoute(id: "adventure", title: "Adventure", url: URL(string: "https://arringtonaccuracy.com/adventure/")!, group: .genre),
        CategoryRoute(id: "comedy", title: "Comedy", url: URL(string: "https://arringtonaccuracy.com/comedy/")!, group: .genre),
        CategoryRoute(id: "crime", title: "Crime", url: URL(string: "https://arringtonaccuracy.com/crime/")!, group: .genre),
        CategoryRoute(id: "drama", title: "Drama", url: URL(string: "https://arringtonaccuracy.com/drama/")!, group: .genre),
        CategoryRoute(id: "fantasy", title: "Fantasy", url: URL(string: "https://arringtonaccuracy.com/fantasy/")!, group: .genre),
        CategoryRoute(id: "horror", title: "Horror", url: URL(string: "https://arringtonaccuracy.com/horror/")!, group: .genre),
        CategoryRoute(id: "mystery", title: "Mystery", url: URL(string: "https://arringtonaccuracy.com/mystery/")!, group: .genre),
        CategoryRoute(id: "romance", title: "Romance", url: URL(string: "https://arringtonaccuracy.com/romance/")!, group: .genre),
        CategoryRoute(id: "scifi", title: "Science Fiction", url: URL(string: "https://arringtonaccuracy.com/science-fiction/")!, group: .genre),
        CategoryRoute(id: "thriller", title: "Thriller", url: URL(string: "https://arringtonaccuracy.com/thriller/")!, group: .genre),

        CategoryRoute(id: "indonesia", title: "Indonesia", url: URL(string: "https://arringtonaccuracy.com/country/indonesia/")!, group: .country),
        CategoryRoute(id: "korea", title: "Korea", url: URL(string: "https://arringtonaccuracy.com/country/korea/")!, group: .country),
        CategoryRoute(id: "japan", title: "Japan", url: URL(string: "https://arringtonaccuracy.com/country/japan/")!, group: .country),
        CategoryRoute(id: "usa", title: "USA", url: URL(string: "https://arringtonaccuracy.com/country/usa/")!, group: .country),
        CategoryRoute(id: "china", title: "China", url: URL(string: "https://arringtonaccuracy.com/country/china/")!, group: .country),
        CategoryRoute(id: "thailand", title: "Thailand", url: URL(string: "https://arringtonaccuracy.com/country/thailand/")!, group: .country),
        CategoryRoute(id: "india", title: "India", url: URL(string: "https://arringtonaccuracy.com/country/india/")!, group: .country),
        CategoryRoute(id: "uk", title: "United Kingdom", url: URL(string: "https://arringtonaccuracy.com/country/united-kingdom/")!, group: .country)
    ]
}

struct ServerOption: Identifiable, Hashable {
    let id: String
    let name: String
    let pageURL: URL
}

struct EpisodeItem: Identifiable, Hashable {
    let id: String
    let label: String
    let pageURL: URL
}

struct MediaMetadataRow: Identifiable, Hashable {
    let id: String
    let label: String
    let value: String
}

struct MediaDetail {
    let item: MediaItem
    let synopsis: String
    let trailerURL: URL?
    let metadata: [MediaMetadataRow]
    let servers: [ServerOption]
    let embedURLs: [URL]
    let episodes: [EpisodeItem]
    let related: [MediaItem]
}
