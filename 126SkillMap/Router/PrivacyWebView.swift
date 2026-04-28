//
//  PrivacyWebView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI
import WebKit

struct ShieldWebScreen: View {
    let entryURLString: String
    var onFailure: () -> Void
    var onSuccess: (() -> Void)? = nil

    @State private var browser: WKWebView = WKWebView()
    @State private var canStepBack: Bool = false
    @State private var isBusy: Bool = true

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button(action: {
                        browser.goBack()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(canStepBack ? .white : .gray)
                            .padding(.vertical, 12)
                            .padding(.horizontal)
                    }
                    .disabled(!canStepBack)

                    Spacer()

                    Button(action: {
                        browser.reload()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal)
                    }
                }
                .frame(height: 60)
                .background(Color.black)

                ShieldBridge(
                    browser: browser,
                    entryURLString: entryURLString,
                    canStepBack: $canStepBack,
                    isBusy: $isBusy,
                    onFailure: onFailure,
                    onSuccess: onSuccess
                )
            }
            .ignoresSafeArea()
            .statusBar(hidden: true)

            if isBusy {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(2.0)
                }
            }
        }
    }
}

struct ShieldBridge: UIViewRepresentable {
    let browser: WKWebView
    let entryURLString: String
    @Binding var canStepBack: Bool
    @Binding var isBusy: Bool
    var onFailure: () -> Void
    var onSuccess: (() -> Void)?

    func makeUIView(context: Context) -> WKWebView {
        browser.navigationDelegate = context.coordinator
        browser.uiDelegate = context.coordinator

        browser.scrollView.contentInsetAdjustmentBehavior = .never
        browser.backgroundColor = .black
        browser.isOpaque = false

        browser.configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        browser.allowsBackForwardNavigationGestures = true

        if let url = URL(string: entryURLString) {
            let request = URLRequest(url: url)
            browser.load(request)
        }

        return browser
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> NavigationAgent {
        NavigationAgent(parent: self)
    }

    final class NavigationAgent: NSObject, WKNavigationDelegate, WKUIDelegate {
        var parent: ShieldBridge
        private var fallbackTriggered = false

        init(parent: ShieldBridge) {
            self.parent = parent
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationResponse: WKNavigationResponse,
            decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
        ) {
            if let response = navigationResponse.response as? HTTPURLResponse {
                if RouterStateStore.shared.lastVisitedURLString == nil && !fallbackTriggered {
                    if (400...599).contains(response.statusCode) {
                        fallbackTriggered = true
                        RouterStateStore.shared.didShowNativeScreen = true
                        decisionHandler(.cancel)

                        DispatchQueue.main.async {
                            self.parent.onFailure()
                        }
                        return
                    }
                }
            }
            decisionHandler(.allow)
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            if let url = navigationAction.request.url {
                if ["mailto", "tel", "sms"].contains(url.scheme) {
                    if UIApplication.shared.canOpenURL(url) {
                        UIApplication.shared.open(url)
                    }
                    decisionHandler(.cancel)
                    return
                }
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isBusy = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.canStepBack = webView.canGoBack
            parent.isBusy = false

            if RouterStateStore.shared.lastVisitedURLString == nil {
                if let current = webView.url?.absoluteString {
                    RouterStateStore.shared.lastVisitedURLString = current
                    RouterStateStore.shared.didLoadWebSuccessfully = true
                    DispatchQueue.main.async {
                        self.parent.onSuccess?()
                    }
                }
            } else {
                RouterStateStore.shared.didLoadWebSuccessfully = true
                DispatchQueue.main.async {
                    self.parent.onSuccess?()
                }
            }
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            parent.isBusy = false

            if RouterStateStore.shared.lastVisitedURLString == nil && !fallbackTriggered {
                fallbackTriggered = true
                RouterStateStore.shared.didShowNativeScreen = true
                DispatchQueue.main.async {
                    self.parent.onFailure()
                }
            }
        }

        func webView(
            _ webView: WKWebView,
            didFail navigation: WKNavigation!,
            withError error: Error
        ) {
            parent.isBusy = false
        }
    }
}
