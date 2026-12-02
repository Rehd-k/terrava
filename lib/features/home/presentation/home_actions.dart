import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/features/home/data/home_models.dart';
import 'package:terrava/features/listings/presentation/create/create_listing_entry.dart';
import 'package:terrava/features/map/providers/map_home_request.dart';
import 'package:url_launcher/url_launcher.dart';

void openMapSearch(BuildContext context, WidgetRef ref, String query) {
  ref.read(mapHomeRequestProvider.notifier).submit(MapHomeRequest.search(query));
  AutoTabsRouter.of(context).setActiveIndex(1);
}

void openMapLocate(BuildContext context, WidgetRef ref) {
  ref.read(mapHomeRequestProvider.notifier).submit(MapHomeRequest.locate());
  AutoTabsRouter.of(context).setActiveIndex(1);
}

void openMapFilters(BuildContext context, WidgetRef ref) {
  ref.read(mapHomeRequestProvider.notifier).submit(MapHomeRequest.filters());
  AutoTabsRouter.of(context).setActiveIndex(1);
}

Future<void> openHomeLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) {
    _snack(context, 'That link is not ready yet.');
    return;
  }
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    _snack(context, 'Could not open that link.');
  }
}

Future<void> openPromoButton(
  BuildContext context,
  WidgetRef ref,
  PromoButton button,
) async {
  switch (button.action) {
    case 'LIST_PROPERTY':
      await openCreateListing(context, ref);
    case 'SIGN_IN':
      if (!context.mounted) return;
      await context.router.root.push(SignInRoute());
    case 'OPEN_URL':
      if (!context.mounted) return;
      await openHomeLink(context, button.value ?? '');
    case 'SEARCH':
      if (!context.mounted) return;
      openMapSearch(context, ref, button.value ?? '');
    case 'OPEN_LISTING':
      final id = button.value?.trim();
      if (id == null || id.isEmpty || !context.mounted) return;
      await context.router.root.push(ListingDetailRoute(id: id));
    default:
      _snack(context, 'That action is not available.');
  }
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
