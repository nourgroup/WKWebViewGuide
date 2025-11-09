//
//  UIKitViewControllerWrapper.swift
//  WebViewWKGuide
//
//  Created by n.oummadi on 07/11/2025.
//

import Foundation
import SwiftUI


struct UIKitViewControllerWrapper : UIViewControllerRepresentable {

    typealias UIViewControllerType = MainWebViewController

    func makeUIViewController(context: Context) -> MainWebViewController {

        return MainWebViewController()

    }
    func updateUIViewController(_ uiViewController: MainWebViewController, context: Context) {
        // Update logic if needed
    }

}
