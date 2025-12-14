//
//  ChatApplicationApp.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import SwiftUI

@main
struct ChatApplicationApp: App {
    @StateObject private var viewModel = ChatViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
