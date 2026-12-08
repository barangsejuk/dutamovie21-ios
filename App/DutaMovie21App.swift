import SwiftUI

enum AppAppearance: String, CaseIterable {
    case dark = "Dark"
    case system = "System"
    case light = "Light"

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

@main
struct DutaMovie21App: App {
    @StateObject private var catalog = CatalogService()
    @StateObject private var watchlist = WatchlistStore()
    @AppStorage("dm21_appearance") private var appearanceRaw: String = AppAppearance.dark.rawValue

    private var activeAppearance: AppAppearance {
        AppAppearance(rawValue: appearanceRaw) ?? .dark
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(catalog)
                .environmentObject(watchlist)
                .preferredColorScheme(activeAppearance.colorScheme)
                .tint(DesignTokens.Colors.crimson)
        }
    }
}
