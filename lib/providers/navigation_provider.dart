import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Active index for the 5-tab bottom navigation bar.
/// 0: Home, 1: Search, 2: Favorites, 3: Orders, 4: Profile.
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

/// Tracks whether push notifications are enabled by the user.
final notificationsEnabledProvider = StateProvider<bool>((ref) => true);
