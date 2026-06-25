# 🍕 Pizza Drive — Flutter Food Delivery App

A complete, production-ready Flutter food delivery app with Firebase backend, dark theme, and full admin panel.

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point, Firebase init, GetX bindings
├── firebase_options.dart              # ⚠️  Replace with your real config
│
├── core/
│   ├── theme/app_theme.dart           # AppColors + AppTheme (dark)
│   └── routes/app_routes.dart         # All named routes (17 routes)
│
├── models/
│   └── models.dart                    # UserModel, FoodItemModel, CartItemModel,
│                                      # OrderModel, AddressModel, CategoryModel
│
├── features/
│   ├── splash/splash_screen.dart      # Animated 3-stage splash
│   ├── auth/
│   │   ├── auth_controller.dart       # Firebase Auth (email + phone OTP)
│   │   ├── login_screen.dart          # Email/Phone toggle login
│   │   ├── register_screen.dart       # Full registration form
│   │   └── otp_screen.dart            # 6-box OTP with auto-verify
│   ├── home/
│   │   └── home_screen.dart           # Banners, categories, featured, full menu
│   ├── menu/
│   │   ├── menu_screen.dart           # Grid menu with search + sort + filter
│   │   └── item_detail_screen.dart    # Hero, size selector, qty, add to cart
│   ├── cart/
│   │   ├── cart_controller.dart       # GetX cart: add/remove/promo codes
│   │   └── cart_screen.dart           # Cart items, promo, summary, checkout
│   ├── payment/
│   │   ├── payment_screen.dart        # COD / Card / JazzCash / EasyPaisa
│   │   └── order_success_screen.dart  # Celebration + delivery timeline
│   ├── orders/
│   │   ├── orders_screen.dart         # Order history (realtime)
│   │   └── order_tracking_screen.dart # Live status tracker + rider card
│   ├── profile/
│   │   ├── profile_screen.dart        # Stats, menu groups, admin shortcut
│   │   └── edit_profile_screen.dart   # Name, phone, photo edit
│   └── admin/
│       ├── admin_dashboard_screen.dart # Stats, quick actions, recent orders
│       ├── manage_orders_screen.dart   # Realtime order management + status update
│       └── manage_menu_screen.dart     # Full CRUD for menu items
│
└── widgets/
    ├── pd_button.dart                 # Reusable button with loading state
    ├── pd_text_field.dart             # Reusable labeled text field
    ├── food_item_card.dart            # Horizontal scroll featured card
    └── pd_bottom_nav.dart             # Bottom nav with cart badge
```

---

## 🚀 Setup Instructions

### 1. Clone & Install Dependencies
```bash
git clone <your-repo>
cd pizza_drive
flutter pub get
```

### 2. Firebase Setup (Required)
```bash
# Install tools
dart pub global activate flutterfire_cli
npm install -g firebase-tools

# Login and configure
firebase login
flutterfire configure
```
This generates `lib/firebase_options.dart` — **replace the placeholder file**.

Update `lib/main.dart` to use options:
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 3. Firebase Console Setup
Enable in Firebase Console:
- **Authentication** → Email/Password + Phone
- **Cloud Firestore** → Create database (start in test mode)
- **Storage** (optional, for image uploads)

Deploy security rules:
```bash
firebase deploy --only firestore:rules
```

### 4. Android Setup
In `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
```

### 5. Add Assets
Create these folders and add placeholder files:
```
assets/
├── images/     (banner images, logos)
├── animations/ (lottie JSON files)
├── icons/      (custom icons)
└── fonts/      (Poppins .ttf files — download from Google Fonts)
```

Download Poppins from: https://fonts.google.com/specimen/Poppins
Required weights: Regular (400), Medium (500), SemiBold (600), Bold (700)

### 6. Run the App
```bash
flutter run
```

---

## 🔑 Admin Access

To make a user admin, update their Firestore document:
```
/users/{uid} → isAdmin: true
```

Or use the prefilled admin login on the login screen:
- Email: `admin@pizzadrive.pk`
- Password: `admin123`
*(Create this account first via register, then set isAdmin: true in Firestore)*

---

## 🎁 Promo Codes

| Code       | Discount  |
|------------|-----------|
| PIZZA10    | Rs. 10    |
| WELCOME20  | Rs. 20    |
| DRIVE50    | Rs. 50    |
| DESI15     | Rs. 15    |

---

## 🗂️ Firestore Collections

| Collection | Fields |
|------------|--------|
| `/users/{uid}` | name, email, phone, photoUrl, isAdmin, favourites[], addresses[], totalOrders, walletBalance |
| `/menu/{itemId}` | name, description, price, discountedPrice, emoji, category, isAvailable, isFeatured, rating |
| `/orders/{orderId}` | userId, userName, items[], subtotal, deliveryFee, discount, totalPrice, status, paymentMethod, deliveryAddress |
| `/deals/{dealId}` | title, subtitle, promoCode, discountPercent, validUntil, isActive |

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x |
| State Management | GetX |
| Backend | Firebase (Auth, Firestore, Storage, FCM) |
| UI Theme | Custom Dark Theme (Material 3) |
| Animations | Flutter Animate, custom AnimationControllers |
| Maps | Google Maps Flutter |
| Local Notifications | flutter_local_notifications |
| Image Picker | image_picker |
| Toast | fluttertoast |

---

## 📱 Screens (17 Routes)

1. `/splash` — Animated splash with progress bar
2. `/login` — Email/Phone toggle login
3. `/register` — Full sign-up form
4. `/otp` — 6-digit OTP verification
5. `/home` — Main home with banners, categories, menu
6. `/menu` — Grid view with search/sort/filter
7. `/item-detail` — Item detail with size & qty selector
8. `/cart` — Cart with promo codes and order summary
9. `/payment` — 4 payment methods
10. `/order-success` — Celebration screen + delivery timeline
11. `/orders` — Order history (realtime)
12. `/order-tracking` — Live order status tracker
13. `/profile` — User profile with stats
14. `/edit-profile` — Edit name, phone, photo
15. `/admin-dashboard` — Stats, quick actions, recent orders
16. `/manage-menu` — Full menu CRUD
17. `/manage-orders` — Realtime order management
