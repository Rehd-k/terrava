import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/messaging/data/messaging_repository.dart';
import 'package:terrava/features/messaging/providers/conversations_provider.dart';
import 'package:terrava/features/moderation/presentation/moderation_actions.dart';
import 'package:terrava/features/roommates/data/roommate_models.dart';
import 'package:terrava/features/roommates/data/roommate_repository.dart';
import 'package:terrava/features/roommates/presentation/roommate_formatters.dart';

const _reportReasons = <(String, String)>[
  ('FAKE_PROFILE', 'Fake profile'),
  ('HARASSMENT', 'Harassment'),
  ('SCAM', 'Scam'),
  ('OTHER', 'Other'),
];

@RoutePage()
class RoommateProfileScreen extends ConsumerStatefulWidget {
  const RoommateProfileScreen({
    super.key,
    @PathParam('userId') required this.userId,
  });

  final String userId;

  @override
  ConsumerState<RoommateProfileScreen> createState() =>
      _RoommateProfileScreenState();
}

class _RoommateProfileScreenState extends ConsumerState<RoommateProfileScreen> {
  RoommateProfileView? _view;
  var _loading = true;
  String? _error;
  var _messaging = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final view = await ref
          .read(roommateRepositoryProvider)
          .fetchProfile(widget.userId);
      if (!mounted) {
        return;
      }
      if (view.self) {
        context.router.replace(const RoommateEditorRoute());
        return;
      }
      setState(() {
        _view = view;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = error is ApiException ? error.message : error.toString();
      });
    }
  }

  Future<bool> _ensureSignedIn() async {
    if (ref.read(authSessionProvider).asData?.value != null) {
      return true;
    }
    final signedIn = await context.router.push<bool>(
      SignInRoute(intent: 'roommate'),
    );
    return signedIn == true && mounted;
  }

  Future<void> _message() async {
    if (_messaging) {
      return;
    }
    if (!await _ensureSignedIn()) {
      return;
    }
    setState(() => _messaging = true);
    try {
      final conversation = await ref
          .read(messagingRepositoryProvider)
          .startRoommateConversation(widget.userId);
      ref.read(conversationsProvider.notifier).upsert(conversation);
      if (!mounted) {
        return;
      }
      await context.router.push(ConversationRoute(id: conversation.id));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException
                ? error.message
                : 'Could not start conversation',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _messaging = false);
      }
    }
  }

  Future<void> _report() async {
    if (!await _ensureSignedIn()) {
      return;
    }
    if (!mounted) {
      return;
    }
    final reason = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: TerravaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Report this profile',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ),
              for (final option in _reportReasons)
                ListTile(
                  title: Text(option.$2),
                  onTap: () => Navigator.of(context).pop(option.$1),
                ),
            ],
          ),
        );
      },
    );
    if (reason == null || !mounted) {
      return;
    }
    try {
      await ref
          .read(roommateRepositoryProvider)
          .report(userId: widget.userId, reason: reason);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reported. This profile is hidden from you.'),
        ),
      );
      context.router.pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Could not report profile',
          ),
        ),
      );
    }
  }

  Future<void> _block() async {
    final blocked = await confirmAndBlock(
      context,
      ref,
      userId: widget.userId,
      name: _view?.name ?? 'this person',
    );
    if (blocked && mounted) {
      ref.read(conversationsProvider.notifier).refresh();
      context.router.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = _view;
    final card = view?.card;

    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(view?.name ?? 'Roommate'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!, textAlign: TextAlign.center))
          : view == null || !view.available || card == null
          ? _Unavailable(name: view?.name ?? 'This person')
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Center(
                  child: _Avatar(url: card.profileImageUrl, name: card.name),
                ),
                const SizedBox(height: 12),
                Text(
                  card.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Center(child: _Badge(status: card.verificationStatus)),
                const SizedBox(height: 16),
                Text(
                  roommateRoleLabel(card.role),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  roommatePlaceLine(
                    role: card.role,
                    area: card.area,
                    radiusKm: card.radiusKm,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  roommateAmountLabel(
                    role: card.role,
                    amount: card.monthlyAmount,
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Move-in ${formatRoommateMoveIn(card.moveInMonth)}'),
                if (card.bio != null && card.bio!.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(card.bio!),
                ],
                if (card.listing != null) ...[
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: () => context.router.push(
                      ListingDetailRoute(id: card.listing!.id),
                    ),
                    child: Text(
                      card.listing!.city == null
                          ? card.listing!.title
                          : '${card.listing!.title} · ${card.listing!.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (view.matched)
                  FilledButton.icon(
                    onPressed: _messaging ? null : _message,
                    style: FilledButton.styleFrom(
                      backgroundColor: TerravaColors.primary,
                      foregroundColor: TerravaColors.onPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.forum, size: 18),
                    label: const Text('Message'),
                  )
                else
                  Text(
                    'Swipe right to match. Messaging opens when you both match.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: TerravaColors.onSurfaceVariant),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(onPressed: _report, child: const Text('Report')),
                    TextButton(onPressed: _block, child: const Text('Block')),
                  ],
                ),
              ],
            ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              'Profile no longer up',
              style: TextStyle(color: TerravaColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final verified = status == 'VERIFIED';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: verified
            ? TerravaColors.secondaryContainer
            : TerravaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        roommateVerificationLabel(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: verified
              ? TerravaColors.onSecondaryContainer
              : TerravaColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name});

  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 42,
      backgroundColor: TerravaColors.surfaceContainer,
      backgroundImage: url == null ? null : CachedNetworkImageProvider(url!),
      child: url == null
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            )
          : null,
    );
  }
}
