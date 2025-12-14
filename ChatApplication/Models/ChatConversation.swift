//
//  ChatConversation.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import Foundation

struct ChatConversation: Identifiable, Codable {
    let id: String
    let title: String
    var messages: [ChatMessage]
    var lastMessage: ChatMessage?
    var unreadCount: Int
    let createdAt: Date
    
    init(id: String = UUID().uuidString,
         title: String,
         messages: [ChatMessage] = [],
         unreadCount: Int = 0,
         createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.messages = messages
        self.lastMessage = messages.last
        self.unreadCount = unreadCount
        self.createdAt = createdAt
    }
    
    mutating func addMessage(_ message: ChatMessage) {
        messages.append(message)
        lastMessage = message
        if !message.isFromUser {
            unreadCount += 1
        }
    }
    
    mutating func markAsRead() {
        unreadCount = 0
    }
    
    mutating func updateMessageStatus(messageId: String, status: ChatMessage.MessageStatus) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            messages[index].status = status
            
            // Also update lastMessage if it matches
            if lastMessage?.id == messageId {
                lastMessage?.status = status
            }
        }
    }
}

