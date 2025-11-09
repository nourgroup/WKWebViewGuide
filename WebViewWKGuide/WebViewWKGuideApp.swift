//
//  WebViewWKGuideApp.swift
//  WebViewWKGuide
//
//  Created by n.oummadi on 07/11/2025.
//

import SwiftUI

@main
struct WebViewWKGuideApp: App {
    var body: some Scene {
        WindowGroup {
            VStack {
                UIKitViewControllerWrapper().edgesIgnoringSafeArea(.all) // Optional
            }
        }
    }
}
