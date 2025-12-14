//
//  User.swift
//  ChatApplication
//
//  Created on 12/12/2024.
//

import Foundation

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
        let newUser = User(id: UUID().uuidString, username: "User_\(Int.random(in: 1000...9999))")
        newUser.save()
        return newUser
    }
}
