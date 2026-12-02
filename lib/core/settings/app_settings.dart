import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:terrava/features/listings/presentation/listing_formatters.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.languageCode = 'en',
    this.currency = 'NGN',
    this.areaUnit = AreaUnit.metric,
  });

  final ThemeMode themeMode;
  final String languageCode;
  final String currency;
  final AreaUnit areaUnit;

  String get languageLabel => 'English';

  String get currencyLabel => switch (currency) {
    'GBP' => 'GBP — £',
    'USD' => 'USD — \$',
    'EUR' => 'EUR — €',
    _ => 'NGN — ₦',
  };

  String get areaLabel => areaUnit == AreaUnit.imperial
      ? 'Square Feet — ft² / Acre - Ac'
      : 'Square metres — m²';

  String get appearanceLabel => switch (themeMode) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? languageCode,
    String? currency,
    AreaUnit? areaUnit,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      currency: currency ?? this.currency,
      areaUnit: areaUnit ?? this.areaUnit,
    );
  }
}

class AppSettingsStore {
  AppSettingsStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _themeKey = 'settings_theme_mode';
  static const _languageKey = 'settings_language';
  static const _currencyKey = 'settings_currency';
  static const _areaKey = 'settings_area_unit';

  Future<AppSettings> load() async {
    final theme = await _storage.read(key: _themeKey);
    final language = await _storage.read(key: _languageKey);
    final currency = await _storage.read(key: _currencyKey);
    final area = await _storage.read(key: _areaKey);
    return AppSettings(
      themeMode: switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      languageCode: language == 'en' ? 'en' : 'en',
      currency: switch (currency) {
        'GBP' || 'USD' || 'EUR' || 'NGN' => currency!,
        _ => 'NGN',
      },
      areaUnit: area == 'imperial' ? AreaUnit.imperial : AreaUnit.metric,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _storage.write(
      key: _themeKey,
      value: switch (settings.themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
    await _storage.write(key: _languageKey, value: settings.languageCode);
    await _storage.write(key: _currencyKey, value: settings.currency);
    await _storage.write(
      key: _areaKey,
      value: settings.areaUnit == AreaUnit.imperial ? 'imperial' : 'metric',
    );
  }
}

final appSettingsStoreProvider = Provider<AppSettingsStore>((ref) {
  return AppSettingsStore(const FlutterSecureStorage());
});

final initialAppSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final settings = ref.watch(initialAppSettingsProvider);
    activeAreaUnit = settings.areaUnit;
    return settings;
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<void> setCurrency(String currency) =>
      _update(state.copyWith(currency: currency));

  Future<void> setAreaUnit(AreaUnit unit) =>
      _update(state.copyWith(areaUnit: unit));

  Future<void> _update(AppSettings next) async {
    activeAreaUnit = next.areaUnit;
    state = next;
    try {
      await ref.read(appSettingsStoreProvider).save(next);
    } catch (_) {}
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
