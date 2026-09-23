import 'package:dio/dio.dart';
import '../constants/api.dart';
import '../services/storage_service.dart';

/// Single shared Dio instance, JWT attached from secure storage. No
/// refresh-token interceptor (unlike sudarad-mobile/sudacare-app's
/// DioClient) — a technician session is a flat, non-refreshing token; on a
/// 401 the token is simply cleared and [onAuthFailure] fires so the router
/// can redirect to login.
class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: registryBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await StorageService.instance.getAccessToken();
          if (token != null && !options.extra.containsKey('skipAuth')) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isAuthRoute = error.requestOptions.path.contains('/technicians/signup') ||
              error.requestOptions.path.contains('/technicians/otp/');
          if (error.response?.statusCode == 401 && !isAuthRoute) {
            await StorageService.instance.clearSession();
            onAuthFailure?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  static final DioClient instance = DioClient._internal();

  late final Dio _dio;
  Dio get dio => _dio;

  /// Set by the auth provider at startup; called on a 401 so the router can
  /// redirect to the login screen.
  void Function()? onAuthFailure;
}
