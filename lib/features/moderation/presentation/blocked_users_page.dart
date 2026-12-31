import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/messaging/providers/conversations_provider.dart';
import 'package:terrava/features/moderation/data/moderation_repository.dart';
import 'package:terrava/features/moderation/presentation/moderation_actions.dart';

final blockedUsersProvider = FutureProvider.autoDispose<List<BlockedUser>>(
  (ref) => ref.read(moderationRepositoryProvider).listBlocked(),
);

class BlockedUsersPage extends ConsumerWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocked = ref.watch(blockedUsersProvider);

    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Blocked people'),
      ),
      body: blocked.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(error.toString(), textAlign: TextAlign.center),
          ),
        ),
        data: (users) {
          if (users.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'You haven’t blocked anyone. You can block someone from '
                  'their chat or profile.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TerravaColors.onSurfaceVariant),
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: users.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: user.profileImageUrl == null
                      ? null
                      : CachedNetworkImageProvider(user.profileImageUrl!),
                  child: user.profileImageUrl == null
                      ? Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                        )
                      : null,
                ),
                title: Text(user.name),
                trailing: TextButton(
                  onPressed: () async {
                    final done = await unblockUser(
                      context,
                      ref,
                      userId: user.userId,
                      name: user.name,
                    );
                    if (done) {
                      ref.invalidate(blockedUsersProvider);
                      ref.read(conversationsProvider.notifier).refresh();
                    }
                  },
                  child: const Text('Unblock'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
