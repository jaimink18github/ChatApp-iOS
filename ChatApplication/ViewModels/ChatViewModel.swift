//
//  ChatViewModel.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import Foundation
import Combine
import SwiftUI

class ChatViewModel: ObservableObject {
    @Published var conversations: [ChatConversation] = []
    @Published var selectedConversation: ChatConversation?
    @Published var showError: Bool = false
    @Published var errorMessage: String = ""
    @Published var isLoading: Bool = false
    @Published var isNetworkAvailable: Bool = true
    @Published var isConnected: Bool = false
    @Published var currentUser: User
    
    private let webSocketManager = WebSocketManager()
    private let messageQueue = MessageQueue()
    private let networkMonitor = NetworkMonitor()
    
    private var cancellables = Set<AnyCancellable>()
    
    var queuedMessageCount: Int {
        messageQueue.queuedMessageCount
    }
    
    private let globleRoomId = "ChatAppGlobal"
    
    init() {
        // Initialize User
        if let existing = User.getCurrentUser() {
            self.currentUser = existing
        } else {
            self.currentUser = User.createDefault()
        }
        
        setupBindings()
        
        // Auto-connect to global room
        connect(roomId: globleRoomId)
    }
    
    private func setupBindings() {
        // Listen for received messages
        webSocketManager.$receivedMessages
            .sink { [weak self] messages in
                self?.handleReceivedMessages(messages)
            }
            .store(in: &cancellables)
        
        // Monitor network status
        networkMonitor.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isConnected in
                self?.isNetworkAvailable = isConnected
                if isConnected {
                    self?.retryQueuedMessages()
                } else {
                    self?.disconnect()
                }
            }
            .store(in: &cancellables)
        
        // Monitor WebSocket connection
        webSocketManager.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isConnected in
                self?.isConnected = isConnected
                if isConnected {
                    // Only process queue when we are actually connected
                    self?.processPendingMessages()
                }
            }
            .store(in: &cancellables)
    }
    
    // startChat with user
    func startChat(userId: String, username: String) {
        let trimmedId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty && trimmedId != currentUser.id else { return }
        
        if let existing = conversations.first(where: { $0.id == trimmedId }) {
            selectedConversation = existing
        } else {
            let newConversation = ChatConversation(
                id: trimmedId,
                title: username,
                messages: []
            )
            conversations.append(newConversation)
            selectedConversation = newConversation
        }
    }
    
    func connect(roomId: String) {
        webSocketManager.connect(roomId: roomId)
    }
    
    func disconnect() {
        webSocketManager.disconnect()
    }
    
    func sendMessage(content: String, conversationId: String) {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        // conversationId IS the recipientId in this model
        let recipientId = conversationId
        
        let message = ChatMessage(
            conversationId: conversationId,
            content: content,
            senderId: currentUser.id,
            senderName: currentUser.username,
            recipientId: recipientId,
            isFromUser: true,
            status: .sending
        )
        
        // Add locally
        addMessageToConversation(message, targetConversationId: conversationId)
        
        //  Check network
        if !isNetworkAvailable {
            var queuedMsg = message
            queuedMsg.status = .queued
            queueMessage(queuedMsg)
            return
        }
        
        webSocketManager.sendMessage(message) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success():
                    self?.updateMessageStatus(messageId: message.id, status: .sent)
                case .failure(let error):
                    self?.updateMessageStatus(messageId: message.id, status: .failed)
                    self?.queueMessage(message)
                    self?.showError(message: "Failed to send message: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func queueMessage(_ message: ChatMessage) {
        messageQueue.enqueue(message)
        updateMessageStatus(messageId: message.id, status: .queued)
    }

    private func retryQueuedMessages() {
        connect(roomId: globleRoomId)
    }
    
    private func processPendingMessages() {
        let queuedMessages = messageQueue.dequeueAll()

        for message in queuedMessages {
            updateMessageStatus(messageId: message.id, status: .sending)
            webSocketManager.sendMessage(message) { [weak self] result in
                DispatchQueue.main.async {
                    switch result {
                    case .success():
                        self?.updateMessageStatus(messageId: message.id, status: .sent)
                    case .failure:
                        self?.messageQueue.enqueue(message)
                        self?.updateMessageStatus(messageId: message.id, status: .queued)
                    }
                }
            }
        }
    }
    
    private func addMessageToConversation(_ message: ChatMessage, targetConversationId: String? = nil) {
        // Use provided target ID or try to deduce from message
        let targetId = targetConversationId ?? (message.senderId == currentUser.id ? message.recipientId : message.senderId)
        
        if let index = conversations.firstIndex(where: { $0.id == targetId }) {
            conversations[index].addMessage(message)
            
            // Mark read if active
            if selectedConversation?.id == targetId {
                conversations[index].markAsRead()
                selectedConversation = conversations[index]
            }
        } else {
            // New conversation discovered from incoming message
             let partnerName = (message.senderId == currentUser.id) ? "User \(targetId.prefix(4))" : message.senderName
            var newConv = ChatConversation(id: targetId, title: partnerName)
            newConv.addMessage(message)
            conversations.append(newConv)
        }
    }
    
    private func updateMessageStatus(messageId: String, status: ChatMessage.MessageStatus) {
        for (index, _) in conversations.enumerated() {
             conversations[index].updateMessageStatus(messageId: messageId, status: status)
        }
        // Sync selection
        if let selected = selectedConversation, let updated = conversations.first(where: { $0.id == selected.id }) {
            selectedConversation = updated
        }
    }
    
    private func handleReceivedMessages(_ messages: [ChatMessage]) {
        for var message in messages {
            // Filter: Must be To Me or From Me
            let isToMe = (message.recipientId == currentUser.id)
            let isFromMe = (message.senderId == currentUser.id)
            
            guard isToMe || isFromMe else { continue }
            
            message.isFromUser = isFromMe
            
            // Determine conversation ID (Partner ID)
            let partnerId = isFromMe ? message.recipientId : message.senderId
            
            // Check if we already have this message (deduplication)
            let alreadyExists = conversations.contains { conv in
                conv.id == partnerId && conv.messages.contains { $0.id == message.id }
            }
            
            if !alreadyExists {
                addMessageToConversation(message, targetConversationId: partnerId)
            }
        }
    }
    
    func selectConversation(_ conversation: ChatConversation) {
        if let index = conversations.firstIndex(where: { $0.id == conversation.id }) {
            conversations[index].markAsRead()
            selectedConversation = conversations[index]
        }
    }
    
    func createNewConversation(title: String) {
        let conversation = ChatConversation(title: title)
        conversations.append(conversation)
    }
    
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
    
    func dismissError() {
        showError = false
        errorMessage = ""
    }
    
    func markAsRead(conversationId: String) {
        if let index = conversations.firstIndex(where: { $0.id == conversationId }) {
            conversations[index].markAsRead()
            if selectedConversation?.id == conversationId {
                selectedConversation = conversations[index]
            }
        }
    }
}
