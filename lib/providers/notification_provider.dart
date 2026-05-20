/// Notification providers for Namma-Kelsa.
///
/// Requirements: 10.1–10.5
library notification_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/notification_service.dart';

/// Singleton [NotificationService] provider.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  ref.onDispose(service.dispose);
  return service;
});

/// Resolves the current FCM token.
final fcmTokenProvider = FutureProvider<String?>((ref) async {
  return ref.read(notificationServiceProvider).getFcmToken();
});
