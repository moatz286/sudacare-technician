import 'package:dio/dio.dart';
import 'dio_client.dart';
import '../models/technician_profile.dart';

class TechnicianProfileApi {
  final Dio _dio = DioClient.instance.dio;

  Future<TechnicianProfile> getSelf() async {
    final response = await _dio.get('/technicians/me');
    return TechnicianProfile.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> updateAvailability(bool isAvailable) async {
    await _dio.patch('/technicians/me/availability', data: {'isAvailable': isAvailable});
  }

  Future<void> updateEquipment(bool hasPortableScanner) async {
    await _dio.patch('/technicians/me/equipment', data: {'hasPortableScanner': hasPortableScanner});
  }

  Future<void> updateLocation(double lat, double lng) async {
    await _dio.patch('/technicians/me/location', data: {'lat': lat, 'lng': lng});
  }

  Future<void> registerFcmToken(String token) async {
    await _dio.post('/technicians/me/fcm-token', data: {'token': token});
  }
}
