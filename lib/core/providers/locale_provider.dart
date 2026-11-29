import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

/// App language. Defaults to Arabic; the technician's choice is persisted.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    _restore();
    return const Locale('ar');
  }

  Future<void> _restore() async {
    try {
      final code = await StorageService.instance.getLocaleCode();
      if (code == 'ar' || code == 'en') state = Locale(code!);
    } catch (_) {}
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    try {
      await StorageService.instance.saveLocaleCode(locale.languageCode);
    } catch (_) {}
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
