import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../models/coupon_model.dart';
import '../models/food_item_model.dart';
import '../models/offer_banner_model.dart';
import '../models/restaurant_model.dart';
import '../models/review_model.dart';
import '../repositories/restaurant_repository.dart';
import '../repositories/seed_data.dart';
import '../repositories/user_repository.dart';

final restaurantRepositoryProvider =
    Provider<RestaurantRepository>((ref) => RestaurantRepository());
final userRepositoryProvider =
    Provider<UserRepository>((ref) => UserRepository());

class CatalogState {
  final List<CategoryModel> categories;
  final List<RestaurantModel> restaurants;
  final List<FoodItemModel> foodItems;
  final List<OfferBannerModel> banners;
  final List<CouponModel> coupons;
  final List<ReviewModel> reviews;
  final List<String> recentSearches;
  final bool isLoading;

  const CatalogState({
    this.categories = const [],
    this.restaurants = const [],
    this.foodItems = const [],
    this.banners = const [],
    this.coupons = const [],
    this.reviews = const [],
    this.recentSearches = const [],
    this.isLoading = true,
  });

  CatalogState copyWith({
    List<CategoryModel>? categories,
    List<RestaurantModel>? restaurants,
    List<FoodItemModel>? foodItems,
    List<OfferBannerModel>? banners,
    List<CouponModel>? coupons,
    List<ReviewModel>? reviews,
    List<String>? recentSearches,
    bool? isLoading,
  }) {
    return CatalogState(
      categories: categories ?? this.categories,
      restaurants: restaurants ?? this.restaurants,
      foodItems: foodItems ?? this.foodItems,
      banners: banners ?? this.banners,
      coupons: coupons ?? this.coupons,
      reviews: reviews ?? this.reviews,
      recentSearches: recentSearches ?? this.recentSearches,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final catalogProvider = StateNotifierProvider<CatalogNotifier, CatalogState>(
  (ref) => CatalogNotifier(
    ref.read(restaurantRepositoryProvider),
    ref.read(userRepositoryProvider),
  )..loadAll(),
);

/// Holds restaurants, categories, dishes, banners, coupons, and admin catalog edits.
class CatalogNotifier extends StateNotifier<CatalogState> {
  final RestaurantRepository _repo;
  final UserRepository _userRepo;

  CatalogNotifier(this._repo, this._userRepo) : super(const CatalogState());

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true);
    final categories = await _repo.fetchCategories();
    final restaurants = await _repo.fetchRestaurants();
    final foods = await _repo.fetchFoodItems();
    final banners = await _repo.fetchOfferBanners();
    final coupons = await _repo.fetchCoupons();
    final recent = _userRepo.loadRecentSearches();

    state = state.copyWith(
      categories: categories,
      restaurants: restaurants,
      foodItems: foods,
      banners: banners,
      coupons: coupons,
      reviews: List<ReviewModel>.from(SeedData.reviews),
      recentSearches: recent,
      isLoading: false,
    );
  }

  Future<void> addSearchTerm(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;
    final list = [
      trimmed,
      ...state.recentSearches.where((t) => t.toLowerCase() != trimmed.toLowerCase()),
    ].take(8).toList();
    state = state.copyWith(recentSearches: list);
    await _userRepo.saveRecentSearches(list);
  }

  Future<void> clearRecentSearches() async {
    state = state.copyWith(recentSearches: []);
    await _userRepo.saveRecentSearches([]);
  }

  void addReview(ReviewModel review) {
    state = state.copyWith(reviews: [review, ...state.reviews]);
  }

  // ---- Admin Catalog Mutations ----

  void toggleRestaurantOpen(String restaurantId) {
    state = state.copyWith(
      restaurants: state.restaurants
          .map((r) => r.id == restaurantId ? r.copyWith(isOpen: !r.isOpen) : r)
          .toList(),
    );
  }

  void upsertRestaurant(RestaurantModel restaurant) {
    final exists = state.restaurants.any((r) => r.id == restaurant.id);
    final updated = exists
        ? state.restaurants.map((r) => r.id == restaurant.id ? restaurant : r).toList()
        : [restaurant, ...state.restaurants];
    state = state.copyWith(restaurants: updated);
  }

  void addCategory(CategoryModel category) {
    state = state.copyWith(categories: [...state.categories, category]);
  }

  void upsertFoodItem(FoodItemModel item) {
    final exists = state.foodItems.any((f) => f.id == item.id);
    final updated = exists
        ? state.foodItems.map((f) => f.id == item.id ? item : f).toList()
        : [item, ...state.foodItems];
    state = state.copyWith(foodItems: updated);
  }

  void toggleFoodAvailability(String foodId) {
    state = state.copyWith(
      foodItems: state.foodItems
          .map((f) => f.id == foodId ? f.copyWith(isAvailable: !f.isAvailable) : f)
          .toList(),
    );
  }

  void upsertCoupon(CouponModel coupon) {
    final exists = state.coupons.any((c) => c.id == coupon.id);
    final updated = exists
        ? state.coupons.map((c) => c.id == coupon.id ? coupon : c).toList()
        : [coupon, ...state.coupons];
    state = state.copyWith(coupons: updated);
  }

  void toggleCouponActive(String couponId) {
    state = state.copyWith(
      coupons: state.coupons
          .map((c) => c.id == couponId ? c.copyWith(isActive: !c.isActive) : c)
          .toList(),
    );
  }

  void upsertBanner(OfferBannerModel banner) {
    final exists = state.banners.any((b) => b.id == banner.id);
    final updated = exists
        ? state.banners.map((b) => b.id == banner.id ? banner : b).toList()
        : [banner, ...state.banners];
    state = state.copyWith(banners: updated);
  }
}
