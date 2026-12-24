import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/features/auth/data/auth_models.dart';
import 'package:terrava/features/auth/data/auth_repository.dart';

class AuthSessionNotifier extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() {
    return ref.read(authRepositoryProvider).me();
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final auth = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    state = AsyncData(auth.user);
    return auth.user;
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String accountPurpose,
    String? listerRole,
  }) async {
    final auth = await ref
        .read(authRepositoryProvider)
        .register(
          name: name,
          email: email,
          phone: phone,
          password: password,
          accountPurpose: accountPurpose,
          listerRole: listerRole,
        );
    state = AsyncData(auth.user);
    return auth.user;
  }

  Future<AuthUser> loginWithGoogle({
    required String idToken,
    String? name,
  }) async {
    final auth = await ref
        .read(authRepositoryProvider)
        .loginWithGoogle(idToken: idToken, name: name);
    state = AsyncData(auth.user);
    return auth.user;
  }

  Future<AuthUser> loginWithApple({
    required String idToken,
    String? name,
  }) async {
    final auth = await ref
        .read(authRepositoryProvider)
        .loginWithApple(idToken: idToken, name: name);
    state = AsyncData(auth.user);
    return auth.user;
  }

  Future<void> requestPasswordReset({required String email}) {
    return ref.read(authRepositoryProvider).requestPasswordReset(email: email);
  }

  Future<AuthUser> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    final auth = await ref
        .read(authRepositoryProvider)
        .resetPassword(email: email, code: code, password: password);
    state = AsyncData(auth.user);
    return auth.user;
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<void> deleteAccount() async {
    await ref.read(authRepositoryProvider).deleteAccount();
    state = const AsyncData(null);
  }

  Future<AuthUser> updateProfile({
    String? name,
    String? phone,
    String? profileImageUrl,
    String? accountPurpose,
    String? listerRole,
  }) async {
    final user = await ref
        .read(authRepositoryProvider)
        .updateMe(
          name: name,
          phone: phone,
          profileImageUrl: profileImageUrl,
          accountPurpose: accountPurpose,
          listerRole: listerRole,
        );
    state = AsyncData(user);
    return user;
  }
}

final authSessionProvider =
    AsyncNotifierProvider<AuthSessionNotifier, AuthUser?>(
      AuthSessionNotifier.new,
    );
