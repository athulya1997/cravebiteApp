import 'package:flutter/material.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/authentication/forgot_password_screen.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/authentication/otp_verification_screen.dart';
import '../../features/authentication/register_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/food_details/food_details_screen.dart';
import '../../features/home/main_shell.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/orders/invoice_screen.dart';
import '../../features/orders/order_details_screen.dart';
import '../../features/payments/payment_result_screen.dart';
import '../../features/payments/payment_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/help_support_screen.dart';
import '../../features/profile/legal_screen.dart';
import '../../features/profile/manage_addresses_screen.dart';
import '../../features/profile/notifications_screen.dart';
import '../../features/profile/payment_methods_screen.dart';
import '../../features/profile/referral_rewards_screen.dart';
import '../../features/restaurants/restaurant_details_screen.dart';
import '../../features/restaurants/restaurant_listing_screen.dart';
import '../../features/tracking/order_tracking_screen.dart';
import '../../models/address_model.dart';
import '../../repositories/seed_data.dart';

/// Named route table and argument router for CraveBite.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String forgotPassword = '/forgot-password';
  static const String main = '/main';
  static const String restaurantListing = '/restaurants';
  static const String restaurantDetails = '/restaurant-details';
  static const String foodDetails = '/food-details';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String payment = '/payment';
  static const String paymentResult = '/payment-result';
  static const String orderTracking = '/order-tracking';
  static const String orderDetails = '/order-details';
  static const String invoice = '/invoice';
  static const String editProfile = '/edit-profile';
  static const String manageAddresses = '/manage-addresses';
  static const String paymentMethods = '/payment-methods';
  static const String notifications = '/notifications';
  static const String referralRewards = '/referral-rewards';
  static const String helpSupport = '/help-support';
  static const String legal = '/legal';
  static const String adminDashboard = '/admin';
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashScreen());
      case AppRoutes.onboarding:
        return _page(const OnboardingScreen());
      case AppRoutes.login:
        return _page(const LoginScreen());
      case AppRoutes.register:
        return _page(const RegisterScreen());
      case AppRoutes.otp:
        final phone = settings.arguments as String? ?? '+91 98765 43210';
        return _page(OtpVerificationScreen(phoneNumber: phone));
      case AppRoutes.forgotPassword:
        return _page(const ForgotPasswordScreen());
      case AppRoutes.main:
        return _page(const MainShell());
      case AppRoutes.restaurantListing:
        final args = settings.arguments as Map<String, dynamic>?;
        return _page(
          RestaurantListingScreen(
            categoryFilter: args?['category'] as String?,
            offersOnly: args?['offersOnly'] as bool? ?? false,
            title: args?['title'] as String? ?? 'All Restaurants',
          ),
        );
      case AppRoutes.restaurantDetails:
        final id = settings.arguments as String? ?? SeedData.restaurants.first.id;
        return _page(RestaurantDetailsScreen(restaurantId: id));
      case AppRoutes.foodDetails:
        final id = settings.arguments as String? ?? SeedData.foodItems.first.id;
        return _page(FoodDetailsScreen(foodId: id));
      case AppRoutes.cart:
        return _page(const CartScreen());
      case AppRoutes.checkout:
        return _page(const CheckoutScreen());
      case AppRoutes.payment:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _page(
          PaymentScreen(
            address: args['address'] as AddressModel? ??
                SeedData.demoUser.addresses.first,
            instructions: args['instructions'] as String? ?? '',
            phone: args['phone'] as String? ?? SeedData.demoUser.phone,
            initialMethod: args['method'] as String? ?? 'UPI',
          ),
        );
      case AppRoutes.paymentResult:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _page(
          PaymentResultScreen(
            success: args['success'] as bool? ?? true,
            message: args['message'] as String? ?? '',
            transactionId: args['transactionId'] as String? ?? 'TXN',
            amount: (args['amount'] as num?)?.toDouble() ?? 0,
            orderId: args['orderId'] as String?,
            retryAddress: args['address'] as AddressModel?,
            retryInstructions: args['instructions'] as String?,
            retryPhone: args['phone'] as String?,
            retryMethod: args['method'] as String?,
          ),
        );
      case AppRoutes.orderTracking:
        final id = settings.arguments as String? ?? 'CB-9042';
        return _page(OrderTrackingScreen(orderId: id));
      case AppRoutes.orderDetails:
        final id = settings.arguments as String? ?? 'CB-9042';
        return _page(OrderDetailsScreen(orderId: id));
      case AppRoutes.invoice:
        final id = settings.arguments as String? ?? 'CB-9042';
        return _page(InvoiceScreen(orderId: id));
      case AppRoutes.editProfile:
        return _page(const EditProfileScreen());
      case AppRoutes.manageAddresses:
        return _page(const ManageAddressesScreen());
      case AppRoutes.paymentMethods:
        return _page(const PaymentMethodsScreen());
      case AppRoutes.notifications:
        return _page(const NotificationsScreen());
      case AppRoutes.referralRewards:
        return _page(const ReferralRewardsScreen());
      case AppRoutes.helpSupport:
        return _page(const HelpSupportScreen());
      case AppRoutes.legal:
        final type = settings.arguments as String? ?? 'privacy';
        return _page(LegalScreen(type: type));
      case AppRoutes.adminDashboard:
        return _page(const AdminDashboardScreen());
      default:
        return _page(const SplashScreen());
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child) =>
      MaterialPageRoute(builder: (_) => child);
}
