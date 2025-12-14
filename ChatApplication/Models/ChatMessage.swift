//
//  ChatMessage.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import Foundation

struct ChatMessage: Identifiable, Codable {
    let id: String
    let conversationId: String
    let content: String
    let timestamp: Date
    var isFromUser: Bool
    let senderId: String
    let senderName: String
    let recipientId: String
    var status: MessageStatus
    
    init(id: String = UUID().uuidString,
         conversationId: String,
         content: String,
         timestamp: Date = Date(),
         senderId: String,
         senderName: String,
         recipientId: String,
         isFromUser: Bool = true,
         status: MessageStatus = .sent) {
        self.id = id
        self.conversationId = conversationId
        self.content = content
        self.timestamp = timestamp
        self.senderId = senderId
        self.senderName = senderName
        self.recipientId = recipientId
        self.isFromUser = isFromUser
        self.status = status
    }
    
    enum MessageStatus: String, Codable {
        case sending
        case sent
        case failed
        case queued
    }
}

struct User: Codable, Identifiable {
    let id: String
    var username: String
    
    // Save current user to UserDefaults
    func save() {
        if let encoded = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(encoded, forKey: "currentUser")
        }
    }
    
    // Retrieve current user from UserDefaults
    static func getCurrentUser() -> User? {
        if let data = UserDefaults.standard.data(forKey: "currentUser"),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            return user
        }
        return nil
    }
    
    static func createDefault() -> User {
        let newUser = User(id: "1234", username: "Jaimini") // default static values
        newUser.save()
        return newUser
    }
}
