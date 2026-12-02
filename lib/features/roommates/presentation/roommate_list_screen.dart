import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/messaging/data/messaging_repository.dart';
import 'package:terrava/features/messaging/providers/conversations_provider.dart';
import 'package:terrava/features/roommates/data/roommate_models.dart';
import 'package:terrava/features/roommates/data/roommate_repository.dart';
import 'package:terrava/features/roommates/presentation/roommate_formatters.dart';

const _swipeThreshold = 120.0;

@RoutePage()
class RoommateListScreen extends ConsumerStatefulWidget {
  const RoommateListScreen({super.key});

  @override
  ConsumerState<RoommateListScreen> createState() => _RoommateListScreenState();
}

class _RoommateListScreenState extends ConsumerState<RoommateListScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  final List<RoommateCard> _items = [];
  final Set<String> _pending = {};
  MyRoommateProfile? _mine;
  String? _nextCursor;
  Offset _drag = Offset.zero;
  Offset _dragFrom = Offset.zero;
  Offset _dragTo = Offset.zero;
  var _loading = true;
  var _loadingMore = false;
  var _mineLoaded = false;
  var _settling = false;
  var _armedHaptic = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _motion =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 320),
        )..addListener(() {
          if (!mounted) {
            return;
          }
          final t = Curves.easeOutCubic.transform(_motion.value);
          setState(() => _drag = Offset.lerp(_dragFrom, _dragTo, t)!);
        });
    _reload();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  bool _canSwipe() {
    final signedIn = ref.read(authSessionProvider).asData?.value != null;
    return signedIn && _mine != null && _mine!.isLive;
  }

  String? _gateCopy(bool signedIn) {
    if (!_mineLoaded) {
      return null;
    }
    if (!signedIn) {
      return 'Sign in and publish a profile to match.';
    }
    if (_mine == null) {
      return 'Create your profile to start matching.';
    }
    if (!_mine!.isLive) {
      return 'Your profile is hidden. Publish it to match.';
    }
    return null;
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(roommateRepositoryProvider);
      final signedIn = ref.read(authSessionProvider).asData?.value != null;
      final page = await repo.list();
      final mine = signedIn ? await repo.fetchMine() : null;
      if (!mounted) {
        return;
      }
      setState(() {
        _items
          ..clear()
          ..addAll(page.items.where((item) => !_pending.contains(item.userId)));
        _nextCursor = page.nextCursor;
        _mine = mine;
        _mineLoaded = true;
        _loading = false;
        _drag = Offset.zero;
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

  Future<void> _loadMore() async {
    final cursor = _nextCursor;
    if (_loadingMore || cursor == null) {
      return;
    }
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(roommateRepositoryProvider)
          .list(cursor: cursor);
      if (!mounted) {
        return;
      }
      setState(() {
        for (final item in page.items) {
          final known =
              _pending.contains(item.userId) ||
              _items.any((existing) => existing.userId == item.userId);
          if (!known) {
            _items.add(item);
          }
        }
        _nextCursor = page.nextCursor;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _loadingMore = false);
      }
    }
  }

  void _prefetch() {
    if (_items.length <= 2) {
      _loadMore();
    }
  }

  Future<void> _animateTo(Offset target) {
    _dragFrom = _drag;
    _dragTo = target;
    return _motion.forward(from: 0);
  }

  Future<void> _openEditor() async {
    final signedIn = ref.read(authSessionProvider).asData?.value != null;
    if (!signedIn) {
      final ok = await context.router.push<bool>(
        SignInRoute(intent: 'roommate'),
      );
      if (ok != true || !mounted) {
        return;
      }
    }
    await context.router.push(const RoommateEditorRoute());
    if (mounted) {
      await _reload();
    }
  }

  Future<void> _promptReady() async {
    final signedIn = ref.read(authSessionProvider).asData?.value != null;
    if (!signedIn) {
      final ok = await context.router.push<bool>(
        SignInRoute(intent: 'roommate'),
      );
      if (ok == true && mounted) {
        await _reload();
      }
      return;
    }

    final hidden = _mine != null && !_mine!.isLive;
    if (!mounted) {
      return;
    }
    final open = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(hidden ? 'Profile is hidden' : 'Create your profile'),
          content: Text(
            hidden
                ? 'Publish your roommate profile to start matching.'
                : 'Add a roommate profile so people can match with you.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(hidden ? 'Update' : 'Create'),
            ),
          ],
        );
      },
    );
    if (open == true && mounted) {
      await context.router.push(const RoommateEditorRoute());
      if (mounted) {
        await _reload();
      }
    }
  }

  Future<void> _commit({required bool like}) async {
    if (_settling || _items.isEmpty) {
      return;
    }
    if (!_canSwipe()) {
      await _animateTo(Offset.zero);
      if (mounted) {
        await _promptReady();
      }
      return;
    }

    final target = _items.first;
    setState(() => _settling = true);
    final width = MediaQuery.sizeOf(context).width;
    await _animateTo(Offset(like ? width : -width, 48));
    if (!mounted) {
      return;
    }
    _motion.stop();
    setState(() {
      _pending.add(target.userId);
      _items.removeWhere((item) => item.userId == target.userId);
      _drag = Offset.zero;
      _settling = false;
      _armedHaptic = false;
    });
    _prefetch();

    final reason = like ? null : await _askPassReason(target.name);
    if (!mounted) {
      return;
    }

    try {
      final result = await ref
          .read(roommateRepositoryProvider)
          .swipe(userId: target.userId, like: like, reason: reason);
      if (!mounted) {
        return;
      }
      setState(() => _pending.remove(target.userId));
      if (result.matched) {
        unawaited(ref.read(conversationsProvider.notifier).refresh());
        await _celebrate(target);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _pending.remove(target.userId);
        final missing = !_items.any((item) => item.userId == target.userId);
        if (missing) {
          _items.insert(0, target);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException
                ? error.message
                : like
                ? 'Could not save that match'
                : 'Could not pass on this profile',
          ),
        ),
      );
    }
  }

  Future<String?> _askPassReason(String name) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TerravaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => _PassReasonSheet(name: name),
    );
  }

  Future<void> _celebrate(RoommateCard card) async {
    final message = await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: TerravaColors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RoundPhoto(
                  url: card.profileImageUrl,
                  name: card.name,
                  radius: 42,
                ),
                const SizedBox(height: 16),
                Text(
                  "It's a match",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You and ${card.name} both swiped right.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TerravaColors.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: TerravaColors.secondary,
                    foregroundColor: TerravaColors.onSecondary,
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Message'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Keep swiping'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (message == true && mounted) {
      await _openChat(card.userId);
    }
  }

  Future<void> _openChat(String userId) async {
    try {
      final conversation = await ref
          .read(messagingRepositoryProvider)
          .startRoommateConversation(userId);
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
            error is ApiException ? error.message : 'Could not open the chat',
          ),
        ),
      );
    }
  }

  Future<void> _openProfile(RoommateCard card) async {
    if (_settling || _drag.distance > 10) {
      return;
    }
    final reported = await context.router.push<bool>(
      RoommateProfileRoute(userId: card.userId),
    );
    if (reported == true && mounted) {
      setState(() {
        _items.removeWhere((item) => item.userId == card.userId);
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_settling || _items.isEmpty) {
      return;
    }
    _motion.stop();
    setState(() {
      _drag += details.delta;
      final crossed = _drag.dx.abs() >= _swipeThreshold;
      if (crossed && !_armedHaptic) {
        HapticFeedback.selectionClick();
      }
      _armedHaptic = crossed;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_settling || _items.isEmpty) {
      return;
    }
    final velocity = details.velocity.pixelsPerSecond.dx;
    final fling = velocity.abs() > 900;
    final like =
        _drag.dx > _swipeThreshold || (fling && velocity > 0 && _drag.dx > 36);
    final pass =
        _drag.dx < -_swipeThreshold ||
        (fling && velocity < 0 && _drag.dx < -36);
    if (like) {
      _commit(like: true);
    } else if (pass) {
      _commit(like: false);
    } else {
      _armedHaptic = false;
      _animateTo(Offset.zero);
    }
  }

  String get _editorLabel {
    if (!_mineLoaded || _mine == null) {
      return 'Create your profile';
    }
    if (_mine!.isLive) {
      return 'Edit your profile';
    }
    return 'Your profile is hidden';
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authSessionProvider).asData?.value != null;
    final gate = _gateCopy(signedIn);
    final progress = (_drag.dx.abs() / _swipeThreshold)
        .clamp(0.0, 1.0)
        .toDouble();

    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Roommates'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    TextButton(onPressed: _reload, child: const Text('Retry')),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                if (gate != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Material(
                      color: TerravaColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: _promptReady,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person_add_alt_1,
                                size: 18,
                                color: TerravaColors.onSecondaryContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  gate,
                                  style: TextStyle(
                                    color: TerravaColors.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: _items.isEmpty
                      ? const _EmptyDeck()
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: SizedBox.expand(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                if (_items.length > 2)
                                  Positioned.fill(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        0,
                                        16,
                                        0,
                                      ),
                                      child: _ProfileCard(card: _items[2]),
                                    ),
                                  ),
                                if (_items.length > 1)
                                  Positioned.fill(
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        8 * (1 - progress),
                                        10 * (1 - progress),
                                        8 * (1 - progress),
                                        0,
                                      ),
                                      child: Transform.scale(
                                        alignment: Alignment.topCenter,
                                        scale: 0.96 + (0.04 * progress),
                                        child: _ProfileCard(card: _items[1]),
                                      ),
                                    ),
                                  ),
                                Positioned.fill(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onPanUpdate: _onPanUpdate,
                                    onPanEnd: _onPanEnd,
                                    onTap: () => _openProfile(_items.first),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 22),
                                      child: Transform.translate(
                                        offset: _drag,
                                        child: Transform.rotate(
                                          angle: (_drag.dx / 900)
                                              .clamp(-0.28, 0.28)
                                              .toDouble(),
                                          alignment: Alignment.bottomCenter,
                                          child: _ProfileCard(
                                            card: _items.first,
                                            likeOpacity:
                                                (_drag.dx / _swipeThreshold)
                                                    .clamp(0.0, 1.0)
                                                    .toDouble(),
                                            passOpacity:
                                                (-_drag.dx / _swipeThreshold)
                                                    .clamp(0.0, 1.0)
                                                    .toDouble(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (_loadingMore)
                                  const Positioned(
                                    top: 0,
                                    left: 22,
                                    right: 0,
                                    child: IgnorePointer(
                                      child: LinearProgressIndicator(
                                        minHeight: 2,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                ),
                if (_items.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _RoundAction(
                          tooltip: 'Pass',
                          icon: Icons.close,
                          foreground: TerravaColors.error,
                          background: TerravaColors.errorContainer,
                          onPressed: _settling
                              ? null
                              : () => _commit(like: false),
                        ),
                        const SizedBox(width: 28),
                        _RoundAction(
                          tooltip: 'Match',
                          icon: Icons.favorite,
                          foreground: TerravaColors.onSecondary,
                          background: TerravaColors.secondary,
                          onPressed: _settling
                              ? null
                              : () => _commit(like: true),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Swipe right to match, left to pass',
                      style: TextStyle(
                        fontSize: 12,
                        color: TerravaColors.outline,
                      ),
                    ),
                  ),
                ],
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _openEditor,
            style: FilledButton.styleFrom(
              backgroundColor: TerravaColors.primary,
              foregroundColor: TerravaColors.onPrimary,
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            child: Text(_editorLabel),
          ),
        ),
      ),
    );
  }
}

class _EmptyDeck extends StatelessWidget {
  const _EmptyDeck();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.style_outlined, size: 42, color: TerravaColors.outline),
          SizedBox(height: 12),
          Text(
            'No roommates to swipe right now',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          SizedBox(height: 8),
          Text(
            'New profiles show up here. People you pass stay off your deck.',
            textAlign: TextAlign.center,
            style: TextStyle(color: TerravaColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.tooltip,
    required this.icon,
    required this.foreground,
    required this.background,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color foreground;
  final Color background;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: TerravaColors.surfaceContainer,
        fixedSize: const Size(68, 68),
      ),
      icon: Icon(icon, size: 30),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.card,
    this.likeOpacity = 0,
    this.passOpacity = 0,
  });

  final RoommateCard card;
  final double likeOpacity;
  final double passOpacity;

  @override
  Widget build(BuildContext context) {
    final bio = card.bio?.trim();
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _CardPhoto(url: card.profileImageUrl, name: card.name),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00000000),
                    Color(0x33000000),
                    Color(0xE6000000),
                  ],
                  stops: [0.38, 0.62, 1],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${roommateRoleLabel(card.role)} · ${roommatePlaceLine(role: card.role, area: card.area, radiusKm: card.radiusKm)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    roommateAmountLabel(
                      role: card.role,
                      amount: card.monthlyAmount,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Move-in ${formatRoommateMoveIn(card.moveInMonth)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  if (bio != null && bio.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      bio,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.3,
                      ),
                    ),
                  ],
                  if (card.listing != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        card.listing!.city == null
                            ? card.listing!.title
                            : '${card.listing!.title} · ${card.listing!.city}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if (card.verificationStatus == 'VERIFIED') ...[
                    const SizedBox(height: 8),
                    Text(
                      'Verified',
                      style: TextStyle(
                        color: TerravaColors.secondaryFixed,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              top: 24,
              left: 20,
              child: Opacity(
                opacity: likeOpacity,
                child: _Stamp(
                  label: 'MATCH',
                  color: TerravaColors.secondaryFixed,
                  angle: -0.18,
                ),
              ),
            ),
            Positioned(
              top: 24,
              right: 20,
              child: Opacity(
                opacity: passOpacity,
                child: const _Stamp(
                  label: 'PASS',
                  color: Color(0xFFFFB4AB),
                  angle: 0.18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.label, required this.color, required this.angle});

  final String label;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}

class _CardPhoto extends StatelessWidget {
  const _CardPhoto({required this.url, required this.name});

  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return _PhotoFallback(name: name);
    }
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      placeholder: (_, _) => _PhotoFallback(name: name),
      errorWidget: (_, _, _) => _PhotoFallback(name: name),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return ColoredBox(
      color: TerravaColors.primaryContainer,
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 96,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _RoundPhoto extends StatelessWidget {
  const _RoundPhoto({
    required this.url,
    required this.name,
    required this.radius,
  });

  final String? url;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: TerravaColors.primaryContainer,
      backgroundImage: url == null || url!.isEmpty
          ? null
          : CachedNetworkImageProvider(url!),
      child: url == null || url!.isEmpty
          ? Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

class _PassReasonSheet extends StatefulWidget {
  const _PassReasonSheet({required this.name});

  final String name;

  @override
  State<_PassReasonSheet> createState() => _PassReasonSheetState();
}

class _PassReasonSheetState extends State<_PassReasonSheet> {
  final _controller = TextEditingController();
  static const _suggestions = ['Budget', 'Location', 'Timing', 'Not a fit'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _choose(String label) {
    setState(() {
      final next = _controller.text == label ? '' : label;
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: TerravaColors.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pass on ${widget.name}?',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'A reason is optional. Only you see it.',
                style: TextStyle(color: TerravaColors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final suggestion in _suggestions)
                    _ReasonChip(
                      label: suggestion,
                      selected: _controller.text == suggestion,
                      onTap: () => _choose(suggestion),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                maxLength: 280,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Add your own reason',
                  filled: true,
                  fillColor: TerravaColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(''),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('No reason'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          Navigator.of(context).pop(_controller.text.trim()),
                      style: FilledButton.styleFrom(
                        backgroundColor: TerravaColors.primary,
                        foregroundColor: TerravaColors.onPrimary,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Pass'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? TerravaColors.primary : TerravaColors.surfaceContainer,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected
                  ? TerravaColors.onPrimary
                  : TerravaColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
