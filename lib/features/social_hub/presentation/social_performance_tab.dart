import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/social_hub/data/social_repository.dart';
import 'package:terrava/features/social_hub/providers/social_hub_providers.dart';

class SocialPerformanceTab extends ConsumerWidget {
  const SocialPerformanceTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pubs = ref.watch(socialPublicationsProvider);

    return pubs.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (items) {
        final posts = items.expand((p) => p.posts).toList();
        if (posts.isEmpty) {
          return const Center(
            child: Text(
              'Performance metrics appear after posts are published through Terrava.',
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return Card(
              child: FutureBuilder(
                future: ref
                    .read(socialRepositoryProvider)
                    .getAnalytics(post.id),
                builder: (context, snapshot) {
                  final analytics = snapshot.data;
                  return ListTile(
                    title: Text('${post.platform} · ${post.accountName ?? ''}'),
                    subtitle: snapshot.connectionState != ConnectionState.done
                        ? const Text('Loading metrics…')
                        : analytics == null
                        ? Text('${snapshot.error}')
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (analytics.unavailableReason != null)
                                Text(
                                  analytics.unavailableReason!,
                                  style: TextStyle(
                                    color: TerravaColors.onSurfaceVariant,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                children: analytics.metrics.entries.map((e) {
                                  final label = e.key;
                                  final value = e.value;
                                  return Chip(
                                    label: Text(
                                      value == null
                                          ? '$label: unavailable'
                                          : '$label: $value',
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Unavailable means the platform did not provide the metric — not zero.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
