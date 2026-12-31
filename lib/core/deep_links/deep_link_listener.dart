import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';

/// Handles Universal Links / App Links / custom-scheme opens from the website
/// and from shared listing links.
class DeepLinkListener extends ConsumerStatefulWidget {
  const DeepLinkListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DeepLinkListener> createState() => _DeepLinkListenerState();
}

class _DeepLinkListenerState extends ConsumerState<DeepLinkListener> {
  StreamSubscription<Uri>? _sub;
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) {
        _handle(initial);
      }
    } catch (_) {}
    _sub = _appLinks.uriLinkStream.listen(_handle);
  }

  void _handle(Uri uri) {
    final link = parseDeepLink(uri);
    if (link == null) return;
    final router = ref.read(appRouterProvider);
    final user = ref.read(authSessionProvider).asData?.value;
    switch (link.kind) {
      case DeepLinkKind.listing:
        router.push(ListingDetailRoute(id: link.id!));
      case DeepLinkKind.agent:
        router.push(AgentProfileRoute(id: link.id!));
      case DeepLinkKind.signIn:
        if (user == null) router.push(SignInRoute());
      case DeepLinkKind.listProperty:
        if (user == null) {
          router.push(SignInRoute(intent: 'list'));
        } else if (user.verificationStatus == 'VERIFIED') {
          router.push(CreateListingRoute());
        }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

enum DeepLinkKind { listing, agent, signIn, listProperty }

class DeepLink {
  const DeepLink(this.kind, [this.id]);

  final DeepLinkKind kind;
  final String? id;
}

/// Parses `https://theterrang.com/l/:id` and `terra://...` links.
/// Links that only open the app (home, search, social OAuth return) give null.
DeepLink? parseDeepLink(Uri uri) {
  final parts = [
    if (uri.scheme != 'https' && uri.scheme != 'http' && uri.host.isNotEmpty)
      uri.host,
    ...uri.pathSegments.where((s) => s.isNotEmpty),
  ];
  if (parts.isEmpty) {
    final listingId = uri.queryParameters['listingId'];
    return listingId == null ? null : DeepLink(DeepLinkKind.listing, listingId);
  }
  final head = parts.first;
  final id = parts.length >= 2 ? parts[1] : null;
  switch (head) {
    case 'l' || 'listings' when id != null:
      return DeepLink(DeepLinkKind.listing, id);
    case 'agents' when id != null:
      return DeepLink(DeepLinkKind.agent, id);
    case 'sign-in' || 'sign-up':
      return const DeepLink(DeepLinkKind.signIn);
    case 'list-property':
      return const DeepLink(DeepLinkKind.listProperty);
  }
  final listingId = uri.queryParameters['listingId'];
  return listingId == null ? null : DeepLink(DeepLinkKind.listing, listingId);
}
