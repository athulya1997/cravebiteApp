import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/admin_analytics_tab.dart';
import 'widgets/admin_coupons_tab.dart';
import 'widgets/admin_menu_tab.dart';
import 'widgets/admin_orders_tab.dart';
import 'widgets/admin_people_tab.dart';
import 'widgets/admin_restaurants_tab.dart';

/// Complete Admin Dashboard covering analytics, restaurants, categories,
/// food items & prices, orders, delivery partners, customers, coupons & offers.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppColors.primaryOrange,
            labelColor: AppColors.primaryOrange,
            tabs: [
              Tab(icon: Icon(Icons.analytics_outlined), text: 'Analytics'),
              Tab(icon: Icon(Icons.storefront_outlined), text: 'Restaurants'),
              Tab(icon: Icon(Icons.restaurant_menu_outlined), text: 'Menu & Prices'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Orders'),
              Tab(icon: Icon(Icons.local_offer_outlined), text: 'Coupons & Offers'),
              Tab(icon: Icon(Icons.people_outline_rounded), text: 'People & Riders'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AdminAnalyticsTab(),
            AdminRestaurantsTab(),
            AdminMenuTab(),
            AdminOrdersTab(),
            AdminCouponsTab(),
            AdminPeopleTab(),
          ],
        ),
      ),
    );
  }
}
