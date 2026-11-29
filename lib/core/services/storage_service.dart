import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A technician session is a single flat 12h JWT with no refresh token
/// (see patient-registry's TechniciansService.verifyOtp) — much simpler
/// than the patient app's session, so this only ever stores one token.
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const _secureStorage = FlutterSecureStorage(aOptions: AndroidOptions());

  static const _kAccessToken = 'access_token';
  static const _kTechnicianId = 'technician_id';

  Future<void> saveSession({required String accessToken, required String technicianId}) async {
    await _secureStorage.write(key: _kAccessToken, value: accessToken);
    await _secureStorage.write(key: _kTechnicianId, value: technicianId);
  }

  Future<String?> getAccessToken() => _secureStorage.read(key: _kAccessToken);
  Future<String?> getTechnicianId() => _secureStorage.read(key: _kTechnicianId);

  static const _kLocale = 'locale';
  Future<String?> getLocaleCode() => _secureStorage.read(key: _kLocale);
  Future<void> saveLocaleCode(String code) => _secureStorage.write(key: _kLocale, value: code);

  Future<void> clearSession() async {
    await _secureStorage.delete(key: _kAccessToken);
    await _secureStorage.delete(key: _kTechnicianId);
  }
}
