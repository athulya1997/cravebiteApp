import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Manages Firebase initialization and safe access to Firebase SDK instances.
///
/// Automatically detects if valid Firebase credentials (`google-services.json`
/// or `GoogleService-Info.plist`) are configured. When unconfigured, [isReady]
/// remains `false` and repositories seamlessly use local persisted storage.
class FirebaseService {
  FirebaseService._();

  static bool _isReady = false;
  static bool get isReady => _isReady;

  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isReady = Firebase.apps.isNotEmpty;
    } catch (e) {
      _isReady = false;
      debugPrint('CraveBite: Firebase not configured, running in local mode ($e)');
    }
  }

  static FirebaseAuth? get auth => _isReady ? FirebaseAuth.instance : null;
  static FirebaseFirestore? get firestore =>
      _isReady ? FirebaseFirestore.instance : null;
  static FirebaseStorage? get storage =>
      _isReady ? FirebaseStorage.instance : null;
  static FirebaseMessaging? get messaging =>
      _isReady ? FirebaseMessaging.instance : null;
}
