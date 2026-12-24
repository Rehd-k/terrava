import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/social_hub/data/social_models.dart';
import 'package:terrava/features/social_hub/data/social_repository.dart';
import 'package:terrava/features/social_hub/providers/social_hub_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialPostsTab extends ConsumerWidget {
  const SocialPostsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pubs = ref.watch(socialPublicationsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(socialPublicationsProvider),
      child: pubs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ListView(
          children: [
            Padding(padding: const EdgeInsets.all(24), child: Text('$e')),
          ],
        ),
        data: (items) {
          if (items.isEmpty) {
            return ListView(
              children: const [
                SizedBox(height: 80),
                Icon(Icons.campaign_outlined, size: 48),
                SizedBox(height: 12),
                Center(
                  child: Text(
                    'No posts yet. Publish a listing from Create & Publish.',
                  ),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final pub = items[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (pub.listingImageUrl != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: pub.listingImageUrl!,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                              ),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pub.listingTitle,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  pub.status,
                                  style: TextStyle(
                                    color: TerravaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...pub.posts.map(
                        (post) => _PostTile(
                          post: post,
                          onRetry: () async {
                            await ref
                                .read(socialRepositoryProvider)
                                .retryPost(post.id);
                            ref.invalidate(socialPublicationsProvider);
                          },
                          onMarkManual: () async {
                            await ref
                                .read(socialRepositoryProvider)
                                .markManual(post.id);
                            ref.invalidate(socialPublicationsProvider);
                          },
                          onDelete: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete social post?'),
                                content: const Text(
                                  'This deletes the post on the social platform when supported. It does not delete your Terrava property listing.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (ok != true) return;
                            await ref
                                .read(socialRepositoryProvider)
                                .deletePost(post.id);
                            ref.invalidate(socialPublicationsProvider);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _PostTile extends StatelessWidget {
  const _PostTile({
    required this.post,
    required this.onRetry,
    required this.onMarkManual,
    required this.onDelete,
  });

  final SocialPlatformPostSummary post;
  final VoidCallback onRetry;
  final VoidCallback onMarkManual;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${post.platform} · ${post.status}'),
      subtitle: Text(
        [
          if (post.accountName != null) post.accountName!,
          post.caption,
          if (post.errorMessage != null) 'Error: ${post.errorMessage}',
        ].join('\n'),
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: true,
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          switch (value) {
            case 'open':
              if (post.externalUrl != null) {
                await launchUrl(
                  Uri.parse(post.externalUrl!),
                  mode: LaunchMode.externalApplication,
                );
              }
            case 'retry':
              onRetry();
            case 'manual':
              onMarkManual();
            case 'delete':
              onDelete();
          }
        },
        itemBuilder: (context) => [
          if (post.externalUrl != null)
            const PopupMenuItem(value: 'open', child: Text('View post')),
          if (post.status == 'FAILED')
            const PopupMenuItem(value: 'retry', child: Text('Retry')),
          if (post.channel.contains('MANUAL'))
            const PopupMenuItem(
              value: 'manual',
              child: Text('Mark manually published'),
            ),
          const PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }
}
