import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:terrava/core/config/app_config.dart';
import 'package:terrava/core/deep_links/deep_link_listener.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/settings/app_settings.dart';
import 'package:terrava/core/theme/terrava_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  MapboxOptions.setAccessToken(AppConfig.mapboxAccessToken);
  AppSettings settings;
  try {
    settings = await AppSettingsStore(const FlutterSecureStorage()).load();
  } catch (_) {
    settings = const AppSettings();
  }
  runApp(
    ProviderScope(
      overrides: [initialAppSettingsProvider.overrideWithValue(settings)],
      child: const TerravaApp(),
    ),
  );
}

class TerravaApp extends ConsumerWidget {
  const TerravaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(appSettingsProvider);
    return DeepLinkListener(
      child: MaterialApp.router(
        title: 'Terrava',
        debugShowCheckedModeBanner: false,
        theme: buildTerravaTheme(),
        darkTheme: buildTerravaDarkTheme(),
        themeMode: settings.themeMode,
        builder: (context, child) {
          final platform = MediaQuery.platformBrightnessOf(context);
          final brightness = switch (settings.themeMode) {
            ThemeMode.light => Brightness.light,
            ThemeMode.dark => Brightness.dark,
            ThemeMode.system => platform,
          };
          return TerravaThemeRefresh(
            brightness: brightness,
            child: child ?? const SizedBox.shrink(),
          );
        },
        routerConfig: router.config(),
      ),
    );
  }
}
