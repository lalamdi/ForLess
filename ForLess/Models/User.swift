//
//  User.swift
//  ForLess
//

import Foundation

// MARK: - User

enum UserRole: String, Codable {
    case customer
    case business
}

struct SavedLocation: Codable, Hashable {
    var label: String          // "Home", "Work"
    var address: String        // "Education City, Doha"
    var latitude: Double
    var longitude: Double
}

struct User: Codable, Identifiable {
    var id: String?
    var name: String
    var phone: String
    var role: UserRole
    var savedLocations: [SavedLocation]
    var foodPreferences: [String]
    var username: String?          // used to log in (set when the account is created)
    var photoURL: String?          // profile picture (optional)
    var email: String?             // used to sign in and to verify the account
}
