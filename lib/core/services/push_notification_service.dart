import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../api/technician_profile_api.dart';

/// FCM for dispatch and vetting events (see the backend's
/// NotificationsService): registers this device's token, shows pushes while
/// the app is open, and opens the relevant screen when one is tapped.
/// Firebase.initializeApp fails gracefully (see initFirebase), so the rest of
/// the app stays usable without push.
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final _profileApi = TechnicianProfileApi();

  /// Lets a push show up while the app is open (FCM shows nothing by itself in
  /// the foreground) and lets a tap open the right screen.
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();
  GoRouter? _router;
  bool _listening = false;

  void bind(GoRouter router) {
    _router = router;
    if (_listening) return;
    _listening = true;
    try {
      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen(_open);
      FirebaseMessaging.instance.getInitialMessage().then((m) {
        if (m != null) _open(m);
      });
    } catch (_) {
      // Firebase not initialised — push simply stays off.
    }
  }

  void _showForeground(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    final messenger = messengerKey.currentState;
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(SnackBar(
      duration: const Duration(seconds: 6),
      content: Text([n.title, n.body].whereType<String>().join('\n')),
      action: SnackBarAction(label: '›', onPressed: () => _open(message)),
    ));
  }

  /// Routes by the `type` the backend puts in the push's data payload.
  void _open(RemoteMessage message) {
    final router = _router;
    if (router == null) return;
    final type = message.data['type'] as String?;
    // Offers, cancellations and activation all land on the home screen, which
    // lists offers/active visits; a document review goes to the documents.
    if (type == 'TECHNICIAN_DOCUMENT_REVIEWED') {
      router.push('/documents');
    } else {
      router.go('/home');
    }
  }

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
