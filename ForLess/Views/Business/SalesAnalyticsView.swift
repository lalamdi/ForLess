//
//  SalesAnalyticsView.swift
//  ForLess
//
//  Created by Leen Almeadadi on 10/11/2026.
//

//  Business "Sales & analytics" screen, opened from the Profile tab.
//  Switch between Weekly, Monthly and All time to see total sales, orders,
//  average order, meals saved and best sellers.
//  Weekly covers the last 7 days (a bar for each day), Monthly covers the last 30 days (a bar for each 5 days),
//  and All time has a line that shows how total sales grew (no dates).
//  Only orders that were picked up are counted, by the day they were ordered.
//
//  Sprint 6 additions:
//  - Surplus by meal: for breakfast, lunch and dinner leftovers (and groceries),
//    how much sold, how much was left unsold, and the latest time orders still came in.
//  - Customers: unique and returning customers, and how many orders were completed.
//  - Impact (UN SDG 12.3, halving food waste): food rescued, CO2e avoided
//    and money customers saved. Food and CO2 are estimates (see ImpactEstimate).
//

import SwiftUI
import Charts

struct SalesAnalyticsView: View {
    let orders: [Order]            // all orders of the store
    let deals: [String: Deal]      // dealId -> deal (for the best sellers' pictures)
    var storeId: String? = nil     // Sprint 6: used to load all of the store's deals (also unsold ones)

    @State private var allDeals: [Deal] = []
    @StateObject private var data = DataStore()

    enum Period: String, CaseIterable {
        case week = "Weekly"
        case month = "Monthly"
        case all = "All time"
    }

    /// One bar of the chart.
    struct Bar {
        let label: String
        let value: Double
    }

    /// One point of the growth line: total sales after this many orders.
    struct GrowthPoint: Identifiable {
        let id: Int
        let total: Double
    }

    @State private var period: Period = .week
    private let calendar = Calendar.current

    // MARK: - Numbers

    private var doneOrders: [Order] {
        orders.filter { $0.status == .pickedUp }
    }

    /// Picked up orders between two dates (nil means no limit).
    private func ordersBetween(_ from: Date?, _ to: Date?) -> [Order] {
        doneOrders.filter { order in
            if let from, order.createdAt < from { return false }
            if let to, order.createdAt >= to { return false }
            return true
        }
    }

    private func sales(of list: [Order]) -> Double {
        list.reduce(0) { $0 + $1.total }
    }

    /// Where the chosen period starts (nil = all time).
    /// Weekly = the last 7 days (today and the 6 days before). Monthly = the last 30 days.
    /// Because both end today, Monthly can never be smaller than Weekly.
    private var periodStart: Date? {
        let today = calendar.startOfDay(for: Date())
        switch period {
        case .week:
            return calendar.date(byAdding: .day, value: -6, to: today)
        case .month:
            return calendar.date(byAdding: .day, value: -29, to: today)
        case .all:
            return nil
        }
    }

    private var periodOrders: [Order] {
        ordersBetween(periodStart, nil)
    }

    private var totalSales: Double {
        sales(of: periodOrders)
    }

    private var mealsSaved: Int {
        periodOrders.reduce(0) { total, order in
            total + order.items.reduce(0) { $0 + $1.quantity }
        }
    }

    private var averageOrder: Double {
        periodOrders.isEmpty ? 0 : totalSales / Double(periodOrders.count)
    }

    /// "18% vs previous 7 days": compared with the same number of days before (not for All time).
    private var change: (text: String, isUp: Bool)? {
        guard let start = periodStart else { return nil }
        let days = period == .week ? 7 : 30
        guard let previousStart = calendar.date(byAdding: .day, value: -days, to: start) else { return nil }

        let before = sales(of: ordersBetween(previousStart, start))
        guard before > 0 else { return nil }

        let percent = Int(((totalSales - before) / before * 100).rounded())
        let arrow = percent >= 0 ? "↑" : "↓"
        return ("\(arrow) \(abs(percent))% vs previous \(days) days", percent >= 0)
    }

