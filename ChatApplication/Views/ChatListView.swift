//
//  ChatListView.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import SwiftUI

struct ChatListView: View {
    @EnvironmentObject var viewModel: ChatViewModel
    @State private var targetUserId: String = ""
    @State private var targetUsername: String = ""
    @State private var showingNewChat = false
    
    var body: some View {
        NavigationStack {
            VStack {
                topBarView
                
                // Network status banner
                if !viewModel.isNetworkAvailable {
                    NetworkStatusBanner()
                }
                Spacer()
                if viewModel.conversations.isEmpty {
                    addUserView
                } else {
                    conversationsList
                }
                Spacer()
            }
            .padding(.top, 1)
            .sheet(isPresented: $showingNewChat) {
                addUserSheet
            }
        }
    }
    
    private var topBarView: some View {
        HStack(spacing: 12) {
            Text("ChatApp")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.blue, Color.purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Spacer()

            if !viewModel.conversations.isEmpty {
                Button {
                    showingNewChat = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.blue, Color.purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .shadow(radius: 4)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    
    private var addUserView: some View {
        VStack(spacing: 20) {
            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.blue, Color.purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(.bottom, 15)
            
            Text("Start a New Chat")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Enter User ID to start chatting")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, 10)
            
            TextField("User ID", text: $targetUserId)
                .font(.system(size: 16))
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                )
                .padding(.horizontal)
                .autocapitalization(.none)

            TextField("Display Name (Optional)", text: $targetUsername)
                .font(.system(size: 16))
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                )
                .padding(.horizontal)
            
            Button(action: startChat) {
                Text("Start Chat")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: targetUserId.isEmpty ? [Color.gray] : [Color.blue, Color.purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(25)
            }
            .disabled(targetUserId.isEmpty)
            .padding(.horizontal)
        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(.ultraThinMaterial)
    }
    
    private var addUserSheet: some View {
        NavigationView {
            addUserView
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showingNewChat = false
                        }
                    }
                }
        }
        .presentationDetents([.medium])
    }
    
    private func startChat() {
        let name = targetUsername.isEmpty ? "User \(targetUserId.prefix(4))" : targetUsername
        viewModel.startChat(userId: targetUserId, username: name)
        targetUserId = ""
        targetUsername = ""
        showingNewChat = false
    }
    
    private var conversationsList: some View {
        List {
            // Queue status banner
            if viewModel.queuedMessageCount > 0 {
                queueStatusBanner
            }
            
            // Conversations
            ForEach(viewModel.conversations) { conversation in
                NavigationLink {
                    ChatDetailView(conversation: conversation)
                } label: {
                    ConversationRow(conversation: conversation)
                }
            }
        }
        .listStyle(.insetGrouped)
    }
    
    private var queueStatusBanner: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Offline Messages")
                    .font(.headline)
                Text("\(viewModel.queuedMessageCount) message(s) queued for sending")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
    
    // navigation title
    private var navigationTitle: some View {
        Text("ChatApplication")
            .foregroundColor(.black)
            .font(.title2)
    }
}

struct ConversationRow: View {
    let conversation: ChatConversation
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "person.fill")
                    .foregroundColor(.white)
                    .font(.title3)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(conversation.title)
                        .font(.headline)
                    
                    Spacer()
                    
                    if let lastMessage = conversation.lastMessage {
                        Text(lastMessage.timestamp, style: .time)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let lastMessage = conversation.lastMessage {
                    HStack {
                        // Message status indicator
                        messageStatusIcon(lastMessage.status)
                        
                        Text(lastMessage.content)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                        
                        Spacer()
                        // Unread badge
                        if conversation.unreadCount > 0 {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.blue,Color.purple],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 22, height: 22)
                                
                                Text("\(conversation.unreadCount)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                } else {
                    Text("No messages yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            
        }
        .padding(.vertical, 4)
    }
    
    @ViewBuilder
    private func messageStatusIcon(_ status: ChatMessage.MessageStatus) -> some View {
        switch status {
        case .sending:
            EmptyView()
        case .sent:
            Image(systemName: "checkmark")
                .font(.caption2)
                .foregroundColor(.blue)
        case .failed:
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundColor(.red)
                .font(.caption)
        case .queued:
            Image(systemName: "clock.fill")
                .foregroundColor(.orange)
                .font(.caption)
        }
    }
}

#Preview {
    NavigationStack {
        ChatListView()
            .environmentObject(ChatViewModel())
    }
}
