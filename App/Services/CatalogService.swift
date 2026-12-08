import Foundation

@MainActor
final class CatalogService: ObservableObject {
    static let baseURL = URL(string: "https://arringtonaccuracy.com")!
    private static let userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"

    @Published var homeSections: [HomeSection] = []
    @Published var latestItems: [MediaItem] = []
    @Published var trendingItems: [MediaItem] = []
    @Published var isLoadingHome = false
    @Published var homeError: String?

    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 30
        self.session = URLSession(configuration: config)
    }

    func loadHome(force: Bool = false) async {
        if !force && !homeSections.isEmpty { return }
        isLoadingHome = true
        homeError = nil
        do {
            let html = try await fetchHTML(url: Self.baseURL)
            let parsed = Self.parseHomeHTML(html)
            self.homeSections = parsed.sections
            self.latestItems = parsed.latest
            self.trendingItems = parsed.trending
            if parsed.sections.isEmpty && parsed.latest.isEmpty {
                self.homeError = "No catalog items were returned from the server."
            }
        } catch {
            self.homeError = error.localizedDescription
        }
        isLoadingHome = false
    }

    func fetchArchive(url: URL, page: Int = 1) async throws -> [MediaItem] {
        let targetURL: URL
        if page > 1 {
            let clean = url.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            targetURL = URL(string: "\(clean)/page/\(page)/") ?? url
        } else {
            targetURL = url
        }
        let html = try await fetchHTML(url: targetURL)
        return Self.parseArchiveItems(from: html)
    }

    func search(query: String, page: Int = 1) async throws -> [MediaItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        var components = URLComponents(string: "https://arringtonaccuracy.com/")!
        components.queryItems = [
            URLQueryItem(name: "s", value: trimmed),
            URLQueryItem(name: "post_type[]", value: "post"),
            URLQueryItem(name: "post_type[]", value: "tv")
        ]
        if page > 1 {
            components.path = "/page/\(page)/"
        }
        guard let url = components.url else { return [] }
        let html = try await fetchHTML(url: url)
        return Self.parseArchiveItems(from: html)
    }

    func fetchDetail(for item: MediaItem) async throws -> MediaDetail {
        let html = try await fetchHTML(url: item.pageURL)
        return Self.parseDetailHTML(html, item: item)
    }

    func fetchEmbedURLs(for pageURL: URL) async throws -> [URL] {
        let html = try await fetchHTML(url: pageURL)
        return Self.extractIframeURLs(from: html)
    }

    private func fetchHTML(url: URL) async throws -> String {
        var request = URLRequest(url: url)
        request.setValue(Self.userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        return String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)
    }

    // MARK: - HTML Parsing

    private static func parseHomeHTML(_ html: String) -> (sections: [HomeSection], latest: [MediaItem], trending: [MediaItem]) {
        var sections: [HomeSection] = []

        // Split by homemodule-title blocks
        let modulePattern = #"<h3[^>]*class="[^"]*homemodule-title[^"]*"[^>]*>(.*?)</h3>"#
        let matches = regexMatches(pattern: modulePattern, in: html)

        for (index, match) in matches.enumerated() {
            let rawTitle = stripTags(match.captures[0])
                .replacingOccurrences(of: "Dutamovie21", with: "")
                .replacingOccurrences(of: "DUTAMOVIE21", with: "")
                .trimmingCharacters(in: CharacterSet(charactersIn: " –-:\t\n"))
            let title = rawTitle.isEmpty ? "Featured" : rawTitle

            let start = match.range.upperBound
            let end = (index + 1 < matches.count)
                ? matches[index + 1].range.lowerBound
                : (html.range(of: "idmuvi-mostview-1")?.lowerBound ?? html.endIndex)
            let slice = String(html[start..<end])

            // Check optional "Film Lainnya" link
            let moreHref = firstCapture(
                pattern: #"<div[^>]*class="[^"]*module-linktitle[^"]*"[^>]*>.*?<a[^>]+href="([^"]+)""#,
                in: slice
            )
            let moreURL = moreHref.flatMap { resolveURL($0) }

            var items = parseModuleCards(from: slice)
            if items.isEmpty {
                items = parseArchiveItems(from: slice)
            }
            if !items.isEmpty {
                if title.localizedCaseInsensitiveContains("UPDATE FILM TERBARU") {
                    sections.append(HomeSection(id: "latest", title: "Latest Updates", moreURL: moreURL, items: items))
                } else {
                    sections.append(HomeSection(id: "sec-\(index)", title: title, moreURL: moreURL, items: items))
                }
            }
        }

        let latest = parseArchiveItems(from: html)
        let trending = parseTrendingItems(from: html)
        return (sections, latest, trending)
    }

    private static func parseModuleCards(from html: String) -> [MediaItem] {
        let blocks = html.components(separatedBy: #"class="gmr-item-modulepost""#)
        guard blocks.count > 1 else { return [] }
        var items: [MediaItem] = []
        var seen = Set<String>()

        for rawBlock in blocks.dropFirst() {
            let block = String(rawBlock.prefix(2400))
            guard let item = parseCardBlock(block), !seen.contains(item.id) else { continue }
            seen.insert(item.id)
            items.append(item)
        }
        return items
    }

    private static func parseArchiveItems(from html: String) -> [MediaItem] {
        let pattern = #"<article[^>]*class="[^"]*item[^"]*"[^>]*>(.*?)</article>"#
        let matches = regexMatches(pattern: pattern, in: html)
        var items: [MediaItem] = []
        var seen = Set<String>()

        for match in matches {
            let block = match.captures[0]
            guard let item = parseCardBlock(block), !seen.contains(item.id) else { continue }
            seen.insert(item.id)
            items.append(item)
        }
        return items
    }

    private static func parseTrendingItems(from html: String) -> [MediaItem] {
        guard let start = html.range(of: "idmuvi-mostview-1")?.lowerBound else { return [] }
        let slice = String(html[start...].prefix(25000))
        let blocks = slice.components(separatedBy: #"class="idmuvi-rp-link"#)
        guard blocks.count > 1 else { return [] }
        var items: [MediaItem] = []
        var seen = Set<String>()

        for rawBlock in blocks.dropFirst() {
            let block = String(rawBlock.prefix(1500))
            guard let href = firstCapture(pattern: #"href="(https?://(?:arringtonaccuracy\.com|javdm\.dutamovie21\.club)/[^"]+)""#, in: block),
                  let url = URL(string: href),
                  !seen.contains(url.absoluteString) else { continue }
            let titleRaw = firstCapture(pattern: #"title="[^"]*?:\s*([^"]+)""#, in: block)
                ?? firstCapture(pattern: #"class="idmuvi-rp-title"[^>]*>(.*?)<"#, in: block)
                ?? url.lastPathComponent
            let title = decodeEntities(titleRaw).trimmingCharacters(in: .whitespacesAndNewlines)
            let imgRaw = firstCapture(pattern: #"(?:data-src|src)="(https?://[^"]+\.(?:jpg|jpeg|png|webp)[^"]*)""#, in: block)
            let posterURL = imgRaw.flatMap { upgradeThumbURL($0) }
            seen.insert(url.absoluteString)
            items.append(MediaItem(title: title, pageURL: url, posterURL: posterURL))
        }
        return items
    }

    private static func parseCardBlock(_ block: String) -> MediaItem? {
        guard let href = firstCapture(pattern: #"href="(https?://(?:arringtonaccuracy\.com|javdm\.dutamovie21\.club)/[^"]+)""#, in: block),
              let url = URL(string: href) else {
            return nil
        }
        let titleRaw = firstCapture(pattern: #"class="entry-title"[^>]*>.*?<a[^>]*>(.*?)</a>"#, in: block)
            ?? firstCapture(pattern: #"title="[^"]*?:\s*([^"]+)""#, in: block)
            ?? firstCapture(pattern: #"alt="([^"]+)""#, in: block)
            ?? url.lastPathComponent
        let title = decodeEntities(stripTags(titleRaw)).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return nil }

        let imgRaw = firstCapture(pattern: #"(?:data-src|src)="(https?://[^"]+\.(?:jpg|jpeg|png|webp)[^"]*)""#, in: block)
        let posterURL = imgRaw.flatMap { upgradeThumbURL($0) }
        let rating = firstCapture(pattern: #"class="gmr-rating-item"[^>]*>(.*?)<"#, in: block)
            .map { stripTags($0).trimmingCharacters(in: .whitespacesAndNewlines) }
        let quality = firstCapture(pattern: #"class="(?:gmr-quality-item|gmr-numbeps)"[^>]*>(.*?)</div>"#, in: block)
            .map { stripTags($0).trimmingCharacters(in: .whitespacesAndNewlines) }
        let genres = firstCapture(pattern: #"class="gmr-movie-on"[^>]*>(.*?)</div>"#, in: block)
            .map { stripTags($0).trimmingCharacters(in: .whitespacesAndNewlines) }
        let duration = firstCapture(pattern: #"class="gmr-duration-item"[^>]*>(.*?)</div>"#, in: block)
            .map { stripTags($0).trimmingCharacters(in: .whitespacesAndNewlines) }

        return MediaItem(
            title: title,
            pageURL: url,
            posterURL: posterURL,
            quality: quality?.isEmpty == true ? nil : quality,
            rating: rating?.isEmpty == true ? nil : rating,
            genres: genres?.isEmpty == true ? nil : genres,
            duration: duration?.isEmpty == true ? nil : duration
        )
    }

    private static func parseDetailHTML(_ html: String, item: MediaItem) -> MediaDetail {
        // Synopsis
        var synopsis = ""
        if let contentBlock = firstCapture(pattern: #"<div[^>]*class="[^"]*entry-content[^"]*"[^>]*>(.*?)<!-- \.entry-content -->"#, in: html)
            ?? firstCapture(pattern: #"<div[^>]*class="[^"]*entry-content[^"]*"[^>]*>(.*?)</div>\s*<div"#, in: html)
            ?? firstCapture(pattern: #"<div[^>]*class="[^"]*entry-content[^"]*"[^>]*>(.*?)</div>"#, in: html) {
            let paragraphs = regexMatches(pattern: #"<p[^>]*>(.*?)</p>"#, in: contentBlock)
                .map { decodeEntities(stripTags($0.captures[0])).trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter {
                    !$0.isEmpty
                    && !$0.localizedCaseInsensitiveContains("JOIN GRUP TELEGRAM")
                    && !$0.localizedCaseInsensitiveContains("NONTON ")
                }
            synopsis = paragraphs.joined(separator: "\n\n")
        }
        if synopsis.isEmpty {
            synopsis = "Synopsis is not available for this title."
        }

        // Metadata rows (standard gmr-moviedata or Semi <li><strong>Key:</strong> Value</li>)
        var metadata: [MediaMetadataRow] = []
        let metaMatches = regexMatches(pattern: #"<div[^>]*class="gmr-moviedata"[^>]*>(.*?)</div>"#, in: html)
        for (idx, match) in metaMatches.enumerated() {
            let text = decodeEntities(stripTags(match.captures[0])).trimmingCharacters(in: .whitespacesAndNewlines)
            let parts = text.split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            if parts.count == 2 && !parts[1].isEmpty {
                metadata.append(MediaMetadataRow(id: "m-\(idx)", label: parts[0], value: parts[1]))
            }
        }
        if metadata.isEmpty {
            let liMatches = regexMatches(pattern: #"<li>\s*<strong>([^<]+)</strong>\s*(.*?)</li>"#, in: html)
            for (idx, match) in liMatches.enumerated() {
                let key = decodeEntities(stripTags(match.captures[0])).trimmingCharacters(in: CharacterSet(charactersIn: " :\t\n"))
                let val = decodeEntities(stripTags(match.captures[1])).trimmingCharacters(in: .whitespacesAndNewlines)
                if !key.isEmpty && !val.isEmpty && val != "-" {
                    metadata.append(MediaMetadataRow(id: "li-\(idx)", label: key, value: val))
                }
            }
        }

        // Trailer
        let trailerStr = firstCapture(pattern: #"href="(https://(?:www\.)?youtube\.com/watch\?v=[^"]+)""#, in: html)
        let trailerURL = trailerStr.flatMap { URL(string: $0) }

        // Semi inline switchVideo('https://...') servers
        var servers: [ServerOption] = []
        var embedURLs: [URL] = []
        let switchMatches = regexMatches(pattern: #"switchVideo\(\s*'([^']+)'\s*\)"[^>]*>(.*?)</button>"#, in: html)
        for (idx, match) in switchMatches.enumerated() {
            if let directURL = URL(string: decodeEntities(match.captures[0])) {
                let name = decodeEntities(stripTags(match.captures[1])).trimmingCharacters(in: .whitespacesAndNewlines)
                servers.append(ServerOption(
                    id: "sv-\(idx + 1)",
                    name: name.isEmpty ? "Server \(idx + 1)" : name,
                    pageURL: item.pageURL,
                    directEmbedURL: directURL
                ))
                embedURLs.append(directURL)
            }
        }

        // Standard iframe embeds (skip notice.playstream.video placeholder)
        if embedURLs.isEmpty {
            embedURLs = extractIframeURLs(from: html)
        }

        // Standard ?player= server tabs when no switchVideo buttons were found
        if servers.isEmpty {
            if !embedURLs.isEmpty {
                servers.append(ServerOption(id: "s-1", name: "Server 1", pageURL: item.pageURL))
            }
            let tabMatches = regexMatches(pattern: #"<a[^>]+href="([^"]*\?player=[^"]*)"[^>]*>(.*?)</a>"#, in: html)
            var seenServers = Set<String>([item.pageURL.absoluteString])
            for (idx, match) in tabMatches.enumerated() {
                guard let url = resolveURL(match.captures[0], relativeTo: item.pageURL), !seenServers.contains(url.absoluteString) else { continue }
                seenServers.insert(url.absoluteString)
                let name = decodeEntities(stripTags(match.captures[1])).trimmingCharacters(in: .whitespacesAndNewlines)
                servers.append(ServerOption(id: "s-\(idx + 2)", name: name.isEmpty ? "Server \(idx + 2)" : name, pageURL: url))
            }
        }

        // Semi download buttons: onclick="window.open('https://...', '_blank');" AND <a href="...">Download ...</a>
        var downloads: [DownloadOption] = []
        var seenDownloads = Set<String>()
        let dlMatches = regexMatches(pattern: #"window\.open\(\s*'([^']+)'[^)]*\)"[^>]*>(.*?)</button>"#, in: html)
        for (idx, match) in dlMatches.enumerated() {
            let rawURL = decodeEntities(match.captures[0])
            if rawURL.contains("facebook.com/sharer") || rawURL.contains("twitter.com/intent") || rawURL.contains("x.com/intent") {
                continue
            }
            if let dlURL = URL(string: rawURL), !seenDownloads.contains(dlURL.absoluteString) {
                seenDownloads.insert(dlURL.absoluteString)
                let name = decodeEntities(stripTags(match.captures[1])).trimmingCharacters(in: .whitespacesAndNewlines)
                downloads.append(DownloadOption(id: "dl-\(idx + 1)", name: name.isEmpty ? "Download \(idx + 1)" : name, url: dlURL))
            }
        }
        let anchorDLMatches = regexMatches(pattern: #"<a[^>]+href="(https?://[^"]+)"[^>]*>([^<]*Download[^<]*)</a>"#, in: html)
        for (idx, match) in anchorDLMatches.enumerated() {
            let rawURL = decodeEntities(match.captures[0])
            if rawURL.contains("arringtonaccuracy.com") || rawURL.contains("facebook.com") || rawURL.contains("twitter.com") {
                continue
            }
            if let dlURL = URL(string: rawURL), !seenDownloads.contains(dlURL.absoluteString) {
                seenDownloads.insert(dlURL.absoluteString)
                let name = decodeEntities(stripTags(match.captures[1])).trimmingCharacters(in: .whitespacesAndNewlines)
                downloads.append(DownloadOption(id: "adl-\(idx + 1)", name: name.isEmpty ? "Download" : name, url: dlURL))
            }
        }

        // Episodes (for TV series)
        var episodes: [EpisodeItem] = []
        var seenEps = Set<String>()
        let epMatches = regexMatches(pattern: #"<a[^>]+href="(https://arringtonaccuracy\.com/eps/[^"]+)"[^>]*>(.*?)</a>"#, in: html)
        for (idx, match) in epMatches.enumerated() {
            guard let url = URL(string: match.captures[0]), !seenEps.contains(url.absoluteString) else { continue }
            seenEps.insert(url.absoluteString)
            let label = decodeEntities(stripTags(match.captures[1])).trimmingCharacters(in: .whitespacesAndNewlines)
            episodes.append(EpisodeItem(id: "ep-\(idx)", label: label.isEmpty ? "Episode \(idx + 1)" : label, pageURL: url))
        }

        // Related items
        let related = parseArchiveItems(from: html).filter { $0.id != item.id }

        return MediaDetail(
            item: item,
            synopsis: synopsis,
            trailerURL: trailerURL,
            metadata: metadata,
            servers: servers,
            downloads: downloads,
            embedURLs: embedURLs,
            episodes: episodes,
            related: related
        )
    }

    private static func extractIframeURLs(from html: String) -> [URL] {
        let matches = regexMatches(pattern: #"<iframe[^>]+(?:src|data-src|data-litespeed-src)="(https?://[^"]+)""#, in: html)
        var urls: [URL] = []
        var seen = Set<String>()
        for match in matches {
            let raw = decodeEntities(match.captures[0])
            if raw.contains("youtube.com")
                || raw.contains("googletagmanager")
                || raw.contains("doubleclick")
                || raw.contains("notice.playstream.video") {
                continue
            }
            if let url = URL(string: raw), !seen.contains(url.absoluteString) {
                seen.insert(url.absoluteString)
                urls.append(url)
            }
        }
        return urls
    }

    // MARK: - Helpers

    private static func upgradeThumbURL(_ raw: String) -> URL? {
        let cleaned = raw.replacingOccurrences(of: "-60x90.", with: "-152x228.")
        return URL(string: cleaned)
    }

    private static func resolveURL(_ raw: String, relativeTo anchor: URL = baseURL) -> URL? {
        if raw.hasPrefix("http") {
            return URL(string: raw)
        }
        return URL(string: raw, relativeTo: anchor)?.absoluteURL
    }

    private static func stripTags(_ raw: String) -> String {
        raw.replacingOccurrences(of: #"<[^>]+>"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
    }

    private static func decodeEntities(_ raw: String) -> String {
        raw.replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#039;", with: "'")
            .replacingOccurrences(of: "&#8217;", with: "'")
            .replacingOccurrences(of: "&#8211;", with: "-")
            .replacingOccurrences(of: "&#8212;", with: ", ")
            .replacingOccurrences(of: "&nbsp;", with: " ")
    }

    private struct RegexMatch {
        let range: Range<String.Index>
        let captures: [String]
    }

    private static func regexMatches(pattern: String, in text: String) -> [RegexMatch] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return []
        }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, options: [], range: nsRange).compactMap { result in
            guard let fullRange = Range(result.range, in: text) else { return nil }
            var captures: [String] = []
            for idx in 1..<result.numberOfRanges {
                if let r = Range(result.range(at: idx), in: text) {
                    captures.append(String(text[r]))
                } else {
                    captures.append("")
                }
            }
            return RegexMatch(range: fullRange, captures: captures)
        }
    }

    private static func firstCapture(pattern: String, in text: String) -> String? {
        regexMatches(pattern: pattern, in: text).first?.captures.first
    }
}
