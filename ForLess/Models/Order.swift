//
//  Order.swift
//  ForLess
//

import Foundation

// MARK: - Order

enum OrderStatus: String, Codable {
    case new
    case preparing
    case ready
    case pickedUp
    case cancelled
}

enum PaymentMethod: String, Codable {
    case applePay
    case card
    case payAtPickup
}

struct OrderItem: Codable, Hashable {
    var dealId: String
    var title: String
    var quantity: Int
    var price: Double
}

struct Order: Codable, Identifiable {
    var id: String?
    var customerId: String
    var storeId: String
    var items: [OrderItem]
    var total: Double
    var paymentMethod: PaymentMethod
    var status: OrderStatus
    var pickupCode: String
    var notes: String?
    var createdAt: Date
}
