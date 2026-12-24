import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/router/app_router.dart';

/// Handles Universal Links / App Links / custom-scheme opens for listings.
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
    final listingId = _extractListingId(uri);
    if (listingId == null) return;
    final router = ref.read(appRouterProvider);
    router.push(ListingDetailRoute(id: listingId));
  }

  String? _extractListingId(Uri uri) {
    // https://share.../l/:id  or terrava://listings/:id
    final segments = uri.pathSegments;
    if (segments.length >= 2 && (segments[0] == 'l' || segments[0] == 'listings')) {
      return segments[1];
    }
    if (segments.length == 1 && uri.host == 'listings') {
      return segments[0];
    }
    return uri.queryParameters['listingId'];
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
