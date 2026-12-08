import Foundation
import SwiftUI

enum AppearancePreference: String, CaseIterable, Identifiable, Codable {
    case system
    case dark
    case light

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System Default"
        case .dark: return "Cinema Charcoal (Dark)"
        case .light: return "Daylight Canvas (Light)"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

struct CatalogTitle: Identifiable, Codable, Hashable {
    let id: Int
    let title: String
    let dateISO: String
    let linkURL: URL?
    let posterURL: URL?
    let synopsis: String
    let genres: [String]
    let countries: [String]
    let directors: [String]
    let cast: [String]
    let releaseYear: String?
    let qualityLabel: String?
    let categoryIDs: [Int]
    let isRestricted: Bool

    var formattedDate: String {
        String(dateISO.prefix(10))
    }

    var primarySubtitle: String {
        var parts: [String] = []
        if let releaseYear, !releaseYear.isEmpty {
            parts.append(releaseYear)
        }
        if !countries.isEmpty {
            parts.append(countries.prefix(2).joined(separator: ", "))
        }
        if !genres.isEmpty {
            parts.append(genres.prefix(2).joined(separator: ", "))
        }
        return parts.joined(separator: " • ")
    }

    var monogram: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.first else { return "D" }
        return String(first).uppercased()
    }
}

struct CatalogCategory: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let slug: String
    let count: Int
    let isRestricted: Bool
}

struct CatalogCountry: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let slug: String
    let count: Int
}

enum LoadStatus: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}

enum SafeContentPolicy {
    static let restrictedKeywords: Set<String> = [
        "jav", "jav-hd", "semi", "kelas-bintang", "hentai",
        "vivamax", "17", "17+", "18", "18+", "pinoy-sexy",
        "erotic", "adult"
    ]

    static func isRestrictedTerm(slug: String, name: String) -> Bool {
        let lowerSlug = slug.lowercased()
        let lowerName = name.lowercased()
        if restrictedKeywords.contains(lowerSlug) || restrictedKeywords.contains(lowerName) {
            return true
        }
        return restrictedKeywords.contains { kw in
            kw.count >= 3 && (lowerSlug.contains(kw) || lowerName.contains(kw))
        }
    }
}

enum HTMLTextDecoder {
    private static let namedEntities: [String: String] = [
        "&amp;": "&",
        "&lt;": "<",
        "&gt;": ">",
        "&quot;": "\"",
        "&apos;": "'",
        "&#039;": "'",
        "&#39;": "'",
        "&#038;": "&",
        "&#8211;": "-",
        "&#8212;": "-",
        "&#8216;": "'",
        "&#8217;": "'",
        "&#8220;": "\"",
        "&#8221;": "\"",
        "&rsquo;": "'",
        "&lsquo;": "'",
        "&rdquo;": "\"",
        "&ldquo;": "\"",
        "&ndash;": "-",
        "&mdash;": "-",
        "&hellip;": "...",
        "&#8230;": "...",
        "&nbsp;": " "
    ]

    static func stripHTMLAndDecode(_ raw: String) -> String {
        var text = raw.replacingOccurrences(
            of: "<[^>]+>",
            with: " ",
            options: .regularExpression
        )
        for (entity, replacement) in namedEntities {
            text = text.replacingOccurrences(of: entity, with: replacement)
        }
        if let regex = try? NSRegularExpression(pattern: "&#(\\d+);") {
            let nsText = text as NSString
            let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsText.length))
            var mutable = text
            for match in matches.reversed() {
                if match.numberOfRanges > 1,
                   let codeRange = Range(match.range(at: 1), in: mutable),
                   let fullRange = Range(match.range(at: 0), in: mutable),
                   let scalarValue = UInt32(mutable[codeRange]),
                   let scalar = UnicodeScalar(scalarValue) {
                    mutable.replaceSubrange(fullRange, with: String(Character(scalar)))
                }
            }
            text = mutable
        }
        let collapsed = text.replacingOccurrences(
            of: "\\s+",
            with: " ",
            options: .regularExpression
        )
        return collapsed.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