    /// Bars of the chart: days for Weekly, months for Monthly (none for All time).
    private var bars: [Bar] {
        switch period {
        case .week:
            // the 7 days of the current week
            let weekStart = periodStart ?? calendar.startOfDay(for: Date())
            return (0..<7).map { index in
                let day = calendar.date(byAdding: .day, value: index, to: weekStart) ?? weekStart
                let next = calendar.date(byAdding: .day, value: 1, to: day) ?? day
                return Bar(label: day.formatted(.dateTime.weekday(.abbreviated)),
                           value: sales(of: ordersBetween(day, next)))
            }

        case .month:
            // 6 bars of 5 days each, covering the last 30 days
            let monthStart = periodStart ?? calendar.startOfDay(for: Date())
            return (0..<6).map { index in
                let from = calendar.date(byAdding: .day, value: index * 5, to: monthStart) ?? monthStart
                let to = calendar.date(byAdding: .day, value: 5, to: from) ?? from
                return Bar(label: from.formatted(.dateTime.day().month(.abbreviated)),
                           value: sales(of: ordersBetween(from, to)))
            }

        case .all:
            return []   // All time has no chart
        }
    }

    /// Small text under "Total sales" that says which period the numbers are for.
    private var periodName: String {
        switch period {
        case .week: return "Last 7 days"
        case .month: return "Last 30 days"
        case .all: return "All time"
        }
    }

    /// Total sales after each completed order, from the first to the last.
    private var growthPoints: [GrowthPoint] {
        var running = 0.0
        var points = [GrowthPoint(id: 0, total: 0)]
        let sortedOrders = doneOrders.sorted { $0.createdAt < $1.createdAt }
        for (index, order) in sortedOrders.enumerated() {
            running += order.total
            points.append(GrowthPoint(id: index + 1, total: running))
        }
        return points
    }

    /// Items sold in this period, most sold first (top 3).
    private var bestSellers: [(dealId: String, title: String, sold: Int, sales: Double)] {
        var totals: [String: (title: String, sold: Int, sales: Double)] = [:]
        for order in periodOrders {
            for item in order.items {
                let old = totals[item.dealId] ?? (title: item.title, sold: 0, sales: 0)
                totals[item.dealId] = (title: item.title, sold: old.sold + item.quantity, sales: old.sales + item.price * Double(item.quantity))
            }
        }
        let sorted = totals.map { (dealId: $0.key, title: $0.value.title, sold: $0.value.sold, sales: $0.value.sales) }
            .sorted { $0.sold > $1.sold }
        return Array(sorted.prefix(3))
    }

    // MARK: - Sprint 6: surplus by meal

    /// One row of the "Surplus by meal" card.
    struct SurplusRow: Identifiable {
        let id: String          // "Breakfast", "Lunch", "Dinner" or "Groceries"
        let icon: String
        let sold: Int
        let unsold: Int         // left over when the pickup window or expiry date passed
        let lastOrder: Date?    // latest time of day an order came in

        var sellThrough: Int? {
            let total = sold + unsold
            return total == 0 ? nil : Int((Double(sold) / Double(total) * 100).rounded())
        }
    }

    /// Finds a deal by its ID (all store deals first, then the ones from orders).
    private func dealFor(_ id: String) -> Deal? {
        allDeals.first { $0.id == id } ?? deals[id]
    }

    /// "Breakfast", "Lunch", "Dinner" or "Groceries" for a deal.
    private func group(of deal: Deal) -> String {
        deal.kind == .grocery ? "Groceries" : deal.period.title
    }

    /// Deals in this period whose pickup window (meals) or expiry date (groceries) has passed.
    private var finishedDeals: [Deal] {
        let now = Date()
        return allDeals.filter { deal in
            if let start = periodStart, deal.pickupStart < start { return false }
            let end = deal.kind == .grocery ? (deal.expiryDate ?? deal.pickupEnd) : deal.pickupEnd
            return end < now
        }
    }

