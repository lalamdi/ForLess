# 🥙 For Less

*A marketplace where restaurants and stores sell surplus food at a discount, and students pick it up nearby.*

---

## 📌 Overview

For Less is an iPhone app where restaurants and stores sell unsold food (meals and groceries) at a discount, and nearby customers order it and collect it with a pickup code. It is one app with two sides: a **customer** side for finding and ordering deals, and a **business** side for posting deals and handling orders. It is built with **Swift and SwiftUI** and uses **Firebase Authentication** (email sign-up with verification) and **Cloud Firestore** (users, stores, deals and orders). A **Google Places** service for restaurant info is also included.

This app was built as part of **CMU 67-443: Mobile Application Development** (Team 6) and emphasizes thoughtful mobile design, maintainable architecture, and Firebase-backed features.

**Team members:** Leen Almeadadi, Hadeel Alammari, Lama Alamadi

---

## 💡 Ideation

### 1. Is there an identifiable need for this app?
Yes. Food waste is a large problem: UNEP estimates about 1.05 billion tons of food are wasted worldwide in a year. A study of one university campus in Qatar (Abdelaal et al., 2019) found about 80 tons wasted per year, and named overproduction as the main cause. Research on the Gulf mostly looks at recycling waste, not preventing it (El Bilali & Ben Hassen, 2020). In our own small survey of students and workers (9 respondents), all 9 said they look for food discounts and 8 said they would use an app for cheaper food. Existing options are either general delivery apps with no focus on surplus, or nothing at all.

### 2. Has the team built an app that meets that need?
Yes. Businesses post unsold food with a discounted price, quantity and pickup window. Customers browse nearby deals, order, follow the order status, and collect with a pickup code. The business confirms the pickup by entering that code, so the food is only handed over to the right person.

### 3. How much value do you believe this app provides its target audience?
For students, it means cheaper meals and groceries close to campus. For businesses, it means selling food that would have been thrown away, and a sales page that shows what they earned and saved. We tested with 10 users and 3 expert reviewers: 3 of 4 recorded tasks were completed without help, and the average ease rating was 4.67 out of 5. The limits are that our test group was small, and that most stores in the app are sample data rather than real partners.

### 4. Are there opportunities for growth or further development? (Future Implementations)
- Sign up and test with more real restaurants and stores
- Real payments (payment options are shown in the app, but no payment is processed yet)
- Push notifications for new deals and order updates (pickup and expiry reminders already work as local notifications, but push notifications from a server are not built yet)
- Link every store to its Google Place (the Google Places service is built, but our sample stores are not linked to it yet)
- Sign up with an SMS phone number (we did not build this because it needs a paid Firebase plan, so we used email and password with email verification instead)
- Android version, and support for more cities

---

## ✨ Feature Highlights (Design)

### Feature 1: Browse nearby deals
- **What it does:** The customer home screen shows restaurants and deals near the user's saved pickup location. Users can filter by category, switch between Restaurants and Groceries, and search by name or dish.
- **Design rationale:** Students look for food quickly, so the deals and the discount are visible straight away, with category chips for quick filtering.

![Home](Images/home.png)

### Feature 2: Store page and deal details
- **What it does:** Each store has a page with its rating, location and available deals. A deal page shows the original and discounted price, pickup window, how many are left, and a quantity picker. Customers can save favorite deals and stores.
- **Design rationale:** Everything needed to decide (price, time, availability) is on one screen. Deals disappear automatically once they sell out or expire, so customers never order food that is gone.

![Store](Images/store.png)

### Feature 3: Cart, checkout and pickup code
- **What it does:** A cart with the deal photos, a payment method choice (Apple Pay, card, or pay at pickup), optional notes for the restaurant, and a summary of how much money and food the customer saved. After ordering, the customer gets a 4-digit pickup code.
- **Design rationale:** Ordering takes only a few taps. The "you saved" message reminds users of the benefit.

