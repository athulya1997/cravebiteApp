import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/constants/app_constants.dart';
import '../core/services/firebase_service.dart';
import '../core/services/storage_service.dart';
import '../models/user_model.dart';
import 'seed_data.dart';

/// Authentication repository backed by Firebase Auth when configured,
/// with full local persisted auth fallback for offline/demo builds.
class AuthRepository {
  Future<UserModel?> getCurrentUser() async {
    final fbAuth = FirebaseService.auth;
    if (fbAuth != null && fbAuth.currentUser != null) {
      final fbUser = fbAuth.currentUser!;
      final local = _loadSavedUser();
      if (local != null && local.id == fbUser.uid) return local;
      return SeedData.demoUser.copyWith(
        id: fbUser.uid,
        name: fbUser.displayName ?? SeedData.demoUser.name,
        email: fbUser.email ?? SeedData.demoUser.email,
        phone: fbUser.phoneNumber ?? SeedData.demoUser.phone,
      );
    }
    return _loadSavedUser();
  }

  UserModel? _loadSavedUser() {
    final map = StorageService.getJsonMap(AppConstants.keyUserJson);
    if (map == null) return null;
    return UserModel.fromJson(map);
  }

  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final fbAuth = FirebaseService.auth;
    if (fbAuth != null) {
      try {
        final cred = await fbAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        final u = SeedData.demoUser.copyWith(
          id: cred.user?.uid ?? SeedData.demoUser.id,
          email: email,
          name: cred.user?.displayName ?? email.split('@').first,
          isAdmin: email.toLowerCase().contains('admin'),
        );
        await saveUser(u);
        return u;
      } catch (e) {
        debugPrint('Firebase login error: $e');
        rethrow;
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 650));
    final user = SeedData.demoUser.copyWith(
      email: email,
      name: email.toLowerCase().contains('admin')
          ? 'CraveBite Admin'
          : SeedData.demoUser.name,
      isAdmin: email.toLowerCase().contains('admin'),
    );
    await saveUser(user);
    return user;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final fbAuth = FirebaseService.auth;
    if (fbAuth != null) {
      final cred = await fbAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user?.updateDisplayName(name);
      final user = SeedData.demoUser.copyWith(
        id: cred.user?.uid ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        referralCode: '${name.split(' ').first.toUpperCase()}50',
      );
      await saveUser(user);
      return user;
    }

    await Future<void>.delayed(const Duration(milliseconds: 650));
    final user = SeedData.demoUser.copyWith(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      referralCode: '${name.split(' ').first.toUpperCase()}50',
    );
    await saveUser(user);
    return user;
  }

  Future<UserModel> loginWithPhoneOtp({
    required String phone,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (otp.length < 4) {
      throw Exception('Invalid OTP code');
    }
    final user = SeedData.demoUser.copyWith(phone: phone);
    await saveUser(user);
    return user;
  }

  Future<UserModel> signInWithGoogle() async {
    if (FirebaseService.isReady) {
      try {
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser != null) {
          final user = SeedData.demoUser.copyWith(
            id: googleUser.id,
            name: googleUser.displayName ?? 'Google User',
            email: googleUser.email,
            photoUrl: googleUser.photoUrl ?? '',
          );
          await saveUser(user);
          return user;
        }
      } catch (e) {
        debugPrint('Google Sign-In fallback: $e');
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await saveUser(SeedData.demoUser);
    return SeedData.demoUser;
  }

  Future<void> sendPasswordReset(String email) async {
    final fbAuth = FirebaseService.auth;
    if (fbAuth != null) {
      await fbAuth.sendPasswordResetEmail(email: email);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  Future<void> saveUser(UserModel user) async {
    await StorageService.setJsonMap(AppConstants.keyUserJson, user.toJson());
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        await db.collection(AppConstants.colUsers).doc(user.id).set(user.toJson());
      } catch (e) {
        debugPrint('Firestore user save skipped: $e');
      }
    }
  }

  Future<void> logout() async {
    await StorageService.remove(AppConstants.keyUserJson);
    try {
      await FirebaseService.auth?.signOut();
    } catch (_) {}
  }
}
