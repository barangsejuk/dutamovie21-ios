import Foundation

enum CatalogAPIError: LocalizedError {
    case invalidURL
    case httpStatus(Int)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The catalog endpoint URL is invalid."
        case .httpStatus(let code):
            return "Catalog server returned HTTP \(code)."
        case .decodingFailed:
            return "Catalog data format could not be parsed."
        }
    }
}

final class WordPressCatalogService: @unchecked Sendable {
    static let shared = WordPressCatalogService()

    static let baseAPIURL = "https://arringtonaccuracy.com/wp-json/wp/v2"

    private let session: URLSession
    private let decoder: JSONDecoder

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 25
        config.requestCachePolicy = .useProtocolCachePolicy
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
    }

    func fetchCategories() async throws -> [CatalogCategory] {
        guard var components = URLComponents(string: "\(Self.baseAPIURL)/categories") else {
            throw CatalogAPIError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "per_page", value: "100"),
            URLQueryItem(name: "orderby", value: "count"),
            URLQueryItem(name: "order", value: "desc"),
            URLQueryItem(name: "hide_empty", value: "true")
        ]
        let dtos: [WPTermDTO] = try await requestJSON(url: components.url)
        return dtos.map { dto in
            let decodedName = HTMLTextDecoder.stripHTMLAndDecode(dto.name)
            return CatalogCategory(
                id: dto.id,
                name: decodedName,
                slug: dto.slug,
                count: dto.count ?? 0,
                isRestricted: SafeContentPolicy.isRestrictedTerm(slug: dto.slug, name: decodedName)
            )
        }
    }

    func fetchCountries() async throws -> [CatalogCountry] {
        guard var components = URLComponents(string: "\(Self.baseAPIURL)/muvicountry") else {
            throw CatalogAPIError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "per_page", value: "40"),
            URLQueryItem(name: "orderby", value: "count"),
            URLQueryItem(name: "order", value: "desc"),
            URLQueryItem(name: "hide_empty", value: "true")
        ]
        let dtos: [WPTermDTO] = try await requestJSON(url: components.url)
        return dtos.map { dto in
            CatalogCountry(
                id: dto.id,
                name: HTMLTextDecoder.stripHTMLAndDecode(dto.name),
                slug: dto.slug,
                count: dto.count ?? 0
            )
        }
    }

    func fetchPosts(
        page: Int = 1,
        perPage: Int = 20,
        categoryID: Int? = nil,
        countryID: Int? = nil,
        searchQuery: String? = nil
    ) async throws -> (titles: [CatalogTitle], totalPages: Int) {
        guard var components = URLComponents(string: "\(Self.baseAPIURL)/posts") else {
            throw CatalogAPIError.invalidURL
        }

        var items: [URLQueryItem] = [
            URLQueryItem(name: "_embed", value: "1"),
            URLQueryItem(name: "page", value: "\(max(1, page))"),
            URLQueryItem(name: "per_page", value: "\(min(50, max(1, perPage)))")
        ]
        if let categoryID {
            items.append(URLQueryItem(name: "categories", value: "\(categoryID)"))
        }
        if let countryID {
            items.append(URLQueryItem(name: "muvicountry", value: "\(countryID)"))
        }
        if let searchQuery {
            let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                items.append(URLQueryItem(name: "search", value: trimmed))
            }
        }
        components.queryItems = items

        let (data, response) = try await performDataRequest(url: components.url)
        let totalPages = Int(response.value(forHTTPHeaderField: "X-WP-TotalPages") ?? "1") ?? 1
        let dtos: [WPPostDTO]
        do {
            dtos = try decoder.decode([WPPostDTO].self, from: data)
        } catch {
            throw CatalogAPIError.decodingFailed
        }

        let titles = dtos.map { $0.toCatalogTitle() }
        return (titles, max(1, totalPages))
    }

    func clearURLCache() {
        URLCache.shared.removeAllCachedResponses()
    }

    private func requestJSON<T: Decodable>(url: URL?) async throws -> T {
        let (data, _) = try await performDataRequest(url: url)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw CatalogAPIError.decodingFailed
        }
    }

    private func performDataRequest(url: URL?) async throws -> (Data, HTTPURLResponse) {
        guard let url else { throw CatalogAPIError.invalidURL }
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Dutamovie21-iOS/1.0", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw CatalogAPIError.httpStatus(-1)
        }
        guard (200...299).contains(http.statusCode) else {
            throw CatalogAPIError.httpStatus(http.statusCode)
        }
        return (data, http)
    }
}

