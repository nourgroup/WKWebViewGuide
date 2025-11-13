//
//  WebViewController.swift
//  WebViewWKGuide
//
//  Created by n.oummadi on 07/11/2025.
//

import Foundation
import SwiftUI
import UIKit
import WebKit

class MainWebViewController: UIViewController, WKScriptMessageHandler, WKNavigationDelegate {
    
    var webviewContainer: UIView!
    var testLbl: UILabel!
    var webview: WKWebView?
    var progressView = UIProgressView(progressViewStyle: .default)
    var mainNavigation: WKNavigation?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        openWebview()
    }
    
    func initView() {
        view.backgroundColor = .brown
        
        // --- Label setup ---
        testLbl = UILabel()
        testLbl.text = "Hello from UILabel"
        testLbl.textColor = .black
        testLbl.textAlignment = .center
        testLbl.translatesAutoresizingMaskIntoConstraints = false
        
        // --- Progress view setup ---
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progress = 0.0
        
        // --- WebView container setup ---
        webviewContainer = UIView()
        webviewContainer.backgroundColor = .white
        webviewContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // --- Add to view hierarchy ---
        view.addSubview(progressView)
        view.addSubview(testLbl)
        view.addSubview(webviewContainer)
        
        // --- Layout constraints ---
        NSLayoutConstraint.activate([
            progressView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            progressView.heightAnchor.constraint(equalToConstant: 4),
            
            testLbl.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: 20),
            testLbl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            testLbl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            testLbl.heightAnchor.constraint(equalToConstant: 40),
            
            webviewContainer.topAnchor.constraint(equalTo: testLbl.bottomAnchor, constant: 20),
            webviewContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            webviewContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            webviewContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    private func openWebview() {
        let contentController = WKUserContentController()
        contentController.add(self, name: "ConversationToken")
        contentController.add(self, name: "DeleteConversationToken")
        contentController.add(self, name: "iosListener")
        contentController.add(self, name: "cookieHandler")
        //self.webview?.configuration.userContentController.add(self, name: "iosListener") // doesn't work
        
        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        
        let webview = WKWebView(frame: .zero, configuration: config)
        webview.translatesAutoresizingMaskIntoConstraints = false
        webview.navigationDelegate = self
        
        webview.addObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress), options: .new, context: nil)
        
        webviewContainer.addSubview(webview)
        self.webview = webview
        
        if #available(iOS 16.4, *) {
            webview.isInspectable = true
        }
        
        NSLayoutConstraint.activate([
            webview.topAnchor.constraint(equalTo: webviewContainer.topAnchor),
            webview.leadingAnchor.constraint(equalTo: webviewContainer.leadingAnchor),
            webview.trailingAnchor.constraint(equalTo: webviewContainer.trailingAnchor),
            webview.bottomAnchor.constraint(equalTo: webviewContainer.bottomAnchor)
        ])
        
        // 2. ALSO store it in the WKWebView cookie store – this makes the cookie
        //     available to *all* subsequent navigations, redirects, XHR, fetch, etc.
        let cookie1 = HTTPCookie(properties: [
            .domain   : "ng-plus.com",
            .path     : "/iOSTest/accessibility",
            .name     : "session_id",
            .value    : "ABC123",
            .secure   : true,// if you load over HTTPS
            .expires  : Date(timeIntervalSinceNow: 3600)
        ])!

        let cookie2 = HTTPCookie(properties: [
            .domain   : "ng-plus.com",
            .path     : "/iOSTest/accessibility",
            .name     : "logged_in",
            .value    : "sss",
            .secure   : true// if you load over HTTPS
        ])!
        let cookieStore = config.websiteDataStore.httpCookieStore
        cookieStore.setCookie(cookie1) { }
        cookieStore.setCookie(cookie2) { }
        
        if let url = URL(string: "https://ng-plus.com/iOSTest/accessibility/") {
            var request = URLRequest(url: url)
            // 1. HTTP header (works for the initial request)
            request.addValue("session_id=ABC123; logged_in=true", forHTTPHeaderField: "Cookie")
            mainNavigation = webview.load(request)
        }
        
        self.webview?.isAccessibilityElement = false
        self.webview?.accessibilityTraits = .allowsDirectInteraction
        
        /****/
        // Increase text size based on user's Dynamic Type setting
        let contentSize = UIApplication.shared.preferredContentSizeCategory

        var zoom: CGFloat = 1.0
        switch contentSize {
        case .accessibilityExtraExtraExtraLarge: zoom = 2.0
        case .accessibilityExtraExtraLarge:      zoom = 1.8
        case .accessibilityExtraLarge:           zoom = 1.6
        case .accessibilityLarge:                zoom = 1.4
        case .extraExtraExtraLarge:              zoom = 1.3
        case .extraExtraLarge:                   zoom = 1.2
        case .extraLarge:                        zoom = 1.1
        default:                                 zoom = 1.0
        }

        self.webview?.pageZoom = zoom
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateZoom),
            name: UIContentSizeCategory.didChangeNotification,
            object: nil
        )
    }
    
    @objc func updateZoom() {
        let contentSize = UIApplication.shared.preferredContentSizeCategory

        var zoom: CGFloat = 1.0
        switch contentSize {
            case .accessibilityExtraExtraExtraLarge:
                zoom = 2.0
            case .accessibilityExtraExtraLarge:
                zoom = 1.8
            case .accessibilityExtraLarge:
                zoom = 1.6
            case .accessibilityLarge:
                zoom = 1.4
            case .extraExtraExtraLarge:
                zoom = 1.3
            case .extraExtraLarge:
                zoom = 1.2
            case .extraLarge:
                zoom = 1.1
            default:
                zoom = 1.0
        }

        self.webview?.pageZoom = zoom
    }
    
    // MARK: - KVO for Progress
    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "estimatedProgress" {
            progressView.progress = Float(webview?.estimatedProgress ?? 0.0)
        }
    }
    
    // MARK: - WKScriptMessageHandler
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        print("--- didReceive ---")
        print("name : \(message.name)")
        print("body : \(message.body)")
        
        testLbl.text = "JS: \(message.name) → \(message.body)"
        
        // send data to webview
        if message.name == "iosListener" {
            if let messageBody = message.body as? String {
                print("Message from JS: \(messageBody)")
                // Respond back to JS
                let responseScript = "receiveMessageFromiOS('Swift received: \(messageBody)')"
                self.webview?.evaluateJavaScript(responseScript, completionHandler: { result, error in
                    if let error = error {
                        print("Error sending message to JS: \(error)")
                    }
                })
            }
            // Build a Google search URL with parameters
            var components = URLComponents(string: "https://www.google.com/search")!
            components.queryItems = [
                URLQueryItem(name: "q", value: "Swift WebView tutorial"), // Search query
                URLQueryItem(name: "hl", value: "en"),                    // Language
                URLQueryItem(name: "source", value: "ios-app")            // Optional source tag
            ]
            
            if let url = components.url {
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url)
                } else {
                    print("Cannot open URL")
                }
            }
            //
        } else if message.name == "" {

        }
    }
    
    // MARK: - WKNavigationDelegate
    func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse,
                 decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        if navigationResponse.isForMainFrame {
            print("Main frame response: \(navigationResponse.response.url?.absoluteString ?? "")")
        }
        decisionHandler(.allow)
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        print("START loading: \(webView.url?.absoluteString ?? "nil")")
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if let mwv = mainNavigation, mwv === navigation {
            print("FINISHED main load")
        } else {
            print("FINISHED sub load")
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("LOAD FAILED: \(error.localizedDescription)")
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
                 withError error: Error) {
        print("PROVISIONAL FAIL: \(error.localizedDescription)")
    }
}

//window.webkit.messageHandlers.ConversationToken.postMessage("Hello from JS!");
//        //webView.evaluateJavaScript("window.webkit?.messageHandlers?.ConversationToken?.postMessage?.('Page ready!')")
//{ _, error in if let error = error { print("JS error: \(error)") } }
// Load local HTML or remote URL
/*if let fileURL = Bundle.main.url(forResource: "index", withExtension: "html") {
    var request = URLRequest(url: fileURL)
    // 1. HTTP header (works for the initial request)
    request.addValue("session_id=ABC123; logged_in=true", forHTTPHeaderField: "Cookie")
    mainNavigation = webview.load(request)
}*/
