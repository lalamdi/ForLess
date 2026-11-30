//
//  Store.swift
//  ForLess
//

import Foundation

// MARK: - Store

enum StoreType: String, Codable {
    case restaurant
    case grocery
}

struct Store: Codable, Identifiable {
    var id: String?
    var googlePlaceId: String?
    var name: String
    var type: StoreType
    var address: String
    var latitude: Double
    var longitude: Double
    var rating: Double?
    var photoURL: String?
    var ownerId: String?
    var phone: String?          // contact number shown to customers (not the sign-in number)
    var category: String?       // e.g. "Arabic", "Bakery & sweets", "Dairy & eggs" (used by the Home filter chips)
}
