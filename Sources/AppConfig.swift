import Foundation

enum AppConfig {
    static let defaultURLString = "https://www.google.com"
    static let appTitle = "My Web App"
    static let showBottomToolbarByDefault = true
    static let lockSingleWebsiteMode = false
    static let enablePullToRefresh = true
    static let enableSwipeNavigation = true

    static func normalizedURL(from rawInput: String) -> URL? {
        let trimmed = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let url = URL(string: trimmed), let scheme = url.scheme, !scheme.isEmpty {
            return url
        }

        return URL(string: "https://\(trimmed)")
    }
}
