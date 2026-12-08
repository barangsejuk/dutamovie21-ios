import SwiftUI
import WebKit

struct EmbedWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .black
        webView.isOpaque = false
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url != url {
            webView.load(URLRequest(url: url))
        }
    }
}

struct VideoPlayerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let embedURL: URL

    var body: some View {
        NavigationStack {
            ZStack {
                DesignTokens.Colors.playerBlack.ignoresSafeArea()
                EmbedWebView(url: embedURL)
                    .ignoresSafeArea(edges: .bottom)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(DesignTokens.Colors.pureWhite)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: embedURL) {
                        Image(systemName: "safari")
                            .foregroundColor(DesignTokens.Colors.pureWhite)
                    }
                    .accessibilityLabel("Open stream in Safari")
                }
            }
        }
    }
}
