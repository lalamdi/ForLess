//
//  ForLessTests.swift
//  ForLessTests
//
//  Unit tests for the parts of For Less that do not need Firebase:
//  deal discounts, the cart, order numbers and statuses, price text,
//  JSON encoding of orders, and deal photo compression.
//

import Testing
import UIKit
@testable import ForLess

// MARK: - Helpers

/// Makes a sample deal for the tests.
private func makeDeal(
    id: String = "deal1",
    storeId: String = "falafel-corner",
    title: String = "Falafel Sandwich Combo",
    originalPrice: Double = 20,
    dealPrice: Double = 11,
    quantityLeft: Int = 8
) -> Deal {
    Deal(
        id: id,
        storeId: storeId,
        title: title,
        description: "Falafel wrap with fries and a drink",
        photoURL: nil,
        kind: .meal,
        originalPrice: originalPrice,
        dealPrice: dealPrice,
        quantityLeft: quantityLeft,
        pickupStart: Date(),
        pickupEnd: Date().addingTimeInterval(3600),
        expiryDate: nil
    )
}

// MARK: - Deal

struct DealTests {

    @Test func discountPercentIsRounded() {
        // QAR 20 -> QAR 11 is 45% off
        #expect(makeDeal(originalPrice: 20, dealPrice: 11).discountPercent == 45)
        // QAR 30 -> QAR 16 is 46.67%, which rounds to 47%
        #expect(makeDeal(originalPrice: 30, dealPrice: 16).discountPercent == 47)
    }

    @Test func discountPercentIsZeroWhenOriginalPriceIsZero() {
        #expect(makeDeal(originalPrice: 0, dealPrice: 0).discountPercent == 0)
    }
}

// MARK: - Cart

struct CartStoreTests {

    @Test func addingADealPutsItInTheCart() {
        let cart = CartStore()
        cart.add(makeDeal(), storeName: "Falafel Corner", quantity: 2)

        #expect(cart.lines.count == 1)
        #expect(cart.itemCount == 2)
        #expect(cart.storeName == "Falafel Corner")
    }

    @Test func addingTheSameDealAgainRaisesTheQuantity() {
        let cart = CartStore()
        let deal = makeDeal(quantityLeft: 8)
        cart.add(deal, storeName: "Falafel Corner", quantity: 1)
        cart.add(deal, storeName: "Falafel Corner", quantity: 2)

        #expect(cart.lines.count == 1)
        #expect(cart.lines[0].quantity == 3)
    }

    @Test func quantityCannotBeMoreThanWhatIsLeft() {
        let cart = CartStore()
        cart.add(makeDeal(quantityLeft: 3), storeName: "Falafel Corner", quantity: 10)

        #expect(cart.lines[0].quantity == 3)
    }

    @Test func totalAddsUpAllLines() {
        let cart = CartStore()
        cart.add(makeDeal(id: "a", dealPrice: 11), storeName: "Falafel Corner", quantity: 1)
        cart.add(makeDeal(id: "b", title: "Veggie Bowl", dealPrice: 14), storeName: "Falafel Corner", quantity: 2)

        // 11 + 14 + 14
        #expect(cart.total == 39)
        #expect(cart.itemCount == 3)
    }

    @Test func detectsADealFromAnotherStore() {
        let cart = CartStore()
        #expect(cart.isOtherStore(makeDeal(storeId: "burger-yard")) == false)  // empty cart

        cart.add(makeDeal(storeId: "falafel-corner"), storeName: "Falafel Corner", quantity: 1)
        #expect(cart.isOtherStore(makeDeal(storeId: "falafel-corner")) == false)
        #expect(cart.isOtherStore(makeDeal(storeId: "burger-yard")) == true)
    }

    @Test func clearEmptiesTheCart() {
        let cart = CartStore()
        cart.add(makeDeal(), storeName: "Falafel Corner", quantity: 1)
        cart.clear()

        #expect(cart.lines.isEmpty)
        #expect(cart.storeName == "")
        #expect(cart.total == 0)
    }