### Feature 4: Live order tracking
- **What it does:** The customer sees the order move through Order placed → Preparing → Ready for pickup → Picked up. The screen listens to the order in Firestore, so it changes as soon as the business updates the status. A thank-you screen appears after pickup.
- **Design rationale:** Customers know when to leave and what to show at the store, without calling anyone. This was one of the changes we made after user testing (people expected to land on order tracking after ordering).

| Preparing | Ready for pickup | Picked up |
|---|---|---|
| ![Preparing](Images/tracking_preparing.png) | ![Ready](Images/tracking_ready.png) | ![Picked up](Images/tracking_pickedup.png) |

### Feature 5: Business orders and pickup confirmation
- **What it does:** The business sees new orders on a dashboard and in an Orders tab (filters: All, New, Preparing, Ready). It opens an order, accepts it, marks it ready, and then types the customer's 4-digit code to confirm pickup. The app checks the code against the order before it allows "Confirm pickup".
- **Design rationale:** The order moves forward one step at a time (New → Preparing → Ready → Picked up), so a store cannot skip a step by mistake. Checking the code prevents handing the food to the wrong person.

| Orders | Order in progress | Pickup code check |
|---|---|---|
| ![Orders](Images/business_orders.png) | ![Preparing](Images/business_order_preparing.png) | ![Code](Images/business_pickup_code.png) |

### Feature 6: Add a surplus deal
- **What it does:** The business posts a deal as a meal or a grocery item, with a photo (camera or library), name, description, original and deal price, quantity and pickup window. Grocery items also have an expiry date. For meals, the business picks which meal the surplus is left over from (Breakfast, Lunch or Dinner), and the pickup window is filled in with a usual time. A food-safety limit keeps a meal's pickup window to at most 4 hours. Tapping an earlier photo reuses it, so the same picture does not need to be taken again. On the dashboard, the "…" menu next to a live deal lets the business add or remove one portion or end the deal early.
- **Design rationale:** Posting should take less than a minute during a busy day. This follows what the expert reviewers asked for: deal photos and expiry information. The 4-hour limit follows the common food-safety guideline for ready-to-eat food.

![Add deal](Images/adddeal.png)

![Manage a deal](Images/manage_deal.png)

### Feature 7: Sales and analytics
- **What it does:** The business profile has a sales page with totals for the last 7 days, the last 30 days and all time, a chart, the average order value, meals saved and best-selling items. A "Surplus by meal" card shows, for breakfast, lunch, dinner and groceries, how much sold and how much was left unsold, and gives a tip. A Customers card shows unique and returning customers and how many orders were completed. A "Your impact" card shows food rescued, CO₂e avoided and the money customers saved (food and CO₂e are estimates, and the screen says so).
- **Design rationale:** Experts told us stores want to see what surplus selling earns them. The surplus card shows which meal is left over most often, so a store can post it earlier or with a bigger discount. The impact card connects the numbers to the waste goal (UN SDG 12.3).

![Sales](Images/sales.png)

![Customers and impact](Images/sales_impact.png)

### Feature 8: Accounts, verification and profile
- **What it does:** Customers and businesses sign up with an email and password, and the app sends a verification email. The account is only opened after the link is tapped. Users can edit their profile, manage saved locations, and see their order history, favorites and a summary of money saved and meals rescued.
- **Design rationale:** Email verification keeps accounts real. Choosing "Customer" or "Business" at sign-in keeps the two sides separate.

![Verify email](Images/verify_email.png)

