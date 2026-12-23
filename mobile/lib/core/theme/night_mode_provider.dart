import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

final nightModeProvider = AsyncNotifierProvider<NightModeController, bool>(
  NightModeController.new,
);

class NightModeController extends AsyncNotifier<bool> {
  static const _preferenceKey = 'night_mode_enabled';

  @override
  Future<bool> build() async {
    final preferences = await SharedPreferences.getInstance();
    final enabled = preferences.getBool(_preferenceKey) ?? false;
    AppColors.setNightMode(enabled);
    return enabled;
  }

  Future<void> setEnabled(bool enabled) async {
    final previousValue = state.value ?? false;
    AppColors.setNightMode(enabled);
    state = AsyncData(enabled);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_preferenceKey, enabled);
    } catch (_) {
      AppColors.setNightMode(previousValue);
      state = AsyncData(previousValue);
      rethrow;
    }
  }
}
