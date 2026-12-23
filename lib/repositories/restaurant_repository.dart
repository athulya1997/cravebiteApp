import '../core/constants/app_constants.dart';
import '../core/services/firebase_service.dart';
import '../models/category_model.dart';
import '../models/coupon_model.dart';
import '../models/food_item_model.dart';
import '../models/offer_banner_model.dart';
import '../models/restaurant_model.dart';
import '../models/review_model.dart';
import 'seed_data.dart';

/// Repository for restaurants, categories, dishes, banners, coupons, and reviews.
class RestaurantRepository {
  Future<List<CategoryModel>> fetchCategories() async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        final snap = await db.collection(AppConstants.colCategories).get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => CategoryModel.fromJson(d.data())).toList();
        }
      } catch (_) {}
    }
    return List<CategoryModel>.from(SeedData.categories);
  }

  Future<List<RestaurantModel>> fetchRestaurants() async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        final snap = await db.collection(AppConstants.colRestaurants).get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => RestaurantModel.fromJson(d.data())).toList();
        }
      } catch (_) {}
    }
    return List<RestaurantModel>.from(SeedData.restaurants);
  }

  Future<List<FoodItemModel>> fetchFoodItems() async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        final snap = await db.collection(AppConstants.colFoodItems).get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => FoodItemModel.fromJson(d.data())).toList();
        }
      } catch (_) {}
    }
    return List<FoodItemModel>.from(SeedData.foodItems);
  }

  Future<List<OfferBannerModel>> fetchOfferBanners() async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        final snap = await db.collection(AppConstants.colOffers).get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => OfferBannerModel.fromJson(d.data())).toList();
        }
      } catch (_) {}
    }
    return List<OfferBannerModel>.from(SeedData.offerBanners);
  }

  Future<List<CouponModel>> fetchCoupons() async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        final snap = await db.collection(AppConstants.colCoupons).get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => CouponModel.fromJson(d.data())).toList();
        }
      } catch (_) {}
    }
    return List<CouponModel>.from(SeedData.coupons);
  }

  Future<List<ReviewModel>> fetchReviews(String restaurantId) async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        final snap = await db
            .collection(AppConstants.colReviews)
            .where('restaurantId', isEqualTo: restaurantId)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => ReviewModel.fromJson(d.data())).toList();
        }
      } catch (_) {}
    }
    return SeedData.reviews.where((r) => r.restaurantId == restaurantId).toList();
  }
}
