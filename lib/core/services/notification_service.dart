import 'package:flutter/foundation.dart';
import 'firebase_service.dart';

/// Local + FCM push notification record.
class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final String type; // order, offer, reward

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.type = 'order',
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        type: type,
      );
}

/// Manages Firebase Cloud Messaging and in-app notification center.
class NotificationService {
  NotificationService._();

  static final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Flat 50% OFF on your first feast!',
      body: 'Use code WELCOME50 at checkout for instant savings up to ₹150.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      type: 'offer',
    ),
    AppNotification(
      id: 'n2',
      title: '150 Reward Points Credited',
      body: 'Welcome to CraveBite! Redeem points on your next order.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      type: 'reward',
    ),
  ];

  static List<AppNotification> get notifications => List.unmodifiable(_notifications);

  static Future<void> initialize() async {
    final messaging = FirebaseService.messaging;
    if (messaging == null) return;
    try {
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      final token = await messaging.getToken();
      debugPrint('FCM Token: $token');
    } catch (e) {
      debugPrint('FCM init skipped: $e');
    }
  }

  static void pushLocalNotification({
    required String title,
    required String body,
    String type = 'order',
  }) {
    _notifications.insert(
      0,
      AppNotification(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        createdAt: DateTime.now(),
        type: type,
      ),
    );
  }

  static void markAllRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }
}
