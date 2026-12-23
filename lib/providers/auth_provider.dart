import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/address_model.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool clearUser = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.read(authRepositoryProvider)),
);

/// Manages authentication lifecycle, profile updates, addresses, and rewards.
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(const AuthState());

  Future<void> restoreSession() async {
    final user = await _repo.getCurrentUser();
    state = state.copyWith(user: user, clearError: true);
  }

  Future<bool> loginWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.loginWithEmail(email: email, password: password);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.loginWithPhoneOtp(phone: phone, otp: otp);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.signInWithGoogle();
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.sendPasswordReset(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final current = state.user;
    if (current == null) return;
    final updated = current.copyWith(name: name, email: email, phone: phone);
    await _repo.saveUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> addAddress({
    required String label,
    required String fullAddress,
    String landmark = '',
    required String city,
    required String pincode,
    double latitude = 12.9716,
    double longitude = 77.5946,
    bool setAsDefault = true,
  }) async {
    final current = state.user;
    if (current == null) return;
    final newAddr = AddressModel(
      id: 'addr_${const Uuid().v4().substring(0, 6)}',
      label: label,
      fullAddress: fullAddress,
      landmark: landmark,
      city: city,
      pincode: pincode,
      latitude: latitude,
      longitude: longitude,
      isDefault: setAsDefault,
    );
    final updatedList = current.addresses
        .map((a) => setAsDefault ? a.copyWith(isDefault: false) : a)
        .toList()
      ..add(newAddr);
    final updated = current.copyWith(addresses: updatedList);
    await _repo.saveUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> setDefaultAddress(String addressId) async {
    final current = state.user;
    if (current == null) return;
    final updatedList = current.addresses
        .map((a) => a.copyWith(isDefault: a.id == addressId))
        .toList();
    final updated = current.copyWith(addresses: updatedList);
    await _repo.saveUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> deleteAddress(String addressId) async {
    final current = state.user;
    if (current == null) return;
    final updatedList =
        current.addresses.where((a) => a.id != addressId).toList();
    if (updatedList.isNotEmpty && !updatedList.any((a) => a.isDefault)) {
      updatedList[0] = updatedList[0].copyWith(isDefault: true);
    }
    final updated = current.copyWith(addresses: updatedList);
    await _repo.saveUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> addRewardPoints(int delta) async {
    final current = state.user;
    if (current == null) return;
    final updated = current.copyWith(
      rewardPoints: (current.rewardPoints + delta).clamp(0, 999999),
    );
    await _repo.saveUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> toggleAdminRole() async {
    final current = state.user;
    if (current == null) return;
    final updated = current.copyWith(isAdmin: !current.isAdmin);
    await _repo.saveUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState();
  }
}
