import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../api/technician_profile_api.dart';

/// FCM for dispatch events (new offer, matched, etc — see the backend's
/// NotificationsService). Receiving side only, same as sudacare-app's
/// equivalent. NOTE: this app has no google-services.json /
/// GoogleService-Info.plist yet — a new Firebase app needs registering for
/// io.sudacare.technician before push actually works. Firebase.initializeApp
/// fails gracefully until then (see initFirebase), so the rest of the app
/// stays fully usable without push in the meantime.
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final _profileApi = TechnicianProfileApi();

  static Future<void> initFirebase() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase init failed (push notifications disabled): $e');
    }
  }

  Future<void> registerToken() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _profileApi.registerFcmToken(token);

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        _profileApi.registerFcmToken(newToken);
      });
    } catch (_) {
      // Best-effort — push registration failing shouldn't block anything.
    }
  }
}
