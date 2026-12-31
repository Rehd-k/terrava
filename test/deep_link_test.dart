import 'package:flutter_test/flutter_test.dart';
import 'package:terrava/core/deep_links/deep_link_listener.dart';

void main() {
  DeepLink? parse(String url) => parseDeepLink(Uri.parse(url));

  test('share links open the listing', () {
    final link = parse('https://theterrang.com/l/abc123');
    expect(link?.kind, DeepLinkKind.listing);
    expect(link?.id, 'abc123');
  });

  test('custom scheme listing and agent links', () {
    expect(parse('terra://listings/xyz')?.id, 'xyz');
    final agent = parse('terra://agents/a1');
    expect(agent?.kind, DeepLinkKind.agent);
    expect(agent?.id, 'a1');
  });

  test('auth and list-property links', () {
    expect(parse('terra://sign-in')?.kind, DeepLinkKind.signIn);
    expect(parse('terra://sign-up')?.kind, DeepLinkKind.signIn);
    expect(parse('terra://list-property')?.kind, DeepLinkKind.listProperty);
  });

  test('links that only open the app', () {
    expect(parse('terra://home'), isNull);
    expect(parse('terra://search?q=lekki'), isNull);
    expect(parse('terra://social/connected?platform=TIKTOK'), isNull);
    expect(parse('https://theterrang.com/'), isNull);
  });

  test('listingId query parameter', () {
    expect(parse('https://theterrang.com/?listingId=q1')?.id, 'q1');
  });
}
