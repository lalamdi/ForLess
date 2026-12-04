//
//  NotificationManager.swift
//  ForLess
//
//  Sprint 6: local reminders on the customer's phone.
//  - Pickup reminder: 15 minutes before the pickup window starts
//    (or right away if the window has already started).
//  - Expiry reminder: for grocery items, at 9:00 AM the day before they expire
//    (only if "Expiry reminders" is on in Profile > Notifications).
//  Local notifications need no server, only the user's permission.
//

import Foundation
import UserNotifications

enum NotificationManager {

    /// Asks once for permission. Safe to call many times.
    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        default:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        }
    }

    /// Schedules the reminders for a newly placed order.
    static func scheduleReminders(orderId: String, storeName: String, deals: [Deal]) {
        Task {
            guard await requestPermission() else { return }

            // Pickup reminder (uses the earliest pickup start of the order)
            if let start = deals.map({ $0.pickupStart }).min() {
                let remindAt = start.addingTimeInterval(-15 * 60)
                schedule(
                    id: "pickup-\(orderId)",
                    title: "Pickup soon at \(storeName)",
                    body: "Your order can be picked up from \(start.formatted(date: .omitted, time: .shortened)). Don't forget your pickup code.",
                    at: remindAt
                )
            }

            // Expiry reminders for groceries
            let wantsExpiry = UserDefaults.standard.object(forKey: "notifyExpiry") as? Bool ?? true
            guard wantsExpiry else { return }
            let calendar = Calendar.current
            for deal in deals where deal.kind == .grocery {
                guard let expiry = deal.expiryDate,
                      let dayBefore = calendar.date(byAdding: .day, value: -1, to: expiry),
                      let remindAt = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: dayBefore)
                else { continue }
                schedule(
                    id: "expiry-\(orderId)-\(deal.id ?? deal.title)",
                    title: "\(deal.title) expires tomorrow",
                    body: "Enjoy it before \(expiry.formatted(date: .abbreviated, time: .omitted)) so nothing goes to waste.",
                    at: remindAt
                )
            }
        }
    }

    /// Removes the reminders of an order (e.g. when it is cancelled).
    static func cancelReminders(orderId: String) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests.map(\.identifier).filter { $0.contains(orderId) }
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }

    // MARK: - Helper

    private static func schedule(id: String, title: String, body: String, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        // If the time has already passed, show it in 5 seconds instead
        let seconds = max(5, date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        )
    }
}
