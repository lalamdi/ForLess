//
//  Deal.swift
//  ForLess
//

import Foundation

// MARK: - Deal

enum DealKind: String, Codable {
    case meal
    case grocery
}

struct Deal: Codable, Identifiable {
    var id: String?
    var storeId: String
    var title: String
    var description: String
    var photoURL: String?
    var kind: DealKind
    var originalPrice: Double
    var dealPrice: Double
    var quantityLeft: Int
    var pickupStart: Date
    var pickupEnd: Date
    var expiryDate: Date?      // groceries only

    var discountPercent: Int {
        guard originalPrice > 0 else { return 0 }
        return Int(((originalPrice - dealPrice) / originalPrice * 100).rounded())
    }
}
