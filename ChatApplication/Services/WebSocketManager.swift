//
//  WebSocketManager.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import Foundation

class WebSocketManager: NSObject, ObservableObject {
    @Published var isConnected: Bool = false
    @Published var receivedMessages: [ChatMessage] = []
    
   private var webSocketTask: URLSessionWebSocketTask?
    private var urlSession: URLSession?
    
    // WebSocket URL - Base URL for PieSocket
    private let baseURL = "wss://demo.piesocket.com/v3"
    private let apiKey = "yEvlSlD9HIwLmuvtpdHCE5uwgHZv1fDgsxdEOg3I"
    
    override init() {
        super.init()
        urlSession = URLSession(configuration: .default, delegate: self, delegateQueue: OperationQueue())
    }
    
    func connect(roomId: String) {
        disconnect()
        
        // URL Encode the Room ID (Critical for spaces/special chars)
        guard let encodedRoomId = roomId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            print("❌ Error: Could not encode Room ID: \(roomId)")
            return
        }
        
        // Construct URL
        let urlString = "\(baseURL)/\(encodedRoomId)?api_key=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            print("❌ Invalid WebSocket URL: \(urlString)")
            return
        }
        
        print("Connecting to PieSocket...")
        print("Room: \(roomId)")
        print("URL: \(baseURL)/\(encodedRoomId)...")
        
        webSocketTask = urlSession?.webSocketTask(with: url)
        webSocketTask?.resume()
    }
    
    func disconnect() {
        if isConnected {
            print("🔌 Disconnecting WebSocket")
        }
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        DispatchQueue.main.async {
            self.isConnected = false
        }
    }
    
    func sendMessage(_ message: ChatMessage, completion: @escaping (Result<Void, Error>) -> Void) {
        
        guard isConnected else {
            let error = NSError(domain: "WebSocket", code: -1, userInfo: [NSLocalizedDescriptionKey: "Not connected"])
            completion(.failure(error))
            return
        }
        
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(message)
            
            if let jsonString = String(data: data, encoding: .utf8) {
                let wsMessage = URLSessionWebSocketTask.Message.string(jsonString)
                
                webSocketTask?.send(wsMessage) { error in
                    if let error = error {
                        completion(.failure(error))
                    } else {
                        completion(.success(()))
                    }
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                print("receved message sucessfully: \(message)")
                switch message {
                case .string(let text):
                    self?.handleReceivedMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self?.handleReceivedMessage(text)
                    }
                @unknown default:
                    break
                }
                
                // Continue receiving messages
                self?.receiveMessage()
                
            case .failure(let error):
                print("❌ WebSocket receive error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self?.isConnected = false
                }
            }
        }
    }
    
    private func handleReceivedMessage(_ text: String) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        if let data = text.data(using: .utf8),
           let message = try? decoder.decode(ChatMessage.self, from: data) {
            DispatchQueue.main.async {
                self.receivedMessages.append(message)
            }
        } else {
            // For now, we only support our JSON format, so we ignore raw text
            print("⚠️ Received non-JSON message: \(text)")
        }
    }
    
    private func sendPing() {
        webSocketTask?.sendPing { error in
            if let error = error {
                print("Ping error: \(error.localizedDescription)")
            }
        }
    }
    
    deinit {
        disconnect()
    }
}

extension WebSocketManager: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        print("✅ WebSocket connected successfully")
        DispatchQueue.main.async {
            self.isConnected = true
        }
        
        // Start receiving messages and send ping once connected
        receiveMessage()
        sendPing()
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        let reasonString = reason.flatMap { String(data: $0, encoding: .utf8) } ?? "No reason"
        print("🔌 WebSocket disconnected. Code: \(closeCode), Reason: \(reasonString)")
        
        DispatchQueue.main.async {
            self.isConnected = false
        }
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error = error {
            print("❌ WebSocket Connection Error: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.isConnected = false
            }
        } else {
            print("ℹ️ WebSocket Task Completed")
        }
    }
}
