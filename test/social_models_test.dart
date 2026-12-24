import 'package:flutter_test/flutter_test.dart';
import 'package:terrava/features/social_hub/data/social_models.dart';

void main() {
  test('SocialAccount.fromJson maps public fields without tokens', () {
    final account = SocialAccount.fromJson({
      'id': 'acc_1',
      'platform': 'FACEBOOK',
      'externalAccountId': '123',
      'displayName': 'Terrava Homes',
      'accountType': 'PAGE',
      'avatarUrl': null,
      'scopes': ['pages_manage_posts'],
      'status': 'CONNECTED',
      'tokenExpiresAt': '2030-01-01T00:00:00.000Z',
      'lastCheckedAt': '2026-01-01T00:00:00.000Z',
    });

    expect(account.displayName, 'Terrava Homes');
    expect(account.platform, 'FACEBOOK');
    expect(account.scopes, ['pages_manage_posts']);
  });

  test('GeneratedCaptions.forPlatform returns platform text', () {
    final captions = GeneratedCaptions.fromJson({
      'facebook': 'FB caption',
      'instagram': 'IG caption',
      'tiktok': 'TT caption',
      'hashtags': ['#RealEstate'],
      'tone': 'professional',
    });
    expect(captions.forPlatform('INSTAGRAM'), 'IG caption');
    expect(captions.hashtags, contains('#RealEstate'));
  });

  test('SocialAnalytics distinguishes unavailable from zero', () {
    final analytics = SocialAnalytics.fromJson({
      'metrics': {'likes': 0, 'views': null},
      'fetchedAt': '2026-01-01T00:00:00.000Z',
      'unavailableReason': null,
    });
    expect(analytics.metrics['likes'], 0);
    expect(analytics.metrics['views'], isNull);
  });
}
