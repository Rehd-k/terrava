import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/admin/providers/admin_providers.dart';
import 'package:terrava/features/roommates/data/roommate_models.dart';
import 'package:terrava/features/roommates/data/roommate_repository.dart';
import 'package:terrava/features/roommates/presentation/roommate_formatters.dart';

@RoutePage()
class AdminRoommateReportsScreen extends ConsumerWidget {
  const AdminRoommateReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(adminRoommateReportsProvider);
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Reported roommates'),
      ),
      body: queue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error.toString(), textAlign: TextAlign.center),
              TextButton(
                onPressed: () => ref.invalidate(adminRoommateReportsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No open roommate reports'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              return Material(
                color: TerravaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    '${roommateRoleLabel(item.role)} · ${item.area}\n${item.openReportCount} open',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await context.router.push(
                      AdminRoommateReportRoute(userId: item.userId),
                    );
                    ref.invalidate(adminRoommateReportsProvider);
                    ref.invalidate(adminStatsProvider);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

@RoutePage()
class AdminRoommateReportScreen extends ConsumerWidget {
  const AdminRoommateReportScreen({
    super.key,
    @PathParam('userId') required this.userId,
  });

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(adminRoommateReportProvider(userId));
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Roommate report'),
      ),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (item) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              item.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${roommateRoleLabel(item.role)} · ${item.area}',
              style: TextStyle(color: TerravaColors.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text(item.status == 'LIVE' ? 'Live' : 'Hidden'),
            const SizedBox(height: 16),
            for (final entry in item.reports) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(roommateReportLabel(entry.reason)),
                subtitle: Text(
                  entry.dismissedAt == null
                      ? entry.reporterName
                      : '${entry.reporterName} · dismissed',
                ),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: item.openReportCount == 0
                  ? null
                  : () => _dismiss(context, ref, item),
              child: const Text('Dismiss reports'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: item.status == 'LIVE'
                  ? () => _takeDown(context, ref, item)
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: TerravaColors.primary,
                foregroundColor: TerravaColors.onPrimary,
              ),
              child: const Text('Take down'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _dismiss(
    BuildContext context,
    WidgetRef ref,
    AdminRoommateReport item,
  ) async {
    try {
      await ref.read(roommateRepositoryProvider).dismissReports(item.userId);
      ref.invalidate(adminRoommateReportProvider(userId));
      ref.invalidate(adminRoommateReportsProvider);
      ref.invalidate(adminStatsProvider);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Could not dismiss',
          ),
        ),
      );
    }
  }

  Future<void> _takeDown(
    BuildContext context,
    WidgetRef ref,
    AdminRoommateReport item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Take this profile down?'),
        content: const Text(
          'It leaves the list for everyone. The owner can publish it again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Take down'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref.read(roommateRepositoryProvider).adminTakeDown(item.userId);
      ref.invalidate(adminRoommateReportProvider(userId));
      ref.invalidate(adminRoommateReportsProvider);
      ref.invalidate(adminStatsProvider);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Could not take down',
          ),
        ),
      );
    }
  }
}
