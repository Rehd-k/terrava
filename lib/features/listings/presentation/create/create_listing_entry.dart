import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';

Future<void> openCreateListing(
  BuildContext context,
  WidgetRef ref, {
  String? listingId,
}) async {
  var user = ref.read(authSessionProvider).asData?.value;
  if (user == null) {
    final signedIn = await context.router.root.push<bool>(
      SignInRoute(intent: 'list'),
    );
    if (signedIn != true || !context.mounted) return;
    user = ref.read(authSessionProvider).asData?.value;
  }
  if (user == null) return;

  if (user.verificationStatus != 'VERIFIED') {
    if (!context.mounted) return;
    final pending = user.verificationStatus == 'PENDING';
    final browse = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            pending ? 'Review is in progress' : 'Verification required',
          ),
          content: Text(
            pending
                ? 'An admin verifies accounts before they can pin a listing. Browse the map to see what buyers will see.'
                : 'An admin needs to verify your account before you can list a property. Browse the map while you wait.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Browse the map'),
            ),
          ],
        );
      },
    );
    if (browse == true && context.mounted) {
      AutoTabsRouter.of(context).setActiveIndex(1);
    }
    return;
  }

  await context.router.root.push(CreateListingRoute(listingId: listingId));
}
