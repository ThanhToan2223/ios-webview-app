import Combine
import Foundation
import WebKit

@MainActor
final class WebViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var estimatedProgress: Double = 0.0
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var pageTitle: String = AppConfig.appTitle
    @Published var currentURLString: String = ""
    @Published var errorMessage: String?

    weak var webView: WKWebView?

    func load(urlString: String) {
        guard let url = AppConfig.normalizedURL(from: urlString) else {
            errorMessage = "Địa chỉ web không hợp lệ: \(urlString)"
            return
        }
        errorMessage = nil
        currentURLString = url.absoluteString
        var request = URLRequest(url: url)
        request.cachePolicy = .useProtocolCachePolicy
        webView?.load(request)
    }

    func goBack() {
        guard let webView = webView, webView.canGoBack else { return }
        webView.goBack()
    }

    func goForward() {
        guard let webView = webView, webView.canGoForward else { return }
        webView.goForward()
    }

    func reload() {
        errorMessage = nil
        if let webView = webView {
            if webView.url != nil {
                webView.reload()
            } else if !currentURLString.isEmpty {
                load(urlString: currentURLString)
            }
        }
    }

    func stopLoading() {
        webView?.stopLoading()
    }

    func clearWebsiteData(completion: @escaping () -> Void) {
        let dataTypes = WKWebsiteDataStore.allWebsiteDataTypes()
        WKWebsiteDataStore.default().removeData(
            ofTypes: dataTypes,
            modifiedSince: Date(timeIntervalSince1970: 0)
        ) {
            DispatchQueue.main.async {
                completion()
            }
        }
    }
}
