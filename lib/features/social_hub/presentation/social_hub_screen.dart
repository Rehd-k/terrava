import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/social_hub/data/social_models.dart';
import 'package:terrava/features/social_hub/presentation/social_accounts_tab.dart';
import 'package:terrava/features/social_hub/presentation/social_performance_tab.dart';
import 'package:terrava/features/social_hub/presentation/social_posts_tab.dart';
import 'package:terrava/features/social_hub/providers/social_hub_providers.dart';

@RoutePage()
class SocialHubScreen extends ConsumerStatefulWidget {
  const SocialHubScreen({super.key, this.listingId});

  final String? listingId;

  @override
  ConsumerState<SocialHubScreen> createState() => _SocialHubScreenState();
}

class _SocialHubScreenState extends ConsumerState<SocialHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    if (widget.listingId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.router.push(
          SocialComposerRoute(listingId: widget.listingId!),
        );
      });
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        title: const Text('Social Hub'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Accounts'),
            Tab(text: 'Publish'),
            Tab(text: 'Posts'),
            Tab(text: 'Performance'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Create & Publish',
            onPressed: () => context.router.push(SocialComposerRoute()),
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          SocialAccountsTab(onConnected: () {
            ref.invalidate(socialAccountsProvider);
          }),
          _PublishLaunchTab(
            onOpenComposer: () => context.router.push(SocialComposerRoute()),
          ),
          const SocialPostsTab(),
          const SocialPerformanceTab(),
        ],
      ),
    );
  }
}

class _PublishLaunchTab extends ConsumerWidget {
  const _PublishLaunchTab({required this.onOpenComposer});

  final VoidCallback onOpenComposer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(socialAccountsProvider);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Create & Publish',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Select an approved listing, prepare media, generate platform-specific captions, and publish to your connected accounts.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: TerravaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        accounts.when(
          data: (list) {
            if (list.isEmpty) {
              return const Text(
                'Connect at least one Facebook Page, Instagram Professional, or TikTok account first.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${list.length} connected account(s) ready'),
                const SizedBox(height: 12),
                ...list.map(
                  (a) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: _AccountAvatar(account: a),
                    title: Text(a.displayName),
                    subtitle: Text('${a.platform} · ${a.status}'),
                  ),
                ),
              ],
            );
          },
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('$e'),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onOpenComposer,
          icon: const Icon(Icons.campaign_outlined),
          label: const Text('Open publishing composer'),
        ),
      ],
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar({required this.account});

  final SocialAccount account;

  @override
  Widget build(BuildContext context) {
    final url = account.avatarUrl;
    if (url == null || url.isEmpty) {
      return CircleAvatar(child: Text(account.platform.substring(0, 1)));
    }
    return CircleAvatar(
      backgroundImage: CachedNetworkImageProvider(url),
    );
  }
}
