import SwiftUI
import WebKit
import UIKit

@MainActor
final class WebViewStore: ObservableObject {
    @Published var isLoading: Bool = true
    @Published var estimatedProgress: Double = 0.0
    @Published var loadError: String?
    @Published var externalURLToPresent: URL?
    @Published var shareFileURL: URL?

    weak var webView: WKWebView?

    func reload() {
        loadError = nil
        if let webView {
            if webView.url == nil {
                webView.load(URLRequest(url: AppConfig.appURL))
            } else {
                webView.reload()
            }
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func loadHome() {
        loadError = nil
        webView?.load(URLRequest(url: AppConfig.appURL))
    }

    func clearWebCache() async {
        let types: Set<String> = [
            WKWebsiteDataTypeDiskCache,
            WKWebsiteDataTypeMemoryCache,
            WKWebsiteDataTypeOfflineWebApplicationCache
        ]
        await WKWebsiteDataStore.default().removeData(ofTypes: types, modifiedSince: .distantPast)
        reload()
    }
}

struct WebContainerView: UIViewRepresentable {
    @ObservedObject var store: WebViewStore

    func makeCoordinator() -> Coordinator {
        Coordinator(store: store)
    }

    func makeUIView(context: Context) -> WKWebView {
        let contentController = WKUserContentController()

        // 1. iOS App compliance & native UX script:
        //    - Marks iOS app runtime flag
        //    - Complies with Apple Guideline 4.8 by hiding third-party Google login on iOS
        //      so users authenticate exclusively with the app's own Email + Password system
        //    - Bridges Blob/CSV/JSON downloads to native iOS Share Sheet
        let iosComplianceScriptSource = """
        (function() {
          window.__MEUS_GASTOS_IOS_APP__ = true;

          function injectIOSStyles() {
            if (document.getElementById('meus-gastos-ios-style')) return;
            var style = document.createElement('style');
            style.id = 'meus-gastos-ios-style';
            style.textContent = `
              .login-divider,
              .login-google-button {
                display: none !important;
              }
              body {
                -webkit-touch-callout: none;
              }
            `;
            (document.head || document.documentElement).appendChild(style);
          }

          if (document.head || document.documentElement) {
            injectIOSStyles();
          } else {
            document.addEventListener('DOMContentLoaded', injectIOSStyles);
          }

          document.addEventListener('click', function(e) {
            var anchor = e.target && e.target.closest ? e.target.closest('a[download]') : null;
            if (!anchor) return;
            var href = anchor.getAttribute('href') || '';
            if (href.startsWith('blob:') || href.startsWith('data:')) {
              e.preventDefault();
              var filename = anchor.getAttribute('download') || 'meus-gastos-export.txt';
              fetch(href)
                .then(function(res) { return res.blob(); })
                .then(function(blob) {
                  var reader = new FileReader();
                  reader.onloadend = function() {
                    var result = reader.result || '';
                    var base64 = String(result).split(',')[1] || '';
                    if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.fileExport) {
                      window.webkit.messageHandlers.fileExport.postMessage({
                        filename: filename,
                        base64: base64
                      });
                    }
                  };
                  reader.readAsDataURL(blob);
                })
                .catch(function() {});
            }
          }, true);
        })();
        """

        let complianceScript = WKUserScript(
            source: iosComplianceScriptSource,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        contentController.addUserScript(complianceScript)
        contentController.add(context.coordinator, name: "fileExport")

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = contentController
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = BrandTheme.backgroundUIColor
        webView.scrollView.backgroundColor = BrandTheme.backgroundUIColor
        webView.customUserAgent = (webView.value(forKey: "userAgent") as? String ?? "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X)") + " \(AppConfig.userAgentSuffix)"

        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = BrandTheme.primaryUIColor
        refreshControl.addTarget(context.coordinator, action: #selector(Coordinator.handleRefresh(_:)), for: .valueChanged)
        webView.scrollView.refreshControl = refreshControl

        context.coordinator.observeProgress(of: webView)
        store.webView = webView
        webView.load(URLRequest(url: AppConfig.appURL))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        uiView.configuration.userContentController.removeScriptMessageHandler(forName: "fileExport")
        coordinator.invalidateObservers()
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, WKDownloadDelegate {
        let store: WebViewStore
        private var progressObservation: NSKeyValueObservation?
        private var activeDownloadURL: URL?

        init(store: WebViewStore) {
            self.store = store
        }

        func observeProgress(of webView: WKWebView) {
            progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                Task { @MainActor in
                    self?.store.estimatedProgress = view.estimatedProgress
                }
            }
        }

        func invalidateObservers() {
            progressObservation?.invalidate()
            progressObservation = nil
        }

        @objc func handleRefresh(_ sender: UIRefreshControl) {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            Task { @MainActor in
                store.loadError = nil
                store.webView?.reload()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                sender.endRefreshing()
            }
        }

        // MARK: - WKScriptMessageHandler (Native CSV/JSON Export Share Sheet)
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == "fileExport",
                  let body = message.body as? [String: Any],
                  let filename = body["filename"] as? String,
                  let base64 = body["base64"] as? String,
                  let data = Data(base64Encoded: base64) else {
                return
            }
            let safeName = (filename as NSString).lastPathComponent
            let targetURL = FileManager.default.temporaryDirectory.appendingPathComponent(safeName.isEmpty ? "meus-gastos.csv" : safeName)
            do {
                try data.write(to: targetURL, options: .atomic)
                Task { @MainActor in
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    store.shareFileURL = targetURL
                }
            } catch {}
        }

        // MARK: - WKNavigationDelegate
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            Task { @MainActor in
                store.isLoading = true
                store.loadError = nil
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.scrollView.refreshControl?.endRefreshing()
            Task { @MainActor in
                store.isLoading = false
                store.estimatedProgress = 1.0
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            handleError(error, webView: webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            handleError(error, webView: webView)
        }

        private func handleError(_ error: Error, webView: WKWebView) {
            webView.scrollView.refreshControl?.endRefreshing()
            let nsError = error as NSError
            if nsError.code == NSURLErrorCancelled { return }
            Task { @MainActor in
                store.isLoading = false
                store.loadError = "Não foi possível carregar o Meus Gastos Família. Verifique sua conexão com a internet e tente novamente."
            }
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            if navigationAction.shouldPerformDownload {
                decisionHandler(.download)
                return
            }

            let scheme = (url.scheme ?? "").lowercased()
            if scheme == "mailto" || scheme == "tel" {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }

            if scheme == "http" || scheme == "https" {
                if let host = url.host?.lowercased(), AppConfig.allowedInternalHosts.contains(host) {
                    decisionHandler(.allow)
                    return
                }
                if navigationAction.navigationType == .linkActivated || navigationAction.targetFrame == nil {
                    Task { @MainActor in
                        store.externalURLToPresent = url
                    }
                    decisionHandler(.cancel)
                    return
                }
            }

            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
            download.delegate = self
        }

        func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
            download.delegate = self
        }

        // MARK: - WKDownloadDelegate
        func download(
            _ download: WKDownload,
            decideDestinationUsing response: URLResponse,
            suggestedFilename: String,
            completionHandler: @escaping (URL?) -> Void
        ) {
            let safeName = (suggestedFilename as NSString).lastPathComponent
            let destination = FileManager.default.temporaryDirectory.appendingPathComponent(safeName.isEmpty ? "meus-gastos-export" : safeName)
            try? FileManager.default.removeItem(at: destination)
            activeDownloadURL = destination
            completionHandler(destination)
        }

        func downloadDidFinish(_ download: WKDownload) {
            guard let fileURL = activeDownloadURL else { return }
            Task { @MainActor in
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                store.shareFileURL = fileURL
            }
        }

        // MARK: - WKUIDelegate (CRITICAL for Guideline 5.1.1(v) Account Deletion window.confirm!)
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let url = navigationAction.request.url {
                if let host = url.host?.lowercased(), AppConfig.allowedInternalHosts.contains(host) {
                    webView.load(navigationAction.request)
                } else {
                    Task { @MainActor in
                        store.externalURLToPresent = url
                    }
                }
            }
            return nil
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptAlertPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping () -> Void
        ) {
            guard let presenter = Self.topViewController() else {
                completionHandler()
                return
            }
            let alert = UIAlertController(title: AppConfig.appDisplayName, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
            presenter.present(alert, animated: true)
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptConfirmPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (Bool) -> Void
        ) {
            guard let presenter = Self.topViewController() else {
                completionHandler(false)
                return
            }
            let isDestructive = message.lowercased().contains("excluir") || message.lowercased().contains("apagar") || message.lowercased().contains("permanente")
            let alert = UIAlertController(
                title: isDestructive ? "Confirmar exclusão" : AppConfig.appDisplayName,
                message: message,
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(
                title: isDestructive ? "Excluir" : "Confirmar",
                style: isDestructive ? .destructive : .default
            ) { _ in completionHandler(true) })
            presenter.present(alert, animated: true)
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptTextInputPanelWithPrompt prompt: String,
            defaultText: String?,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (String?) -> Void
        ) {
            guard let presenter = Self.topViewController() else {
                completionHandler(nil)
                return
            }
            let alert = UIAlertController(title: AppConfig.appDisplayName, message: prompt, preferredStyle: .alert)
            alert.addTextField { textField in
                textField.text = defaultText
            }
            alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(nil) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(alert.textFields?.first?.text)
            })
            presenter.present(alert, animated: true)
        }

        private static func topViewController() -> UIViewController? {
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let window = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow }) ?? scenes.first?.windows.first
            var top = window?.rootViewController
            while let presented = top?.presentedViewController {
                top = presented
            }
            return top
        }
    }
}

struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