    private var surplusRows: [SurplusRow] {
        var sold: [String: Int] = [:]
        var lastOrder: [String: Date] = [:]
        for order in periodOrders {
            for item in order.items {
                guard let deal = dealFor(item.dealId) else { continue }
                let key = group(of: deal)
                sold[key, default: 0] += item.quantity
                // Keep only the time of day, to compare orders from different days
                let time = timeOfDay(order.createdAt)
                if time > (lastOrder[key] ?? .distantPast) { lastOrder[key] = time }
            }
        }
        var unsold: [String: Int] = [:]
        for deal in finishedDeals {
            unsold[group(of: deal), default: 0] += deal.quantityLeft
        }
        let groups: [(String, String)] = [
            ("Breakfast", "sunrise"), ("Lunch", "sun.max"),
            ("Dinner", "moon.stars"), ("Groceries", "cart")
        ]
        return groups.compactMap { name, icon in
            let row = SurplusRow(id: name, icon: icon, sold: sold[name] ?? 0,
                                 unsold: unsold[name] ?? 0, lastOrder: lastOrder[name])
            return row.sold + row.unsold > 0 ? row : nil
        }
    }

    /// The same clock time, but on today's date.
    private func timeOfDay(_ date: Date) -> Date {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return calendar.date(bySettingHour: parts.hour ?? 0, minute: parts.minute ?? 0, second: 0, of: Date()) ?? date
    }

    /// The meal with the most unsold items, for the tip under the card.
    private var tip: String? {
        guard let worst = surplusRows.filter({ $0.unsold > 0 }).max(by: { $0.unsold < $1.unsold }) else { return nil }
        if worst.id == "Groceries" {
            return "\(worst.unsold) grocery items expired unsold. Try a bigger discount a few days before the expiry date."
        }
        var text = "\(worst.unsold) \(worst.id.lowercased()) items were left unsold."
        if let last = worst.lastOrder {
            text += " Orders usually stop by \(last.formatted(date: .omitted, time: .shortened)), so post \(worst.id.lowercased()) leftovers earlier or with a bigger discount."
        } else {
            text += " Try posting them earlier or with a bigger discount."
        }
        return text
    }

    private var surplusByMealCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SURPLUS BY MEAL")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.muted)

            if surplusRows.isEmpty {
                Text("Once your deals finish, you will see how much of each meal's leftovers sold.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.muted)
            }

            ForEach(surplusRows) { row in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 10) {
                        Image(systemName: row.icon)
                            .frame(width: 28)
                            .foregroundStyle(Color.brand)
                        Text(row.id)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.ink)
                        Spacer()
                        if let percent = row.sellThrough {
                            Text("\(percent)% sold")
                                .font(.system(size: 14, weight: .heavy))
                                .foregroundStyle(percent >= 75 ? Color(hex: 0x1E6B45) : Color.brandText)
                        }
                    }
                    // Bar: sold (dark) vs left unsold (light)
                    GeometryReader { geometry in
                        let total = max(row.sold + row.unsold, 1)
                        HStack(spacing: 0) {
                            Rectangle().fill(Color.brand)
                                .frame(width: geometry.size.width * CGFloat(row.sold) / CGFloat(total))
                            Rectangle().fill(Color.brand.opacity(0.2))
                        }
                        .clipShape(Capsule())
                    }
                    .frame(height: 8)

