import SwiftUI

@main
struct Dutamovie21App: App {
    @StateObject private var catalogStore = CatalogStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(catalogStore)
                .preferredColorScheme(catalogStore.appearancePreference.colorScheme)
        }
    }
}
