import '../core/constants/app_constants.dart';
import '../core/services/storage_service.dart';
import '../models/cart_item_model.dart';

/// Persists favorites, cart items, and recent search queries locally.
class UserRepository {
  List<CartItemModel> loadCart() {
    final raw = StorageService.getJsonList(AppConstants.keyCartJson);
    if (raw == null) return [];
    return raw.map(CartItemModel.fromJson).toList();
  }

  Future<void> saveCart(List<CartItemModel> items) async {
    await StorageService.setJsonList(
      AppConstants.keyCartJson,
      items.map((e) => e.toJson()).toList(),
    );
  }

  Map<String, List<String>> loadFavorites() {
    final map = StorageService.getJsonMap(AppConstants.keyFavoritesJson);
    if (map == null) {
      return {
        'restaurants': ['rest_spice', 'rest_velvet'],
        'foods': ['food_1', 'food_5', 'food_11'],
      };
    }
    return {
      'restaurants': (map['restaurants'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      'foods': (map['foods'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    };
  }

  Future<void> saveFavorites(List<String> restaurantIds, List<String> foodIds) async {
    await StorageService.setJsonMap(AppConstants.keyFavoritesJson, {
      'restaurants': restaurantIds,
      'foods': foodIds,
    });
  }

  List<String> loadRecentSearches() {
    final list = StorageService.getStringList(AppConstants.keyRecentSearches);
    if (list.isEmpty) {
      return ['Biryani', 'Woodfired Pizza', 'Masala Dosa', 'Truffle Burger'];
    }
    return list;
  }

  Future<void> saveRecentSearches(List<String> terms) async {
    await StorageService.setStringList(AppConstants.keyRecentSearches, terms);
  }
}