### Feature 9: Reminders and directions
- **What it does:** When a customer places an order, the app schedules a "Pickup soon" reminder 15 minutes before the pickup window starts. For grocery items it also schedules a reminder at 9:00 am the day before they expire (this can be switched off in Profile → Notifications). The reminders are cancelled when the order is picked up or cancelled. The order tracking screen has a "Get directions" button that opens Google Maps with the route to the store (for example, from the CMU Qatar campus to Za'atar W Zeit in Education City). In My Orders, each order shows the store name and date first, followed by its items.
- **Design rationale:** A reminder helps the customer collect the food in time, so it does not go to waste. Directions save the customer from searching for the store. These are local notifications, so no server is needed. Push notifications for new deals and order updates are still future work.

| Get directions | Route in Google Maps (CMU Qatar to Za'atar W Zeit) | My Orders |
|---|---|---|
| ![Get directions](Images/tracking_directions.png) | ![Google Maps](Images/directions_map.png) | ![My Orders](Images/orders_list.png) |

---

## 🔧 Technical

### Project Structure

The project follows an **MVVM-style** structure: models describe the data, view models talk to Firebase and hold the state, and SwiftUI views display it. This keeps Firebase code out of the screens.

```
ForLess/
├── ForLess/
│   ├── App/              # ForLessApp (entry point), AppDelegate (starts Firebase), RootView (first screen)
│   ├── Theme/            # Colors, fonts and shared styles
│   ├── Models/           # User, Store, Deal, Order (with their enums)
│   ├── ViewModels/       # AuthManager, DataStore, BusinessDataStore, BusinessOrdersViewModel,
│   │                     # CartStore, LocationManager, GooglePlacesViewModel
│   ├── Services/         # GooglePlacesService (Google Places API), PhotoStorage (photo compression),
│   │                     # NotificationManager (local pickup and expiry reminders)
│   ├── Views/
│   │   ├── Auth/         # Sign in, create account, splash
│   │   ├── Customer/     # CustomerTabView, plus:
│   │   │   ├── Home/       # Home, store page, deal details, favorites
│   │   │   ├── Location/   # Pickup location popup, add address, saved locations
│   │   │   ├── Orders/     # Checkout, orders list, order tracking, thank-you
│   │   │   └── Profile/    # Profile, edit profile, settings screens
│   │   ├── Business/     # Dashboard, orders, order details, add deal, profile, sales and analytics
│   │   ├── Shared/       # CachedAsyncImage, CameraPicker
│   │   └── Debug/        # ContentView and the Google Places demo screen (not part of the main flow)
│   ├── Assets.xcassets/
│   ├── Info.plist
│   └── GoogleService-Info.plist
├── ForLessTests/         # Unit tests (Swift Testing)
├── ForLessUITests/       # UI tests (XCUITest)
├── ForLess.xcodeproj
└── README.md
```

**Data flow:** View → View model (`AuthManager`, `DataStore`, `BusinessOrdersViewModel`) → Firebase → back to the view through `@Published` properties. `RootView` decides the first screen: splash, then sign-in, then the customer tabs (Home, Orders, Profile) or the business tabs (Dashboard, Orders, Add deal, Profile), depending on the user's role.

### Firebase & API

| Service | Purpose |
|---|---|
| Firebase Authentication | Email and password sign-up, email verification, log in, log out |
| Cloud Firestore | Stores users, stores, deals and orders; the tracking screen listens to the order document for live status updates |
| Google Places API (New) | `searchNearby` and photo lookup for real restaurant info (ratings, photos, address). Included as a service and a demo screen; the sample stores are not linked to it yet |
| CoreLocation | Finds the user's position for nearby deals |

Firebase Storage is **not** used. Deal photos are resized and compressed (at most about 150 KB) and saved as a `data:` link in the deal's `photoURL`, so a Firestore document stays under its 1 MB limit.

**Data model (collections):**
- `users/{uid}`: `name`, `email`, `phone`, `role` (`customer` or `business`), `savedLocations`, `foodPreferences`, `photoURL`
- `stores/{storeId}`: `name`, `type` (`restaurant` or `grocery`), `category`, `address`, `latitude`, `longitude`, `rating`, `photoURL`, `phone`, `googlePlaceId`, `ownerId` (the business user who owns the store)
- `deals/{dealId}`: `storeId`, `title`, `description`, `photoURL`, `kind` (`meal` or `grocery`), `originalPrice`, `dealPrice`, `quantityLeft`, `pickupStart`, `pickupEnd`, `expiryDate` (groceries)
- `orders/{orderId}`: `customerId`, `storeId`, `items`, `total`, `paymentMethod`, `status` (`new`, `preparing`, `ready`, `pickedUp`, `cancelled`), `pickupCode`, `notes`, `createdAt`

**Order status flow:** an order is created once in Firestore, and both sides read and update that same record: `new → preparing → ready → pickedUp`.

**Security rules:** Only signed-in users can read or write data. Each user can only edit their own profile (`users/{userId}`), but any signed-in user can read profiles, because businesses need to see customer names on orders. Stores, deals and orders can be read and written by any signed-in user. We kept this simple for the class project. A production version would restrict writes further, for example so that only a store's owner can change its deals, and only the order's customer and store can change that order.

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    match /stores/{storeId} {
      allow read, write: if request.auth != null;
    }
    match /deals/{dealId} {
      allow read, write: if request.auth != null;
    }
    match /orders/{orderId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### Design Decisions

- **One Firestore order record for both sides.** A customer and a business must always agree on an order's status, so the order is saved once and both apps read and update it, instead of keeping two copies in sync.
- **A store is linked to its business account by `ownerId`.** The business screens look up the store whose `ownerId` matches the signed-in user, so each business sees only its own orders and deals.
- **Photos stored in Firestore, not Firebase Storage.** We shrink each photo and save it as a text link in the deal. This kept the setup simpler for a class project, with the trade-off that photos must stay small.
- **Pickup code check.** The business has to enter the customer's 4-digit code before an order can be marked picked up. We chose this over a simple "Picked up" button so food is not given to the wrong person.
- **Deals hide only when they sell out or expire.** The pickup window does not hide a deal, so a customer can still see what a store offers outside pickup hours.
- **Favorites are saved on the device** (`AppStorage`), not in Firestore, to keep them quick and private. The trade-off is that they do not follow the user to a new phone.
- **Light mode only.** The design uses light colors, so the app is set to light mode.

---

## 🧪 Testing

### Before running the tests
The unit tests in `ForLessTests` do not use Firebase, so they run without logging in or an internet connection. To try the app itself (the manual checklist below), log in with one of the test accounts in "Getting Started", because Firebase only allows signed-in users to read and write.

### To run the tests
1. Open the project in Xcode.
2. In the top menu bar, choose **Product → Test** (or press `⌘U`).
3. View the results in the Test Navigator.

![Test results](Images/test_view.png)

The unit tests cover the logic that does not need Firebase: deal discount percentages, the cart (adding, quantity limits, totals, one store at a time), order numbers, order statuses and the pickup-code rule, JSON encoding of orders, price text, and deal photo compression.

### To see coverage
Open the **Report Navigator**, select the latest test run, and click the **Coverage** tab.

![Coverage report](Images/test_cov.png)

Xcode also shows a total of **12%** next to "Coverage" in the Report Navigator. That total includes the Firebase packages (`FirebaseAuth`, `FirebaseCore` and others) as well as our own code, so it is not the same as the app's own **10.5%** below.

![Coverage total in the Report Navigator](Images/test_cov_total.png)

### If the tests do not run
1. Go to **Product → Scheme → Edit Scheme**, select **Test** on the left, and make sure the test plan **ForLess (Autocreated)** is listed with 2 test targets, as shown below.

   ![Scheme settings](Images/scheme.png)

2. Click the arrow next to the test plan to open it, and make sure `ForLessTests` and its tests are ticked (all 21 tests should be included). If not, click **Choose Targets…** (top right) and select `ForLessTests`.

   ![Target setup](Images/target.png)

3. Code coverage is turned on in the test plan: **Configurations → Shared Settings → Code Coverage → On**.
4. If Xcode says the iOS version is not available, set the deployment target of the `ForLessTests` target to match the app (iOS 18.6) or choose a simulator that is new enough.

### Test Coverage Explanation (IMPORTANT)

Screenshots of the test run and coverage on our machine:

![Tests run](Images/test_ran.png)
![Coverage 1](Images/test_cov1.png)
![Coverage 2](Images/test_cov2.png)

Overall, the app has **10.5%** line coverage (`ForLess.app`). The files with logic that does not depend on Firebase are well covered: `PhotoStorage.swift` 88.9% and `CachedAsyncImage.swift` 95.1%. `Deal.swift` shows 26.7%, because the Sprint 6 meal-period code added to it is not covered by the unit tests yet. `CartStore.swift` shows 33.3%, because the file also contains the cart bar screen (`CartBar`), which the unit tests do not draw. Some screens that open when the app launches are also covered by the UI launch test (for example `HomeView` 79.3%, `RootView` 88.9%, `CustomerTabView` 94.7%, `SplashView` 100%). The overall number is low because most of the code is SwiftUI screens and Firebase code. Most files with low or no coverage have these reasons:

1. **Most SwiftUI screens (for example `AddDealView`, `CheckoutView`, `OrderTrackingView`, `SignInView`):** These are screens, so we checked them by hand with the checklist below and with think-aloud sessions with users, instead of unit tests.
2. **AuthManager and DataStore:** These call Firebase Authentication and Firestore directly (sign-up, sign-in, loading and saving users, stores, deals and orders). They mostly wrap built-in Firebase functions, so testing them would mostly be testing Firebase itself, and they need a real signed-in account and a network connection.
3. **BusinessOrdersViewModel and BusinessDataStore:** They load the store and orders from Firestore and change an order's status, so they depend on live Firestore data.
4. **Order tracking listener (OrderTrackingView):** It uses a Firestore snapshot listener that runs continuously and updates the screen. We tested it by hand, with a customer phone and a business phone, as in checklist steps 6 and 7.
5. **LocationManager:** It uses CoreLocation and needs the device's location permission.
6. **GooglePlacesService and GooglePlacesViewModel:** They call the Google Places API with a private key and a network connection, and are only used by the demo screen.
7. **Debug screens (`Views/Debug`):** A temporary home screen and a Google Places demo screen. They are not part of the main app flow.

The team tested as much as possible within these limits, and covered the rest with the manual checklist and user testing.

### Manual test checklist
Run these on the app with the test accounts in "Getting Started".

| # | Test | Expected result |
|---|---|---|
| 1 | Create a customer account, then tap the verification link in the email | Account opens only after the link is tapped |
| 2 | Log in with the wrong role (a business account on the Customer tab) | Error message, no access |
| 3 | Home: filter by category, switch to Groceries, search for "falafel" | The list matches |
| 4 | Open a deal, change the quantity, add two deals to the cart | Totals and savings are correct |
| 5 | Check out and place an order | An "Order placed" screen with a 4-digit code |
| 6 | Log in as the business, open the new order, tap Accept | Status changes to Preparing |
| 7 | On the customer's phone, watch the tracking screen | It changes to Preparing, then Ready, without a refresh |
| 8 | Business: enter a wrong pickup code | "Confirm pickup" is not allowed |
| 9 | Business: enter the right code and confirm | Order shows Picked up; the customer sees the thank-you screen |
| 10 | Business: add a deal with a photo | The deal shows on the customer's Home |
| 11 | Business: open Profile → Sales and analytics | Totals and best sellers appear |
| 12 | Order the last item of a deal | The deal no longer shows for other customers |

### User testing
We tested with 10 users and 3 expert reviewers. 3 of 4 recorded tasks were completed without help, with an average ease rating of 4.67/5. We changed the app after the feedback (order tracking, a cart, a fixed search, sales and analytics, deal photos and expiry info, more stores and deals), and then tested with 2 more users, who found no major issues.

---

## 🚀 Getting Started

### 1. Clone the repo
```bash
git clone https://github.com/lalamdi/ForLess.git
cd ForLess
```

### 2. Open the project
```bash
open ForLess.xcodeproj
```

- **Requirements:** Xcode 27.2, iOS 18.6 or later (set in the project)
- **Packages:** Firebase iOS SDK 13.1.1 or later (Auth, Firestore, Core). Xcode downloads it automatically through Swift Package Manager.
- **Configuration:** `GoogleService-Info.plist` is already included in the repo.
- **Google Places key (optional):** The key is kept out of the repo. To try the Google Places demo, create a file named `Secrets.xcconfig` next to `ForLess.xcodeproj` with one line: `GOOGLE_PLACES_API_KEY = your_key_here`. The rest of the app works without it.

### 3. Run the app and log in
The app was developed and tested on an iPhone, and the unit tests were run on the **iPhone 17 Pro Max** simulator (iOS 27.2.1). Use the test accounts below to try the main features.

| Role | Email | Password |
|---|---|---|
| Customer (Sara) | sara.cmuexample@gmail.com | Sara1234 |
| Business (Falafel Corner) | falafel@gmail.com | falafel123 |

On the sign-in screen, choose **Customer** or **Business** before logging in.

### 4. Explore the app!

> **Note:** The app is designed for light mode. Most stores and deals are sample data we created to test the full flow. Deals disappear when they sell out or expire, so older sample deals may be missing. A new business account is not linked to a store, so use the Falafel Corner account above to try the business side.

---

## 🧭 Notes on the Features of the App

The customer side has **3 tabs**: **Home**, **Orders** and **Profile**. The business side has **4 tabs**: **Dashboard**, **Orders**, **Add deal** and **Profile**.

- **Home (customer)**
  - Shows the pickup location, categories, restaurants and deals near the user.
  - Try it: tap a category chip, switch to Groceries, or search "falafel", then tap Falafel Corner.
- **Store and deal pages**
  - Tap a deal to see the price, pickup time and quantity. Tap the heart to save it as a favorite.
  - Try it: set the quantity, tap "Add to cart", then open the cart and tap Pay.
- **Orders (customer)**
  - Shows the active order with live tracking, and past orders marked "Picked up". Each order shows the store name and date, then its items.
  - Try it: place an order, then change its status from the business account and watch the status change here.
- **Profile (customer)**
  - Shows order history, favorites, saved locations, payment methods, notification settings, and a summary of money saved and meals rescued.
  - The Notifications screen has a working "Expiry reminders" switch. The other switches are saved on the phone, but no push notifications are sent for them yet.
  - Try it: tap "Favorites" to see saved deals and stores.
- **Dashboard (business)**
  - Shows today's overview (new orders, live deals, meals saved), new orders, and live deals.
  - Try it: tap a new order to open it, or tap "Add a surplus deal".
- **Orders (business)**
  - Lists orders with filters (All, New, Preparing, Ready).
  - Try it: open an order, tap "Accept & start preparing", then "Mark as ready for pickup", then enter the customer's 4-digit code (shown on the customer's tracking screen) and tap "Confirm pickup".
- **Add deal (business)**
  - Try it: choose Meal or Grocery item, add a photo (or tap an earlier photo to reuse it), pick Breakfast, Lunch or Dinner for a meal, fill in the details and tap "Publish deal".
- **Profile (business)**
  - Open "Sales & analytics" for the last 7 days, the last 30 days and all-time totals, surplus by meal, customers, impact and best sellers.

**Pull down to refresh** on the business screens. The customer's order tracking screen updates by itself, but the business lists reload when opened or pulled down.

---

## 📚 References

- Abdelaal, A. H., McKay, G., & Mackey, H. R. (2019). Food waste from a university campus in the Middle East: Drivers, composition, and resource recovery potential. *Waste Management, 98*, 14–20. https://doi.org/10.1016/j.wasman.2019.08.007
- El Bilali, H., & Ben Hassen, T. (2020). Food waste in the countries of the Gulf Cooperation Council: A systematic review. *Foods, 9*(4), 463. https://doi.org/10.3390/foods9040463
- United Nations Environment Programme. (2024). *Food Waste Index Report 2024*. UNEP.
