import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/social_hub/data/social_models.dart';
import 'package:terrava/features/social_hub/data/social_repository.dart';
import 'package:terrava/features/social_hub/presentation/social_guide_sheet.dart';
import 'package:terrava/features/social_hub/providers/social_hub_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialAccountsTab extends ConsumerWidget {
  const SocialAccountsTab({super.key, required this.onConnected});

  final VoidCallback onConnected;

  static const platforms = ['FACEBOOK', 'INSTAGRAM', 'TIKTOK'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(socialAccountsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(socialAccountsProvider),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Connected accounts',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Terrava never asks for your social media passwords. Connections use official OAuth.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: TerravaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ...platforms.map((platform) {
            return accountsAsync.when(
              data: (accounts) {
                final forPlatform =
                    accounts.where((a) => a.platform == platform).toList();
                return _PlatformCard(
                  platform: platform,
                  accounts: forPlatform,
                  onGuide: () => showSocialGuideSheet(context, ref, platform),
                  onConnect: () => _connect(context, ref, platform),
                  onDisconnect: (id) => _disconnect(context, ref, id),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('$e'),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _connect(
    BuildContext context,
    WidgetRef ref,
    String platform,
  ) async {
    try {
      final url = await ref.read(socialRepositoryProvider).startOAuth(platform);
      final uri = Uri.parse(url);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open authorization page')),
        );
        return;
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Complete authorization in the browser, then pull to refresh accounts.',
            ),
          ),
        );
      }
      onConnected();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _disconnect(
    BuildContext context,
    WidgetRef ref,
    String accountId,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect account?'),
        content: const Text(
          'Stored OAuth credentials for this account will be removed. Existing published posts stay on the social platform.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(socialRepositoryProvider).disconnect(accountId);
    ref.invalidate(socialAccountsProvider);
  }
}

class _PlatformCard extends StatelessWidget {
  const _PlatformCard({
    required this.platform,
    required this.accounts,
    required this.onGuide,
    required this.onConnect,
    required this.onDisconnect,
  });

  final String platform;
  final List<SocialAccount> accounts;
  final VoidCallback onGuide;
  final VoidCallback onConnect;
  final ValueChanged<String> onDisconnect;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconFor(platform), color: TerravaColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _labelFor(platform),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(onPressed: onGuide, child: const Text('Guide')),
              ],
            ),
            const SizedBox(height: 8),
            if (accounts.isEmpty)
              Text(
                'Not connected',
                style: TextStyle(color: TerravaColors.onSurfaceVariant),
              )
            else
              ...accounts.map(
                (account) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundImage: account.avatarUrl != null
                        ? CachedNetworkImageProvider(account.avatarUrl!)
                        : null,
                    child: account.avatarUrl == null
                        ? Text(account.displayName.substring(0, 1))
                        : null,
                  ),
                  title: Text(account.displayName),
                  subtitle: Text(
                    [
                      account.accountType ?? 'Account',
                      account.status,
                      if (account.lastCheckedAt != null)
                        'Checked ${account.lastCheckedAt}',
                    ].join(' · '),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'reconnect') onConnect();
                      if (value == 'disconnect') onDisconnect(account.id);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'reconnect',
                        child: Text('Reconnect'),
                      ),
                      PopupMenuItem(
                        value: 'disconnect',
                        child: Text('Disconnect'),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonal(
                onPressed: onConnect,
                child: Text(accounts.isEmpty ? 'Connect' : 'Connect another'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String platform) {
    return switch (platform) {
      'FACEBOOK' => Icons.facebook,
      'INSTAGRAM' => Icons.camera_alt_outlined,
      'TIKTOK' => Icons.music_note,
      _ => Icons.share,
    };
  }

  String _labelFor(String platform) {
    return switch (platform) {
      'FACEBOOK' => 'Facebook Pages',
      'INSTAGRAM' => 'Instagram Professional',
      'TIKTOK' => 'TikTok',
      _ => platform,
    };
  }
}
