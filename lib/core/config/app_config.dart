import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static const String productionApiBaseUrl = 'https://api.theterrang.com';
  static const String productionWebBaseUrl = 'https://theterrang.com';
  static const String _devApiBaseUrl = 'http://172.24.192.1:3000';

  static const String privacyPolicyUrl = '$productionWebBaseUrl/privacy';
  static const String termsUrl = '$productionWebBaseUrl/terms';
  static const String supportUrl = '$productionWebBaseUrl/support';
  static const String supportEmail = 'support@theterrang.com';

  static const String _apiBaseUrlFromEnv = String.fromEnvironment(
    'API_BASE_URL',
  );
  static const String _mapboxFromDefine = String.fromEnvironment(
    'MAPBOX_ACCESS_TOKEN',
  );

  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // A missing local env file falls back to --dart-define values.
    }
  }

  static String _file(String key) {
    if (!dotenv.isInitialized) return '';
    return dotenv.env[key]?.trim() ?? '';
  }

  static String _trimSlash(String url) => url.replaceAll(RegExp(r'/+$'), '');

  /// NestJS API base URL.
  /// Set API_BASE_URL in the gitignored `.env`, or pass
  /// --dart-define=API_BASE_URL=...
  static String get apiBaseUrl {
    final fromFile = _file('API_BASE_URL');
    if (fromFile.isNotEmpty) return _trimSlash(fromFile);
    if (_apiBaseUrlFromEnv.isNotEmpty) return _trimSlash(_apiBaseUrlFromEnv);
    return kReleaseMode ? productionApiBaseUrl : _devApiBaseUrl;
  }

  /// Mapbox public access token (`pk....`).
  static String get mapboxAccessToken {
    final fromFile = _file('MAPBOX_ACCESS_TOKEN');
    if (fromFile.isNotEmpty) return fromFile;
    return _mapboxFromDefine;
  }

  /// Google Cloud "Web application" client ID. Used as serverClientId.
  static String get googleWebClientId => _file('GOOGLE_WEB_CLIENT_ID');

  /// Google Cloud iOS client ID. Required for Sign in with Google on iOS.
  static String get googleIosClientId => _file('GOOGLE_IOS_CLIENT_ID');

  /// Apple Services ID. Required for Sign in with Apple on Android.
  static String get appleServiceId => _file('APPLE_SERVICE_ID');

  /// HTTPS callback registered on the Apple Services ID.
  static String get appleRedirectUri => _file('APPLE_REDIRECT_URI');

  /// Public website used for property share links.
  static String get shareBaseUrl {
    final fromFile = _file('SHARE_BASE_URL');
    if (fromFile.isNotEmpty) return _trimSlash(fromFile);
    return productionWebBaseUrl;
  }

  static String shareUrlForListing(String listingId) =>
      '$shareBaseUrl/l/$listingId';

  static String get iosAppStoreUrl => _file('IOS_APP_STORE_URL');

  static String get androidPlayStoreUrl {
    final fromFile = _file('ANDROID_PLAY_STORE_URL');
    if (fromFile.isNotEmpty) return fromFile;
    return 'https://play.google.com/store/apps/details?id=com.theterrang.terra';
  }
}
