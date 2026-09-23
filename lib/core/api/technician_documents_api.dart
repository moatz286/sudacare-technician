import 'dart:io';
import 'package:dio/dio.dart';
import 'dio_client.dart';
import '../models/technician_document.dart';

class TechnicianDocumentsApi {
  final Dio _dio = DioClient.instance.dio;

  Future<List<TechnicianDocument>> listMine() async {
    final response = await _dio.get('/technicians/me/documents');
    return (response.data as List)
        .map((d) => TechnicianDocument.fromJson(d as Map<String, dynamic>))
        .toList();
  }

  Future<void> upload({required String documentType, required File file}) async {
    final formData = FormData.fromMap({
      'documentType': documentType,
      'file': await MultipartFile.fromFile(file.path),
    });
    await _dio.post('/technicians/me/documents', data: formData);
  }
}
