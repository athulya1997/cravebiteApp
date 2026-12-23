import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_service.dart';

/// Local key-value persistence + optional Firebase Storage image upload helper.
class StorageService {
  StorageService._();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    final instance = _prefs;
    if (instance == null) {
      throw StateError('StorageService.init() must be called before use.');
    }
    return instance;
  }

  static String? getString(String key) => _prefs?.getString(key);
  static Future<bool> setString(String key, String value) async =>
      (await _prefs?.setString(key, value)) ?? false;

  static bool? getBool(String key) => _prefs?.getBool(key);
  static Future<bool> setBool(String key, bool value) async =>
      (await _prefs?.setBool(key, value)) ?? false;

  static List<String> getStringList(String key) =>
      _prefs?.getStringList(key) ?? <String>[];
  static Future<bool> setStringList(String key, List<String> value) async =>
      (await _prefs?.setStringList(key, value)) ?? false;

  static Map<String, dynamic>? getJsonMap(String key) {
    final raw = getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> setJsonMap(String key, Map<String, dynamic> map) async {
    await setString(key, jsonEncode(map));
  }

  static List<Map<String, dynamic>>? getJsonList(String key) {
    final raw = getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return null;
    }
  }

  static Future<void> setJsonList(
    String key,
    List<Map<String, dynamic>> list,
  ) async {
    await setString(key, jsonEncode(list));
  }

  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  /// Uploads an image file to Firebase Storage when configured.
  static Future<String?> uploadImage(File file, String remotePath) async {
    final storage = FirebaseService.storage;
    if (storage == null) return null;
    try {
      final ref = storage.ref().child(remotePath);
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('FirebaseStorage upload error: $e');
      return null;
    }
  }
}
