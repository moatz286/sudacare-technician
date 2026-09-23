import 'dart:io';
import 'package:dio/dio.dart';
import 'dio_client.dart';
import '../models/home_visit.dart';

class HomeVisitsApi {
  final Dio _dio = DioClient.instance.dio;

  Future<List<HomeVisitOffer>> listPendingOffers() async {
    final response = await _dio.get('/home-visits/offers/mine');
    return (response.data as List).map((o) => HomeVisitOffer.fromJson(o as Map<String, dynamic>)).toList();
  }

  Future<void> respondToOffer(String offerId, bool accept) async {
    await _dio.post('/home-visits/offers/$offerId/respond', data: {'accept': accept});
  }

  Future<List<HomeVisitRequest>> listMine() async {
    final response = await _dio.get('/home-visits');
    return (response.data as List)
        .map((r) => HomeVisitRequest.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<HomeVisitRequest> getOne(String id) async {
    final response = await _dio.get('/home-visits/$id');
    return HomeVisitRequest.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> updateProgress(String id, String status) async {
    await _dio.patch('/home-visits/$id/progress', data: {'status': status});
  }

  Future<void> cancel(String id, {String? reason}) async {
    await _dio.post('/home-visits/$id/cancel', data: {if (reason != null) 'reason': reason});
  }

  /// Only ever offers a gallery/file picker in the UI, never a camera
  /// capture flow — see docs/PRIVACY_HOME_VISIT.md in patient-registry.
  /// "Results" means the scan device's export, not a photo of the patient.
  Future<void> uploadResults(String id, File file) async {
    final formData = FormData.fromMap({'file': await MultipartFile.fromFile(file.path)});
    await _dio.post('/home-visits/$id/results', data: formData);
  }
}
