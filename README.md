# CraveBite — Modern Food Delivery Mobile Application

A production-ready Flutter & Dart food delivery mobile app inspired by Swiggy, Zomato, and Uber Eats, built with **Clean Architecture**, **Riverpod**, **Firebase**, **Google Maps**, and **Razorpay / Stripe** payment integration.

## Features
- **Splash & 4-Slide Onboarding**: Animated launch screen, interactive onboarding, skip/login/signup/guest browsing.
- **Authentication**: Email/Password, Phone + OTP verification, Google Sign-In, Forgot Password, and User Registration.
- **Home Discovery**: Location picker (GPS + saved addresses), Search bar, Promo banner carousel, Food categories, Special offers, Popular restaurants, Recommended dishes, Best-sellers.
- **Search & Discovery**: Live search across restaurants & dishes, recent searches, suggestions, cuisine chips, Veg/Offers filters, and sorting.
- **Storefront & Dish Customization**: Restaurant banner, open/closed status, ratings & reviews (with write review), Veg/Non-Veg filter, portion sizes, add-ons, special cooking notes, and restaurant conflict protection.
- **Cart, Coupons & Checkout**: Real-time cart updates, coupon system (`WELCOME50`, `FEAST20`, `FREEDEL`, `WEEKEND100`), full GST/delivery/packaging breakdown, saved & new addresses, delivery instructions.
- **Payments**: UPI, Razorpay SDK wrapper, Credit/Debit Card (Stripe), Cash on Delivery, plus Success & Failure/Retry screens.
- **Live Order Tracking**: 5-stage live status progression, Google Maps + vector route fallback, rider card, ETA, and call rider action.
- **Orders, Favorites & Profile**: Current/Previous orders, Reorder, Cancel (when permitted), Tax Invoice viewer, Favorites (Restaurants & Dishes), Referral & Rewards, Dark/Light Mode, Notification Center, Help & Support, Legal docs.
- **Admin Dashboard**: Analytics & Revenue KPIs, Restaurants & Categories management, Menu & Price editor, Live Order status & Rider assignment, Coupons & Offer banners, Customers & Delivery Partners.

## Firestore Collections Structure
- `users/{userId}` — Profile, `referralCode`, `rewardPoints`, `isAdmin`, `addresses[]`
- `categories/{categoryId}` — Cuisine metadata
- `restaurants/{restaurantId}` — Storefront, coordinates, ratings, delivery fee, `isOpen`
- `food_items/{itemId}` — Menu items linked via `restaurantId`, sizes, add-ons
- `orders/{orderId}` — Order items, pricing breakdown, `status`, `deliveryAddress`, `deliveryPartner`
- `payments/{paymentId}` — Payment method, `transactionId`, `amount`, `status`
- `reviews/{reviewId}` — `restaurantId`, `userId`, `rating`, `comment`
- `coupons/{couponId}` & `offers/{offerId}` — Promo codes and home banners

## Setup & Firebase Configuration (Optional)
Out of the box, CraveBite detects if Firebase credentials are present and runs seamlessly in persisted local/demo mode if not configured.
To connect your live Firebase project:
1. Place `google-services.json` into `android/app/google-services.json` (Gradle applies `com.google.gms.google-services` automatically when present).
2. Add your Google Maps API key in `android/app/src/main/AndroidManifest.xml` and `lib/core/constants/app_constants.dart`.
3. Add your Razorpay key in `lib/core/constants/app_constants.dart`.

## Build & Install Android Release APK
```bash
flutter clean
flutter pub get
flutter analyze
flutter build apk --release
```
Output APK:
`build/app/outputs/flutter-apk/app-release.apk`

Install on an Android phone via USB debugging:
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
Or transfer `app-release.apk` to your phone and tap it to install (allow "Install unknown apps" if prompted).
