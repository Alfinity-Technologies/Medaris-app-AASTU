import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/locale_provider.dart';
import 'core/theme/night_mode_provider.dart';
import 'l10n/generated/app_localizations.dart';

class CampusMedresaApp extends ConsumerWidget {
  const CampusMedresaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nightMode = ref.watch(nightModeProvider).value ?? false;
    final languageCode = ref.watch(localeProvider).value;
    final locale = switch (languageCode) {
      'am' => const Locale('am'),
      'ar' => const Locale('ar'),
      'en' => const Locale('en'),
      _ => null,
    };

    return MaterialApp.router(
      locale: locale,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: nightMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: ref.watch(appRouterProvider),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
