//
//  AddDealView.swift
//  ForLess
//
//  Created by Leen Almeadadi on 06/11/2026.
//


//  "Add a surplus deal" screen
//  The business picks Meal or Grocery item, fills in the name, prices,
//  quantity and pickup time, and taps "Publish deal".
//  A photo of the item can be added (optional). It is uploaded when the deal is published.
//  The deal is saved in the "deals" collection for the business user's store.
//
 

import SwiftUI
import PhotosUI
 
struct AddDealView: View {
    @EnvironmentObject private var auth: AuthManager   // used for the user's ID
    @StateObject private var data = DataStore()
 
    @State private var store: Store?                   // the store this business user owns
    @State private var kind: DealKind = .meal          // Meal or Grocery item
    @State private var name = ""
    @State private var details = ""                    // short description
    @State private var originalPrice = ""
    @State private var dealPrice = ""
    @State private var quantity = 1
    @State private var pickupStart = AddDealView.today(hour: 17)   // 5:00 PM
    @State private var pickupEnd = AddDealView.today(hour: 19)     // 7:00 PM
    @State private var expiry = Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date()
    @State private var mealPeriod: MealPeriod = .lunch   // Sprint 6: which meal the surplus is from

    /// Sprint 6 food-safety limit: ready-to-eat food should not be kept out of
    /// temperature control (between 5°C and 60°C) for more than 4 hours in total
    /// (the "2-hour/4-hour" guideline). So a meal's pickup window can be at most 4 hours.
    static let maxMealWindowHours = 4.0
    @State private var errorMessage: String?
    @State private var showPublished = false

    // Photo of the item (optional)
    @State private var photo: UIImage?
    @State private var pickedItem: PhotosPickerItem?
    @State private var showPhotoMenu = false
    @State private var showLibrary = false
    @State private var showCamera = false
    @State private var isPublishing = false

    // Sprint 6: photos used in this store's earlier deals, so they can be reused
    @State private var previousPhotos: [String] = []
 
    // MARK: - Example text (changes with Meal / Grocery item)
 
    private var namePlaceholder: String {
        kind == .meal ? "e.g. Chicken Caesar Wrap" : "e.g. Greek Yogurt"
    }
 
    private var detailsPlaceholder: String {
        kind == .meal ? "e.g. Grilled chicken, romaine, parmesan" : "e.g. 4 × 150 g, plain"
    }
 
    private var originalPlaceholder: String {
        kind == .meal ? "32" : "19"
    }
 
    private var dealPlaceholder: String {
        kind == .meal ? "20" : "11"
    }
 
    // MARK: - Prices
 
    /// Original price typed by the business (nil if it is not a number).
    private var original: Double? {
        Double(originalPrice.replacingOccurrences(of: ",", with: "."))
    }
 
    /// Deal price typed by the business (nil if it is not a number).
    private var discounted: Double? {
        Double(dealPrice.replacingOccurrences(of: ",", with: "."))
    }
 
    /// Discount in percent, only when both prices are valid and the deal is cheaper.
    private var discountPercent: Int? {
        guard let originalValue = original, let dealValue = discounted,
              originalValue > 0, dealValue > 0, dealValue < originalValue else { return nil }
        return Int(((originalValue - dealValue) / originalValue * 100).rounded())
    }
 
