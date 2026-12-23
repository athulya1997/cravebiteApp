/// App-wide constants, keys, and Firestore collection names.
class AppConstants {
  AppConstants._();

  static const String appName = 'CraveBite';
  static const String appTagline = 'Fresh food, delivered fast.';
  static const String currencySymbol = '₹';
  static const double taxRate = 0.05; // 5% GST
  static const double packagingFee = 15.0;
  static const double freeDeliveryThreshold = 499.0;

  // SharedPreferences Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyOnboardingSeen = 'onboarding_seen';
  static const String keyUserJson = 'user_json';
  static const String keyCartJson = 'cart_json';
  static const String keyFavoritesJson = 'favorites_json';
  static const String keyOrdersJson = 'orders_json';
  static const String keyRecentSearches = 'recent_searches';
  static const String keySelectedAddressId = 'selected_address_id';
  static const String keyNotificationsEnabled = 'notifications_enabled';

  // Firestore Collections
  static const String colUsers = 'users';
  static const String colRestaurants = 'restaurants';
  static const String colCategories = 'categories';
  static const String colFoodItems = 'food_items';
  static const String colCarts = 'carts';
  static const String colOrders = 'orders';
  static const String colPayments = 'payments';
  static const String colReviews = 'reviews';
  static const String colAddresses = 'addresses';
  static const String colCoupons = 'coupons';
  static const String colOffers = 'offers';
  static const String colDeliveryPartners = 'delivery_partners';
  static const String colNotifications = 'notifications';

  // Gateway Keys (replace with real keys in production)
  static const String razorpayKeyId = 'rzp_test_CraveBiteDemoKey';
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
}
