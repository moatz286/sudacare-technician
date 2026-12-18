import 'package:dio/dio.dart';
import '../../l10n/generated/app_localizations.dart';

/// Maps a failed auth request to a user-facing message. 400 = the phone was
/// rejected by validation, 429 = the backend's attempt lockout.
String authErrorMessage(Object error, AppLocalizations l10n) {
  if (error is DioException) {
    switch (error.response?.statusCode) {
      case 400:
        return l10n.invalidPhone;
      case 429:
        return l10n.tooManyAttempts;
    }
    if (error.response == null) return l10n.networkError;
  }
  return l10n.genericError;
}
