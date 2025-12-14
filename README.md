# ChatApplication - Real-Time Chat App

A native iOS chat application built with SwiftUI that supports real-time communication via WebSocket and offline message queueing.

## Features

### ✅ Implemented Requirements

#### P0 - Critical Features
- **Real-Time WebSocket Communication**: Uses piehost.com WebSocket tester for live messaging
- **Offline Message Queueing**: Automatically queues messages when offline and retries when connection is restored
- **Network Monitoring**: Real-time network status tracking with visual indicators
- **Error Handling**: Clear alerts for API and network failures
- **Empty State Handling**: Proper UI for no chats and no internet scenarios

#### P1 - Important Features
- **Unread Message Previews**: Badge counts and preview of latest messages
- **Message Status Indicators**: Visual feedback for sending, sent, failed, and queued states

#### P2 - Nice-to-Have Features
- **Chat Navigation**: Switch between individual chat conversations
- **Message Timestamps**: Display time for each message
- **Connection Status**: Real-time online/offline indicator

## Architecture

### Project Structure
```
ChatApplication/
├── ChatApplicationApp.swift          # App entry point
├── Models/
│   ├── ChatMessage.swift             # Message data model
│   └── ChatConversation.swift        # Conversation data model
├── ViewModels/
│   └── ChatViewModel.swift           # Main business logic
├── Views/
│   ├── ContentView.swift             # Root view
│   ├── ChatListView.swift            # Conversation list
│   └── ChatDetailView.swift          # Individual chat view
└── Services/
    ├── WebSocketManager.swift        # WebSocket handling
    ├── MessageQueue.swift            # Offline message queue
    └── NetworkMonitor.swift          # Network connectivity monitoring
```

### Key Components

1. **WebSocketManager**: Handles real-time bidirectional communication with the WebSocket server
2. **MessageQueue**: Persists failed messages and manages automatic retry logic
3. **NetworkMonitor**: Monitors network connectivity using Apple's Network framework
4. **ChatViewModel**: Orchestrates all services and manages application state

## How to Run

### Prerequisites
- Xcode 15.0 or later
- iOS 16.0 or later
- macOS for development

### Steps
1. Open `ChatApp.xcworkspace` in Xcode
2. Select a simulator or connected device
3. Press `Cmd + R` to build and run

## Features in Detail

### Message Statuses
- **Sending** (spinner): Message is being sent
- **Sent** (checkmark): Successfully delivered
- **Failed** (red exclamation): Send failed
- **Queued** (orange clock): Waiting for network

### Visual Design
- Modern gradient message bubbles
- Smooth animations
- Real-time status indicators
- Clean, intuitive interface

## Technical Highlights

- **Native Swift & SwiftUI**: 100% native implementation
- **Combine Framework**: Reactive programming for state management
- **URLSession WebSocket**: Native WebSocket support
- **UserDefaults Persistence**: Queue survives app restarts
- **Network Framework**: System-level network monitoring

## Deliverables

- ✅ GitHub Repository with complete source code  
- ✅ Xcode Workspace for easy project setup
- ⏳ Demo recording (to be created after testing)
- ❌ APK File (N/A - this is an iOS app, not Android)

## Notes

- The app clears conversations on app close as per requirements
- WebSocket URL can be configured in `WebSocketManager.swift`
- All messages are queued when network is unavailable

## License

This project was created as a technical assessment.
