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

/// Sprint 6: which meal service the surplus is left over from.
enum MealPeriod: String, Codable, CaseIterable {
    case breakfast
    case lunch
    case dinner

    var title: String { rawValue.capitalized }

    /// Older deals have no mealPeriod saved, so it is guessed from the pickup start time.
    static func guess(from date: Date) -> MealPeriod {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 12 { return .breakfast }
        if hour < 17 { return .lunch }
        return .dinner
    }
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
    var mealPeriod: MealPeriod?    // Sprint 6: meals only (breakfast, lunch or dinner leftovers)
    var postedQuantity: Int?       // Sprint 6: how many were posted (quantityLeft goes down as they sell)

    /// The meal this surplus comes from (saved, or guessed for older deals).
    var period: MealPeriod {
        mealPeriod ?? MealPeriod.guess(from: pickupStart)
    }

    var discountPercent: Int {
        guard originalPrice > 0 else { return 0 }
        return Int(((originalPrice - dealPrice) / originalPrice * 100).rounded())
    }
}
