import 'dart:async';
import 'package:flutter_riverpod/legacy.dart';
import '../api/dio_client.dart';
import '../api/technician_auth_api.dart';
import '../services/push_notification_service.dart';
import '../services/storage_service.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState {
  final AuthStatus status;
  final String? technicianId;
  const AuthState({required this.status, this.technicianId});
}

/// StateNotifier (not the newer Notifier API) specifically so `.stream` is
/// available to bridge into go_router's refreshListenable — see
/// GoRouterRefreshStream. Same choice sudarad-patient-app made for the same
/// reason.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState(status: AuthStatus.unknown)) {
    DioClient.instance.onAuthFailure = () {
      state = const AuthState(status: AuthStatus.unauthenticated);
    };
    bootstrap();
  }

  final _authApi = TechnicianAuthApi();

  Future<void> bootstrap() async {
    final token = await StorageService.instance.getAccessToken();
    final technicianId = await StorageService.instance.getTechnicianId();
    if (token != null && technicianId != null) {
      state = AuthState(status: AuthStatus.authenticated, technicianId: technicianId);
      unawaited(PushNotificationService.instance.registerToken());
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> verifyOtp(String phone, String code) async {
    final session = await _authApi.verifyOtp(phone, code);
    await StorageService.instance.saveSession(
      accessToken: session.accessToken,
      technicianId: session.technicianId,
    );
    state = AuthState(status: AuthStatus.authenticated, technicianId: session.technicianId);
    unawaited(PushNotificationService.instance.registerToken());
  }

  Future<void> logout() async {
    await StorageService.instance.clearSession();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());
