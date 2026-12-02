import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OnboardingStore {
  OnboardingStore(this._storage);

  static const _seenKey = 'onboarding_seen';

  final FlutterSecureStorage _storage;

  Future<bool> hasSeen() async {
    final value = await _storage.read(key: _seenKey);
    return value == '1';
  }

  Future<void> markSeen() => _storage.write(key: _seenKey, value: '1');
}

final onboardingStoreProvider = Provider<OnboardingStore>((ref) {
  return OnboardingStore(const FlutterSecureStorage());
});
