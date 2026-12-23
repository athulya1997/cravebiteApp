import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/user_repository.dart';
import 'restaurant_provider.dart';

class FavoritesState {
  final Set<String> restaurantIds;
  final Set<String> foodIds;

  const FavoritesState({
    this.restaurantIds = const {},
    this.foodIds = const {},
  });

  FavoritesState copyWith({
    Set<String>? restaurantIds,
    Set<String>? foodIds,
  }) {
    return FavoritesState(
      restaurantIds: restaurantIds ?? this.restaurantIds,
      foodIds: foodIds ?? this.foodIds,
    );
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, FavoritesState>(
  (ref) => FavoritesNotifier(ref.read(userRepositoryProvider)),
);

/// Manages wishlisted restaurants and food items.
class FavoritesNotifier extends StateNotifier<FavoritesState> {
  final UserRepository _repo;

  FavoritesNotifier(this._repo) : super(_loadInitial(_repo));

  static FavoritesState _loadInitial(UserRepository repo) {
    final map = repo.loadFavorites();
    return FavoritesState(
      restaurantIds: (map['restaurants'] ?? []).toSet(),
      foodIds: (map['foods'] ?? []).toSet(),
    );
  }

  bool isRestaurantFav(String id) => state.restaurantIds.contains(id);
  bool isFoodFav(String id) => state.foodIds.contains(id);

  Future<void> toggleRestaurant(String id) async {
    final set = Set<String>.from(state.restaurantIds);
    if (!set.add(id)) set.remove(id);
    state = state.copyWith(restaurantIds: set);
    await _repo.saveFavorites(set.toList(), state.foodIds.toList());
  }

  Future<void> toggleFood(String id) async {
    final set = Set<String>.from(state.foodIds);
    if (!set.add(id)) set.remove(id);
    state = state.copyWith(foodIds: set);
    await _repo.saveFavorites(state.restaurantIds.toList(), set.toList());
  }
}