                    Text(rowDetail(row))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.muted)
                }
                .padding(.vertical, 4)
            }

            if let tip {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lightbulb")
                        .foregroundStyle(Color.brand)
                    Text(tip)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.brandDark)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.brandLight, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18))
    }

    private func rowDetail(_ row: SurplusRow) -> String {
        var text = "\(row.sold) sold · \(row.unsold) left unsold"
        if let last = row.lastOrder {
            text += " · last order around \(last.formatted(date: .omitted, time: .shortened))"
        }
        return text
    }

    // MARK: - Sprint 6: customers and completion

    /// All orders placed in this period (any status), to compare completed with cancelled.
    private var allPeriodOrders: [Order] {
        orders.filter { order in
            guard let start = periodStart else { return true }
            return order.createdAt >= start
        }
    }

    private var uniqueCustomers: Int {
        Set(periodOrders.map { $0.customerId }).count
    }

    /// Customers in this period who have ordered at least twice from this store (ever).
    private var returningCustomers: Int {
        let periodCustomers = Set(periodOrders.map { $0.customerId })
        var counts: [String: Int] = [:]
        for order in doneOrders { counts[order.customerId, default: 0] += 1 }
        return periodCustomers.filter { (counts[$0] ?? 0) >= 2 }.count
    }

    /// Picked up orders out of all finished ones (picked up + cancelled/declined).
    private var completionRate: Int? {
        let finished = allPeriodOrders.filter { $0.status == .pickedUp || $0.status == .cancelled }
        guard !finished.isEmpty else { return nil }
        let done = finished.filter { $0.status == .pickedUp }.count
        return Int((Double(done) / Double(finished.count) * 100).rounded())
    }

    private var customersCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CUSTOMERS")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.muted)
            HStack(spacing: 10) {
                statBox(value: "\(uniqueCustomers)", label: "Customers",
                        textColor: Color.brandDark, background: Color.brandLight)
                statBox(value: "\(returningCustomers)", label: "Returning",
                        textColor: Color(hex: 0x1E6B45), background: Color(hex: 0xE7F3EC))
                statBox(value: completionRate.map { "\($0)%" } ?? "–", label: "Completed",
                        textColor: Color.brandDark, background: Color.brandLight)
            }
            Text("Completed = orders picked up out of all orders that were picked up, declined or cancelled.")
                .font(.system(size: 11))
                .foregroundStyle(Color.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Sprint 6: impact (SDG 12.3)

    /// Rough averages used for the impact numbers. Change them if you find better figures.
    enum ImpactEstimate {
        static let kgPerMeal = 0.4          // average weight of one surplus meal or grocery item
        static let co2PerKgFood = 2.5       // kg CO2e avoided per kg of food not wasted
    }

    private var foodRescuedKg: Double {
        Double(mealsSaved) * ImpactEstimate.kgPerMeal
    }

    private var co2AvoidedKg: Double {
        foodRescuedKg * ImpactEstimate.co2PerKgFood
    }

    /// How much customers saved compared with the original prices.
    private var customerSavings: Double {
        periodOrders.reduce(0) { total, order in
            total + order.items.reduce(0) { sum, item in
                guard let original = deals[item.dealId]?.originalPrice else { return sum }
                return sum + max(0, original - item.price) * Double(item.quantity)
            }
        }
    }

    private func kgText(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1))) + " kg"
    }

    private var impactCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("YOUR IMPACT")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.muted)
                Spacer()
                Text("SDG 12.3 · Less food waste")
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .foregroundStyle(Color(hex: 0x1E6B45))
                    .background(Color(hex: 0xE7F3EC), in: Capsule())
            }

            impactRow(icon: "leaf", title: "Food rescued", value: "≈ " + kgText(foodRescuedKg))
            impactRow(icon: "cloud", title: "CO₂e avoided", value: "≈ " + kgText(co2AvoidedKg))
            impactRow(icon: "banknote", title: "Customers saved", value: qar(customerSavings))
            impactRow(icon: "arrow.uturn.up", title: "Earned from food that would be wasted", value: qar(totalSales))

            Text("Food and CO₂e are estimates: about \(ImpactEstimate.kgPerMeal.formatted()) kg per item and \(ImpactEstimate.co2PerKgFood.formatted()) kg CO₂e per kg of food.")
                .font(.system(size: 11))
                .foregroundStyle(Color.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18))
    }

    private func impactRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 32, height: 32)
                .foregroundStyle(Color(hex: 0x1E6B45))
                .background(Color(hex: 0xE7F3EC), in: RoundedRectangle(cornerRadius: 10))
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Color.ink)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.ink)
        }
    }

    // MARK: - Screen

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                periodPicker
                salesCard
                statBoxes
                surplusByMealCard
                customersCard
                impactCard
                bestSellersCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground)
        .navigationTitle("Sales & analytics")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if let storeId {
                allDeals = (try? await data.fetchDeals(storeId: storeId)) ?? []
            }
        }
    }

    // MARK: - Pieces of the screen

    /// This week / This month / All time switch.
    private var periodPicker: some View {
        HStack(spacing: 4) {
            ForEach(Period.allCases, id: \.self) { option in
                Button {
                    period = option
                } label: {
                    Text(option.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(period == option ? Color.brandText : Color.muted)
                        .background(period == option ? Color.white : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color(hex: 0xEFE7E1), in: RoundedRectangle(cornerRadius: 14))
    }

    /// Total sales, the change and the bar chart.
    private var salesCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Total sales · \(periodName)")
                .font(.system(size: 13))
                .foregroundStyle(Color.muted)
            Text(qar(totalSales))
                .font(.system(size: 32, weight: .heavy))
                .foregroundStyle(Color.brandText)

            if let change {
                Text(change.text)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(change.isUp ? Color(hex: 0x1E6B45) : Color(hex: 0xC0392B))
            }

            if period == .all {
                growthChart
                    .padding(.top, 10)
            } else {
                chart
                    .padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18))
    }

    /// The tallest bar is dark orange, the others light orange.
    private var chart: some View {
        let highest = max(bars.map { $0.value }.max() ?? 0, 1)
        return HStack(alignment: .bottom, spacing: 10) {
            ForEach(Array(bars.enumerated()), id: \.offset) { _, bar in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(bar.value > 0 && bar.value == highest ? Color.brand : Color.brand.opacity(0.35))
                        .frame(height: bar.value > 0 ? max(6, CGFloat(bar.value / highest) * 110) : 4)
                    Text(bar.label)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.muted)
                }
                .frame(maxWidth: .infinity, alignment: .bottom)
            }
        }
        .frame(height: 140, alignment: .bottom)
    }

    /// A line that goes up as total sales grow, from the first order to today.
    @ViewBuilder
    private var growthChart: some View {
        if growthPoints.count < 3 {
            Text("Complete a few orders to see how your sales grow.")
                .font(.system(size: 13))
                .foregroundStyle(Color.muted)
        } else {
            VStack(spacing: 6) {
                Chart(growthPoints) { point in
                    AreaMark(x: .value("Order", point.id), y: .value("Sales", point.total))
                        .foregroundStyle(Color.brand.opacity(0.15))
                    LineMark(x: .value("Order", point.id), y: .value("Sales", point.total))
                        .foregroundStyle(Color.brand)
                        .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(height: 130)

                HStack {
                    Spacer()
                    Text("Today")
                }
                .font(.system(size: 11))
                .foregroundStyle(Color.muted)
            }
        }
    }

    /// Orders, Average order and Meals saved.
    private var statBoxes: some View {
        HStack(spacing: 10) {
            statBox(value: "\(periodOrders.count)", label: "Orders",
                    textColor: Color.brandDark, background: Color.brandLight)
            statBox(value: qar(averageOrder), label: "Avg order",
                    textColor: Color(hex: 0x1E6B45), background: Color(hex: 0xE7F3EC))
            statBox(value: "\(mealsSaved)", label: "Meals saved",
                    textColor: Color.brandDark, background: Color.brandLight)
        }
    }

    private func statBox(value: String, label: String, textColor: Color, background: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 17, weight: .heavy))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(.system(size: 11))
        }
        .foregroundStyle(textColor)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(background, in: RoundedRectangle(cornerRadius: 14))
    }

    /// Picture of the deal, or a light square with a fork and knife if there is none.
    @ViewBuilder
    private func itemPicture(for dealId: String) -> some View {
        if let urlString = deals[dealId]?.photoURL, let url = URL(string: urlString) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.brandLight
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.brandLight)
                .frame(width: 48, height: 48)
                .overlay(Image(systemName: "fork.knife").foregroundStyle(Color.brand))
        }
    }

    /// The three items sold the most.
    private var bestSellersCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("BEST SELLERS")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.muted)
                .padding(.bottom, 6)

            if bestSellers.isEmpty {
                Text("No completed orders in this period yet.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.muted)
                    .padding(.vertical, 8)
            }

            ForEach(Array(bestSellers.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 12) {
                    itemPicture(for: item.dealId)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.ink)
                        Text("\(item.sold) sold")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.muted)
                    }
                    Spacer()
                    Text(qar(item.sales))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.ink)
                }
                .padding(.vertical, 10)

                if index < bestSellers.count - 1 {
                    Divider()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18))
    }
}