// MARK: - WordPress REST v2 DTOs

private struct WPRenderedDTO: Decodable {
    let rendered: String
}

private struct WPTermDTO: Decodable {
    let id: Int
    let name: String
    let slug: String
    let count: Int?
    let taxonomy: String?
}

private struct WPMediaDTO: Decodable {
    let sourceURL: String?

    enum CodingKeys: String, CodingKey {
        case sourceURL = "source_url"
    }
}

private struct WPEmbeddedDTO: Decodable {
    let featuredMedia: [WPMediaDTO?]?
    let terms: [[WPTermDTO]]?

    enum CodingKeys: String, CodingKey {
        case featuredMedia = "wp:featuredmedia"
        case terms = "wp:term"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let mediaList = try? container.decodeIfPresent([WPMediaDTO?].self, forKey: .featuredMedia) {
            self.featuredMedia = mediaList
        } else {
            self.featuredMedia = nil
        }
        if let termGroups = try? container.decodeIfPresent([[WPTermDTO]].self, forKey: .terms) {
            self.terms = termGroups
        } else {
            self.terms = nil
        }
    }
}

private struct WPPostDTO: Decodable {
    let id: Int
    let date: String
    let link: String
    let title: WPRenderedDTO
    let content: WPRenderedDTO?
    let excerpt: WPRenderedDTO?
    let categories: [Int]?
    let classList: [String]?
    let embedded: WPEmbeddedDTO?

    enum CodingKeys: String, CodingKey {
        case id
        case date
        case link
        case title
        case content
        case excerpt
        case categories
        case classList = "class_list"
        case embedded = "_embedded"
    }

    func toCatalogTitle() -> CatalogTitle {
        let cleanTitle = HTMLTextDecoder.stripHTMLAndDecode(title.rendered)
        let rawBody = excerpt?.rendered.isEmpty == false ? excerpt?.rendered ?? "" : (content?.rendered ?? "")
        let cleanContent = HTMLTextDecoder.stripHTMLAndDecode(content?.rendered ?? "")
        let cleanExcerpt = HTMLTextDecoder.stripHTMLAndDecode(rawBody)
        let synopsisText = cleanContent.count >= cleanExcerpt.count ? cleanContent : cleanExcerpt

        let posterURLString = embedded?.featuredMedia?.compactMap { $0?.sourceURL }.first
        let posterURL = posterURLString.flatMap { URL(string: $0) }

        var genres: [String] = []
        var countries: [String] = []
        var directors: [String] = []
        var cast: [String] = []
        var years: [String] = []
        var qualities: [String] = []
        var restricted = false

        if let termGroups = embedded?.terms {
            for group in termGroups {
                for term in group {
                    let cleanName = HTMLTextDecoder.stripHTMLAndDecode(term.name)
                    if SafeContentPolicy.isRestrictedTerm(slug: term.slug, name: cleanName) {
                        restricted = true
                    }
                    switch term.taxonomy {
                    case "category":
                        genres.append(cleanName)
                    case "muvicountry":
                        countries.append(cleanName)
                    case "muvidirector":
                        directors.append(cleanName)
                    case "muvicast":
                        cast.append(cleanName)
                    case "muviyear":
                        if Int(cleanName) != nil {
                            years.append(cleanName)
                        }
                    case "muviquality":
                        qualities.append(cleanName)
                    default:
                        break
                    }
                }
            }
        }

        if let classList {
            for cls in classList {
                if SafeContentPolicy.isRestrictedTerm(slug: cls, name: cls) {
                    restricted = true
                    break
                }
            }
        }

        let yearCandidate = years.first ?? extractYear(from: cleanTitle)

        return CatalogTitle(
            id: id,
            title: cleanTitle,
            dateISO: date,
            linkURL: URL(string: link),
            posterURL: posterURL,
            synopsis: synopsisText.isEmpty ? "No synopsis available for this catalog entry." : synopsisText,
            genres: genres,
            countries: countries,
            directors: directors,
            cast: cast,
            releaseYear: yearCandidate,
            qualityLabel: qualities.first,
            categoryIDs: categories ?? [],
            isRestricted: restricted
        )
    }

    private func extractYear(from title: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: "\\((\\d{4})\\)") else {
            return nil
        }
        let ns = title as NSString
        guard let match = regex.firstMatch(in: title, range: NSRange(location: 0, length: ns.length)),
              match.numberOfRanges > 1 else {
            return nil
        }
        return ns.substring(with: match.range(at: 1))
    }
}
