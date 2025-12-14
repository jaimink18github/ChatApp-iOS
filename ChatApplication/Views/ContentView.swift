//
//  ContentView.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: ChatViewModel
    @State private var showingChatDetail = false
    
    var body: some View {
        NavigationStack {
            ChatListView()
                .alert("Error", isPresented: $viewModel.showError) {
                    Button("OK") {
                        viewModel.dismissError()
                    }
                } message: {
                    Text(viewModel.errorMessage)
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ChatViewModel())
}
