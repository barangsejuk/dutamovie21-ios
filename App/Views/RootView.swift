import SwiftUI

enum RootTab: Hashable {
    case home
    case browse
    case search
    case saved
}

struct RootView: View {
    @State private var selectedTab: RootTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "film.stack")
                }
                .tag(RootTab.home)

            BrowseView()
                .tabItem {
                    Label("Browse", systemImage: "square.grid.2x2")
                }
                .tag(RootTab.browse)

            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
                .tag(RootTab.search)

            SavedView()
                .tabItem {
                    Label("Saved", systemImage: "bookmark")
                }
                .tag(RootTab.saved)
        }
        .tint(DesignTokens.Colors.crimson)
    }
}
