//
//  MessageQueue.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import Foundation

class MessageQueue: ObservableObject {
    @Published var queuedMessages: [ChatMessage] = []
    private let userDefaults = UserDefaults.standard
    private let queueKey = "MessageQueue"
    
    init() {
        loadQueue()
    }
    
    func enqueue(_ message: ChatMessage) {
        var updatedMessage = message
        updatedMessage.status = .queued
        queuedMessages.append(updatedMessage)
        saveQueue()
    }
    
    func dequeue(_ messageId: String) {
        queuedMessages.removeAll { $0.id == messageId }
        saveQueue()
    }
    
    func dequeueAll() -> [ChatMessage] {
        let messages = queuedMessages
        queuedMessages.removeAll()
        saveQueue()
        return messages
    }
    
    func updateStatus(_ messageId: String, status: ChatMessage.MessageStatus) {
        if let index = queuedMessages.firstIndex(where: { $0.id == messageId }) {
            queuedMessages[index].status = status
            saveQueue()
        }
    }
    
    private func saveQueue() {
        if let encoded = try? JSONEncoder().encode(queuedMessages) {
            userDefaults.set(encoded, forKey: queueKey)
        }
    }
    
    private func loadQueue() {
        if let data = userDefaults.data(forKey: queueKey),
           let decoded = try? JSONDecoder().decode([ChatMessage].self, from: data) {
            queuedMessages = decoded
        }
    }
    
    func clearQueue() {
        queuedMessages.removeAll()
        saveQueue()
    }
    
    var hasQueuedMessages: Bool {
        !queuedMessages.isEmpty
    }
    
    var queuedMessageCount: Int {
        queuedMessages.count
    }
}
