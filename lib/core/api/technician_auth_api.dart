import 'package:dio/dio.dart';
import 'dio_client.dart';

class TechnicianSession {
  final String accessToken;
  final String technicianId;
  TechnicianSession({required this.accessToken, required this.technicianId});
}

/// Thrown by [TechnicianAuthApi.signup] when the phone/email/license number
/// is already registered — the caller should point the technician at login.
class TechnicianAlreadyRegisteredException implements Exception {}

class TechnicianAuthApi {
  final Dio _dio = DioClient.instance.dio;

  Future<void> signup({
    required String fullName,
    required String phone,
    required String email,
    required String licenseNumber,
    bool hasPortableScanner = false,
  }) async {
    try {
      await _dio.post(
        '/technicians/signup',
        data: {
          'fullName': fullName,
          'phone': phone,
          'email': email,
          'licenseNumber': licenseNumber,
          'hasPortableScanner': hasPortableScanner,
        },
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) throw TechnicianAlreadyRegisteredException();
      rethrow;
    }
  }

  Future<void> requestOtp(String phone) async {
    await _dio.post('/technicians/otp/request', data: {'phone': phone});
  }

  Future<TechnicianSession> verifyOtp(String phone, String code) async {
    final response = await _dio.post('/technicians/otp/verify', data: {'phone': phone, 'code': code});
    final data = response.data as Map<String, dynamic>;
    return TechnicianSession(
      accessToken: data['accessToken'] as String,
      technicianId: data['technicianId'] as String,
    );
  }
}
