import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localeProvider = AsyncNotifierProvider<LocaleController, String?>(
  LocaleController.new,
);

class LocaleController extends AsyncNotifier<String?> {
  static const _preferenceKey = 'app_language_code';

  static String _intlLocale(String? languageCode) =>
      languageCode == 'am' || languageCode == 'ar' ? languageCode! : 'en';

  @override
  Future<String?> build() async {
    final preferences = await SharedPreferences.getInstance();
    final languageCode = preferences.getString(_preferenceKey);
    Intl.defaultLocale = _intlLocale(languageCode);
    return languageCode;
  }

  Future<void> setLanguage(String? languageCode) async {
    state = AsyncData(languageCode);
    Intl.defaultLocale = _intlLocale(languageCode);
    final preferences = await SharedPreferences.getInstance();
    if (languageCode == null) {
      await preferences.remove(_preferenceKey);
    } else {
      await preferences.setString(_preferenceKey, languageCode);
    }
  }
}
