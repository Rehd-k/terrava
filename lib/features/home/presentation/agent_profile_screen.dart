import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/home/presentation/home_format.dart';
import 'package:terrava/features/home/providers/home_providers.dart';
import 'package:terrava/features/listings/presentation/listing_formatters.dart';
import 'package:terrava/features/moderation/data/moderation_repository.dart';
import 'package:terrava/features/moderation/presentation/moderation_actions.dart';

@RoutePage()
class AgentProfileScreen extends ConsumerWidget {
  const AgentProfileScreen({super.key, @PathParam('id') required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(agentProfileProvider(id));
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        title: const Text('Agent'),
        actions: [
          if (ref.watch(authSessionProvider).asData?.value?.id != id)
            PopupMenuButton<String>(
              onSelected: (action) async {
                final name = profile.asData?.value.agent.name ?? 'this agent';
                if (action == 'report') {
                  await showReportSheet(
                    context,
                    ref,
                    target: ReportTarget.user,
                    targetId: id,
                    title: 'Report $name',
                  );
                } else {
                  await confirmAndBlock(context, ref, userId: id, name: name);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'report', child: Text('Report')),
                PopupMenuItem(value: 'block', child: Text('Block')),
              ],
            ),
        ],
      ),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (data) {
          final agent = data.agent;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: TerravaColors.surfaceContainer,
                    backgroundImage: agent.profileImageUrl == null
                        ? null
                        : CachedNetworkImageProvider(agent.profileImageUrl!),
                    child: agent.profileImageUrl == null
                        ? const Icon(Icons.person_outline)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          agent.name,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${agent.yearsOnPlatform} on Terra',
                          style: TextStyle(
                            color: TerravaColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          formatListingCount(agent.listingCount),
                          style: TextStyle(
                            color: TerravaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Listings',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (data.listings.isEmpty)
                Text(
                  'No live listings yet.',
                  style: TextStyle(color: TerravaColors.onSurfaceVariant),
                ),
              for (final listing in data.listings) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: listing.thumbnailUrl == null
                          ? ColoredBox(color: TerravaColors.surfaceContainer)
                          : CachedNetworkImage(
                              imageUrl: listing.thumbnailUrl!,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  title: Text(listing.title),
                  subtitle: Text(
                    '${listing.city ?? 'Nearby'} · ${formatListingPrice(price: listing.price, currency: listing.currency, transactionType: listing.transactionType, pricePeriod: listing.pricePeriod)}',
                  ),
                  onTap: () => context.router.root.push(
                    ListingDetailRoute(id: listing.id),
                  ),
                ),
                const Divider(height: 1),
              ],
            ],
          );
        },
      ),
    );
  }
}