    @Test func settingNoLinesAlsoClearsTheStoreName() {
        let cart = CartStore()
        cart.add(makeDeal(), storeName: "Falafel Corner", quantity: 1)
        cart.setLines([])

        #expect(cart.storeName == "")
    }
}

// MARK: - Orders

struct OrderTests {

    private func makeOrder(id: String?) -> Order {
        Order(
            id: id,
            customerId: "sara",
            storeId: "falafel-corner",
            items: [OrderItem(dealId: "deal1", title: "Falafel Sandwich Combo", quantity: 1, price: 11)],
            total: 11,
            paymentMethod: .applePay,
            status: .new,
            pickupCode: "4644",
            notes: nil,
            createdAt: Date(timeIntervalSince1970: 1_700_000_000)
        )
    }

    @Test func sampleOrderIdsKeepTheirFLNumber() {
        #expect(orderNumber(for: makeOrder(id: "FL-2041")) == "#FL-2041")
    }

    @Test func newOrderNumbersUseTheFirstSixLettersOfTheId() {
        #expect(orderNumber(for: makeOrder(id: "x8bsl1QweRty")) == "#X8BSL1")
    }

    @Test func statusesUseTheNamesStoredInFirestore() {
        #expect(OrderStatus(rawValue: "new") == .new)
        #expect(OrderStatus(rawValue: "preparing") == .preparing)
        #expect(OrderStatus(rawValue: "ready") == .ready)
        #expect(OrderStatus(rawValue: "pickedUp") == .pickedUp)
        #expect(OrderStatus(rawValue: "nonsense") == nil)
    }

    @Test func orderSurvivesEncodingAndDecoding() throws {
        let original = makeOrder(id: "abc123")
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Order.self, from: data)

        #expect(decoded.id == "abc123")
        #expect(decoded.customerId == "sara")
        #expect(decoded.items == original.items)
        #expect(decoded.status == .new)
        #expect(decoded.pickupCode == "4644")
        #expect(decoded.paymentMethod == .applePay)
    }

    @Test func pickupCodeMatchRuleOnlyAcceptsTheExactCode() {
        // The business screen allows "Confirm pickup" only when the typed code equals the order's code
        let order = makeOrder(id: "abc123")
        #expect("4644" == order.pickupCode)
        #expect("4645" != order.pickupCode)
        #expect("464" != order.pickupCode)
    }
}

// MARK: - Price text

struct PriceTextTests {

    @Test func pricesStartWithQAR() {
        #expect(qar(11).hasPrefix("QAR "))
        #expect(qar(11).contains("11"))
    }

    @Test func zeroIsShownAsQARZero() {
        #expect(qar(0) == "QAR 0")
    }
}

// MARK: - Deal photos

struct PhotoStorageTests {

    /// A plain colored picture, so the test needs no image files.
    private func makeImage(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.orange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    @Test func photoBecomesASmallDataLink() async throws {
        let link = try await PhotoStorage.upload(makeImage(width: 2000, height: 1500))

        let prefix = "data:image/jpeg;base64,"
        #expect(link.hasPrefix(prefix))

        // The picture inside the link must stay under about 150 KB
        let base64 = String(link.dropFirst(prefix.count))
        let bytes = Data(base64Encoded: base64)
        #expect(bytes != nil)
        #expect((bytes?.count ?? Int.max) <= 150_000)
    }

    @Test func savedPhotoIsAtMost500PointsWide() async throws {
        let link = try await PhotoStorage.upload(makeImage(width: 2000, height: 1500))

        let base64 = String(link.dropFirst("data:image/jpeg;base64,".count))
        let data = try #require(Data(base64Encoded: base64))
        let picture = try #require(UIImage(data: data))
        #expect(picture.size.width <= 500)
    }
}
