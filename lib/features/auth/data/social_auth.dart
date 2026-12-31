import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:terrava/core/config/app_config.dart';

class SocialCredential {
  const SocialCredential({required this.idToken, this.name});

  final String idToken;
  final String? name;
}

class SocialAuthException implements Exception {
  SocialAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// On iOS the reversed iOS client ID must also be a URL scheme in Info.plist
/// (the Codemagic build adds it), otherwise GoogleSignIn throws.
bool get googleSignInConfigured =>
    AppConfig.googleWebClientId.isNotEmpty &&
    (!Platform.isIOS || AppConfig.googleIosClientId.isNotEmpty);

bool get appleSignInConfigured =>
    Platform.isIOS ||
    Platform.isMacOS ||
    (AppConfig.appleServiceId.isNotEmpty &&
        AppConfig.appleRedirectUri.isNotEmpty);

Future<SocialCredential> signInWithGoogle() async {
  final serverClientId = AppConfig.googleWebClientId;
  if (serverClientId.isEmpty) {
    throw SocialAuthException(
      'Add GOOGLE_WEB_CLIENT_ID to terrava/.env, then restart the app.',
    );
  }

  final google = GoogleSignIn(
    scopes: const ['email', 'profile'],
    serverClientId: serverClientId,
    clientId: Platform.isIOS && AppConfig.googleIosClientId.isNotEmpty
        ? AppConfig.googleIosClientId
        : null,
  );
  final account = await google.signIn();
  if (account == null) {
    throw SocialAuthException('Google sign-in was cancelled.');
  }
  final auth = await account.authentication;
  final idToken = auth.idToken;
  if (idToken == null || idToken.isEmpty) {
    throw SocialAuthException(
      'Google did not return an ID token. Check that GOOGLE_WEB_CLIENT_ID is the Web client ID.',
    );
  }
  final name = account.displayName?.trim();
  return SocialCredential(
    idToken: idToken,
    name: name != null && name.length >= 2 ? name : null,
  );
}

Future<SocialCredential> signInWithApple() async {
  final needsWeb = !Platform.isIOS && !Platform.isMacOS;
  if (needsWeb &&
      (AppConfig.appleServiceId.isEmpty ||
          AppConfig.appleRedirectUri.isEmpty)) {
    throw SocialAuthException(
      'Add APPLE_SERVICE_ID and APPLE_REDIRECT_URI to terrava/.env, then restart the app.',
    );
  }

  final credential = await SignInWithApple.getAppleIDCredential(
    scopes: const [
      AppleIDAuthorizationScopes.email,
      AppleIDAuthorizationScopes.fullName,
    ],
    webAuthenticationOptions: needsWeb
        ? WebAuthenticationOptions(
            clientId: AppConfig.appleServiceId,
            redirectUri: Uri.parse(AppConfig.appleRedirectUri),
          )
        : null,
  );
  final idToken = credential.identityToken;
  if (idToken == null || idToken.isEmpty) {
    throw SocialAuthException('Apple did not return an ID token.');
  }
  final name = [credential.givenName, credential.familyName]
      .whereType<String>()
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join(' ');
  return SocialCredential(
    idToken: idToken,
    name: name.length >= 2 ? name : null,
  );
}
