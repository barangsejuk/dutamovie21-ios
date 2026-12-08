import SwiftUI

enum MainTab: Hashable {
    case catalog
    case browse
    case saved
    case settings
}

struct RootView: View {
    @EnvironmentObject private var catalogStore: CatalogStore

    @State private var activeTab: MainTab = .catalog

    var body: some View {
        TabView(selection: $activeTab) {
            HomeCatalogView { categoryID, countryID in
                activeTab = .browse
                Task {
                    await catalogStore.openFilteredBrowse(
                        categoryID: categoryID,
                        countryID: countryID
                    )
                }
            }
            .tabItem {
                Label("Catalog", systemImage: "film")
            }
            .tag(MainTab.catalog)

            BrowseCatalogView()
                .tabItem {
                    Label("Browse", systemImage: "magnifyingglass")
                }
                .tag(MainTab.browse)

            SavedCatalogView()
                .tabItem {
                    Label("Saved", systemImage: "bookmark")
                }
                .tag(MainTab.saved)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "slider.horizontal.3")
                }
                .tag(MainTab.settings)
        }
        .tint(DesignTokens.Colors.dutaCrimson)
        .overlay(keyboardShortcutBridge)
        .task {
            await catalogStore.startIfNeeded()
        }
    }

    private var keyboardShortcutBridge: some View {
        HStack(spacing: 0) {
            Button("Refresh Catalog") {
                Task {
                    await catalogStore.loadHomeCatalog(force: true)
                }
            }
            .keyboardShortcut("r", modifiers: [.command])

            Button("Open Catalog Tab") {
                activeTab = .catalog
            }
            .keyboardShortcut("1", modifiers: [.command])

            Button("Open Browse Tab") {
                activeTab = .browse
            }
            .keyboardShortcut("2", modifiers: [.command])

            Button("Open Saved Tab") {
                activeTab = .saved
            }
            .keyboardShortcut("3", modifiers: [.command])
        }
        .frame(width: 0, height: 0)
        .opacity(0.001)
        .accessibilityHidden(true)
    }
}
