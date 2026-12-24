import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/features/social_hub/providers/social_hub_providers.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showSocialGuideSheet(
  BuildContext context,
  WidgetRef ref,
  String platform,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, controller) {
          final guideAsync = ref.watch(socialGuideProvider(platform));
          return guideAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (guide) {
              return ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Text(
                    guide.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(guide.summary),
                  const SizedBox(height: 16),
                  Text(
                    'Permissions requested',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: guide.permissions
                        .map((p) => Chip(label: Text(p)))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Steps',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...guide.steps.asMap().entries.map((entry) {
                    final step = entry.value;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(child: Text('${entry.key + 1}')),
                      title: Text(step.title),
                      subtitle: Text(step.body),
                      trailing: step.linkUrl == null
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.open_in_new),
                              onPressed: () => launchUrl(
                                Uri.parse(step.linkUrl!),
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                    );
                  }),
                  if (guide.troubleshooting.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Troubleshooting',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ...guide.troubleshooting.map(
                      (item) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.title),
                        subtitle: Text(item.body),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'Tutorial video: add a hosted walkthrough URL in the connection guide configuration when available.',
                  ),
                ],
              );
            },
          );
        },
      );
    },
  );
}
