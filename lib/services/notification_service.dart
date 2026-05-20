/// Push notification service for Namma-Kelsa.
///
/// Wraps Firebase Cloud Messaging for permission, token management,
/// and foreground/background message handling.
///
/// Requirements: 10.1–10.5
library notification_service;

import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../core/constants.dart';
import '../core/exceptions.dart';

/// Top-level background message handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Background handling is lightweight; heavy work is done in the app.
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  supa.SupabaseClient get _client => supa.Supabase.instance.client;

  final _foregroundController = StreamController<RemoteMessage>.broadcast();

  /// Initialises FCM and registers the background handler. (Req 10.1)
  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Listen to foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      _foregroundController.add(message);
    });
  }

  /// Requests notification permission once per install. (Req 10.1)
  Future<void> requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// Returns the current FCM token, or `null` if unavailable.
  Future<String?> getFcmToken() async {
    try {
      return await _messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  /// Saves the FCM token to Supabase `fcm_tokens` table (upsert). (Req 10.1)
  Future<void> saveFcmToken(String userId, String token) async {
    try {
      await _client.from(kFcmTokensTable).upsert(
        {
          'user_id': userId,
          'token': token,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id, token',
      );
    } on supa.PostgrestException {
      throw const ServerException();
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('socketexception') || msg.contains('network')) {
        throw const NetworkException();
      }
      throw const ServerException();
    }
  }

  /// Stream of foreground [RemoteMessage]s. (Req 10.2, 10.3)
  Stream<RemoteMessage> get onForegroundMessage =>
      _foregroundController.stream;

  /// Handles a background message (called by the top-level handler).
  Future<void> handleBackgroundMessage(RemoteMessage message) async {
    // No-op — background handler is the top-level function above.
  }

  void dispose() {
    _foregroundController.close();
  }
}