    // MARK: - Screen
 
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Add a surplus deal")
                            .font(.system(size: 28, weight: .heavy))
                            .foregroundStyle(Color.ink)
                        Text("Posting for \(store?.name ?? "your store")")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.muted)
                    }
 
                    // Meal or Grocery item
                    Text("What are you selling?")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.ink)
                    kindPicker

                    photoSection
 
                    LabeledField(label: "Item name") {
                        TextField(namePlaceholder, text: $name)
                    }
 
                    LabeledField(label: "Short description") {
                        TextField(detailsPlaceholder, text: $details)
                    }
 
                    // Prices side by side
                    HStack(spacing: 12) {
                        LabeledField(label: "Original price") {
                            priceField(originalPlaceholder, text: $originalPrice)
                        }
                        LabeledField(label: "Deal price") {
                            priceField(dealPlaceholder, text: $dealPrice)
                        }
                    }
 
                    // Shows the discount once both prices are filled in
                    if let percent = discountPercent {
                        Label("Customers will see \(percent)% off", systemImage: "checkmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.brandDark)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.brandLight, in: RoundedRectangle(cornerRadius: 12))
                    }
 
                    quantityRow

                    // Sprint 6: which meal the surplus is left over from (meals only)
                    if kind == .meal {
                        mealPeriodPicker
                    }
 
                    // Pickup window (today)
                    Text("Pickup window (today)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.ink)
                    HStack(spacing: 12) {
                        LabeledField(label: "From") {
                            DatePicker("", selection: $pickupStart, displayedComponents: .hourAndMinute)
                                .labelsHidden()
                        }
                        LabeledField(label: "Until") {
                            DatePicker("", selection: $pickupEnd, displayedComponents: .hourAndMinute)
                                .labelsHidden()
                        }
                    }
 
                    // Sprint 6: food-safety note for meals
                    if kind == .meal {
                        Label("Leftover meals should be picked up within \(Int(Self.maxMealWindowHours)) hours. Ready-to-eat food kept between 5°C and 60°C for longer should be thrown away.", systemImage: "thermometer.medium")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.muted)
                    }

                    // Expiry date is only for groceries
                    if kind == .grocery {
                        LabeledField(label: "Expiry date (shown to customers)") {
                            DatePicker("", selection: $expiry, in: Date()..., displayedComponents: .date)
                                .labelsHidden()
                        }
                    }
 
                    if let errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.red)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)   // drag down to close the keyboard
            .hideKeyboardOnTap()                       // or tap outside
            // The error message goes away as soon as the form is changed
            .onChange(of: name + details + originalPrice + dealPrice) { _, _ in errorMessage = nil }
            .onChange(of: pickupStart) { _, _ in errorMessage = nil }
            .onChange(of: pickupEnd) { _, _ in errorMessage = nil }
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            // Publish button stays at the bottom of the screen
            .safeAreaInset(edge: .bottom) {
                Button(isPublishing ? "Publishing..." : "Publish deal") {
                    Task { await publish() }
                }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(store == nil || isPublishing)
                    .opacity(store == nil || isPublishing ? 0.5 : 1)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Color.appBackground)
            }
            .alert("Deal published", isPresented: $showPublished) {
                Button("OK") {}
            } message: {
                Text("Customers can now see it in the deals list.")
            }
            // Take a photo / Choose from your photos
            .confirmationDialog("Add a photo", isPresented: $showPhotoMenu) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Take a photo") { showCamera = true }
                }
                Button("Choose from your photos") { showLibrary = true }
                Button("Cancel", role: .cancel) {}
            }
            .photosPicker(isPresented: $showLibrary, selection: $pickedItem, matching: .images)
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { picture in photo = picture }
                    .ignoresSafeArea()
            }
            // Load the picture chosen from the library
            .onChange(of: pickedItem) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self),
                       let picture = UIImage(data: data) {
                        photo = picture
                    }
                }
            }
            .task { await loadStore() }
        }
    }
 
    // MARK: - Pieces of the screen
 
    /// Photo of the item: an empty box to add one, or the picture with Change and Remove.
    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text("Photo of the item")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.ink)
                Text("(optional)")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            }

            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                HStack(spacing: 10) {
                    photoButton("Change photo", color: Color.ink) {
                        showPhotoMenu = true
                    }
                    photoButton("Remove", color: Color(hex: 0xC0392B)) {
                        self.photo = nil
                        pickedItem = nil
                    }
                }
            } else {
                Button {
                    showPhotoMenu = true
                } label: {
                    VStack(spacing: 6) {
                        Circle()
                            .fill(Color.brand)
                            .frame(width: 48, height: 48)
                            .overlay(
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(Color.white)
                            )
                        Text("Add a photo")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Color.brandDark)
                        Text("Customers choose faster with a picture")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.brandDark)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 150)
                    .background(Color.brandLight, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(Color.brand.opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [6]))
                    )
                }
                .buttonStyle(.plain)
            }

            if !previousPhotos.isEmpty {
                previousPhotosRow
            }
        }
    }

    /// Sprint 6: earlier photos of this store. Tapping one uses it again,
    /// so the business doesn't have to take the same picture every time.
    private var previousPhotosRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Or reuse a previous photo")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.muted)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(previousPhotos, id: \.self) { link in
                        Button {
                            Task { photo = await Self.image(from: link) }
                        } label: {
                            Group {
                                if let url = URL(string: link) {
                                    CachedAsyncImage(url: url) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        Color.brandLight
                                    }
                                } else {
                                    Color.brandLight
                                }
                            }
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    /// Turns a saved photo link ("data:" or https) back into a picture.
    private static func image(from link: String) async -> UIImage? {
        if link.hasPrefix("data:"),
           let comma = link.firstIndex(of: ","),
           let bytes = Data(base64Encoded: String(link[link.index(after: comma)...])) {
            return UIImage(data: bytes)
        }
        guard let url = URL(string: link),
              let result = try? await URLSession.shared.data(from: url) else { return nil }
        return UIImage(data: result.0)
    }

    /// White button under the picture (Change photo / Remove).
    private func photoButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.line))
        }
        .buttonStyle(.plain)
    }

    /// Meal / Grocery item switch.
    private var kindPicker: some View {
        HStack(spacing: 4) {
            kindButton("Meal", icon: "fork.knife", value: .meal)
            kindButton("Grocery item", icon: "bag", value: .grocery)
        }
        .padding(4)
        .background(Color(hex: 0xEFE7E1), in: RoundedRectangle(cornerRadius: 14))
    }
 
    private func kindButton(_ title: String, icon: String, value: DealKind) -> some View {
        Button {
            kind = value
        } label: {
            Label(title, systemImage: icon)
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(kind == value ? Color.brandText : Color.muted)
                .background(kind == value ? Color.white : Color.clear, in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
 
    /// Sprint 6: Breakfast / Lunch / Dinner. Picking one fills in a usual pickup window for that meal.
    private var mealPeriodPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Left over from")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.ink)
            HStack(spacing: 4) {
                ForEach(MealPeriod.allCases, id: \.self) { option in
                    Button {
                        mealPeriod = option
                        let window = Self.usualWindow(for: option)
                        pickupStart = Self.today(hour: window.start.hour, minute: window.start.minute)
                        pickupEnd = Self.today(hour: window.end.hour, minute: window.end.minute)
                    } label: {
                        Text(option.title)
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .foregroundStyle(mealPeriod == option ? Color.brandText : Color.muted)
                            .background(mealPeriod == option ? Color.white : Color.clear,
                                        in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(Color(hex: 0xEFE7E1), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    /// A usual pickup window after each meal service (the business can still change it).
    private static func usualWindow(for period: MealPeriod) -> (start: (hour: Int, minute: Int), end: (hour: Int, minute: Int)) {
        switch period {
        case .breakfast: return ((11, 0), (13, 0))    // after breakfast service
        case .lunch:     return ((15, 30), (18, 30))  // after lunch service
        case .dinner:    return ((21, 30), (23, 30))  // after dinner service
        }
    }

    /// Price box with "QAR" in front.
    private func priceField(_ placeholder: String, text: Binding<String>) -> some View {
        HStack(spacing: 6) {
            Text("QAR").foregroundStyle(Color.brandText)
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
        }
    }
 
    /// Quantity with - and + buttons.
    private var quantityRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Quantity available")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.ink)
                Text("Boxes or portions")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.muted)
            }
            Spacer()
            HStack(spacing: 14) {
                stepButton("minus", enabled: quantity > 1) { quantity -= 1 }
                Text("\(quantity)")
                    .font(.system(size: 16, weight: .bold))
                    .frame(minWidth: 20)
                stepButton("plus", enabled: true) { quantity += 1 }
            }
        }
    }
 
    /// The - and + buttons of the quantity.
    private func stepButton(_ icon: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .frame(width: 34, height: 34)
                .background(icon == "plus" ? Color.brand : Color.white, in: RoundedRectangle(cornerRadius: 10))
                .foregroundStyle(icon == "plus" ? Color.white : Color.ink)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(icon == "plus" ? Color.clear : Color.line))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
    }
 
    // MARK: - Loading and saving
 
    /// Finds the store whose ownerId is this user's ID.
    private func loadStore() async {
        guard let uid = auth.uid else { return }
        store = try? await data.fetchStore(ownerId: uid)
        if store == nil {
            errorMessage = "No store is linked to this account yet. In Firestore, set the store's ownerId to your user ID."
        }
        await loadPreviousPhotos()
    }
 
    /// Photos from this store's earlier deals (newest first, no repeats, at most 12).
    private func loadPreviousPhotos() async {
        guard let storeId = store?.id,
              let deals = try? await data.fetchDeals(storeId: storeId) else { return }
        var seen = Set<String>()
        previousPhotos = deals
            .sorted { $0.pickupStart > $1.pickupStart }
            .compactMap { $0.photoURL }
            .filter { seen.insert($0).inserted }
            .prefix(12)
            .map { $0 }
    }

    /// Checks the form, then saves the deal in Firestore.
    private func publish() async {
        errorMessage = nil
 
        guard let storeId = store?.id else {
            errorMessage = "No store is linked to this account yet."
            return
        }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "Enter the item name."
            return
        }
        guard let originalValue = original, let dealValue = discounted,
              originalValue > 0, dealValue > 0 else {
            errorMessage = "Enter both prices as numbers."
            return
        }
        guard dealValue < originalValue else {
            errorMessage = "The deal price must be lower than the original price."
            return
        }
        let start = todayAt(pickupStart)
        let end = todayAt(pickupEnd)
        guard end > start else {
            errorMessage = "The pickup end time must be after the start time."
            return
        }
        // Sprint 6: food-safety limit for leftover meals
        if kind == .meal && end.timeIntervalSince(start) > Self.maxMealWindowHours * 3600 {
            errorMessage = "For food safety, a meal's pickup window can be at most \(Int(Self.maxMealWindowHours)) hours."
            return
        }
 
        // Groceries expire at the end of the chosen day
        let expiryDate: Date? = kind == .grocery
            ? Calendar.current.date(bySettingHour: 23, minute: 59, second: 0, of: expiry)
            : nil
 
        // Upload the photo first (if there is one)
        isPublishing = true
        defer { isPublishing = false }
        var photoURL: String?
        if let photo {
            do {
                photoURL = try await PhotoStorage.upload(photo)
            } catch {
                errorMessage = "Could not upload the photo. Please try again."
                return
            }
        }

        let newDeal = Deal(
            id: nil,
            storeId: storeId,
            title: trimmedName,
            description: details.trimmingCharacters(in: .whitespacesAndNewlines),
            photoURL: photoURL,
            kind: kind,
            originalPrice: originalValue,
            dealPrice: dealValue,
            quantityLeft: quantity,
            pickupStart: start,
            pickupEnd: end,
            expiryDate: expiryDate,
            mealPeriod: kind == .meal ? mealPeriod : nil,
            postedQuantity: quantity
        )
 
        do {
            _ = try data.createDeal(newDeal)
            showPublished = true
            if let photoURL, !previousPhotos.contains(photoURL) {
                previousPhotos.insert(photoURL, at: 0)
            }
            clearForm()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
 
    /// Empties the form after a deal is published.
    private func clearForm() {
        name = ""
        details = ""
        originalPrice = ""
        dealPrice = ""
        quantity = 1
        photo = nil
        pickedItem = nil
    }
 
    // MARK: - Dates
 
    /// Today at a given hour, e.g. today(hour: 17) is today at 5:00 PM.
    private static func today(hour: Int, minute: Int = 0) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
    }
 
    /// Takes only the hour and minute from a picked time and puts them on today's date.
    private func todayAt(_ time: Date) -> Date {
        let calendar = Calendar.current
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        return calendar.date(bySettingHour: parts.hour ?? 0, minute: parts.minute ?? 0, second: 0, of: Date()) ?? time
    }
}
