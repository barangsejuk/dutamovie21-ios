import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var catalogStore: CatalogStore

    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Theme", selection: $catalogStore.appearancePreference) {
                        ForEach(AppearancePreference.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                } header: {
                    Text("Appearance")
                }

                Section {
                    Toggle("Safe Catalog Filter", isOn: $catalogStore.safeCatalogFilter)
                } header: {
                    Text("Content Filter")
                } footer: {
                    Text("Hides adult, 17+, and 18+ categories from shelves, search results, and saved lists.")
                }

                Section {
                    Button("Refresh Catalog Now") {
                        statusMessage = "Refreshing catalog from arringtonaccuracy.com..."
                        Task {
                            await catalogStore.loadHomeCatalog(force: true)
                            statusMessage = "Catalog refreshed."
                        }
                    }

                    Button("Clear Image & API Cache") {
                        catalogStore.clearAllCaches()
                        statusMessage = "Cleared cached poster images and API responses."
                    }

                    if let statusMessage {
                        Text(statusMessage)
                            .font(DesignTokens.Typography.label)
                            .foregroundColor(DesignTokens.Colors.accentText(colorScheme))
                    }
                } header: {
                    Text("Storage & Sync")
                }

                Section {
                    Link(destination: URL(string: "https://arringtonaccuracy.com/")!) {
                        HStack {
                            Text("Catalog Source: arringtonaccuracy.com")
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                    }
                } header: {
                    Text("Source & Compliance")
                } footer: {
                    Text("Dutamovie21 iOS is a native catalog browser using the public WordPress REST v2 API. It hosts no media files and includes no stream extractors or ad banners.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
