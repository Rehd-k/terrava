import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/search_history/data/search_history_repository.dart';
import 'package:terrava/features/search_history/providers/search_history_provider.dart';

/// Recent searches shown while [focusNode] has focus.
class RecentSearchesPanel extends ConsumerWidget {
  const RecentSearchesPanel({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSelected,
    this.margin = const EdgeInsets.only(top: 8),
    this.maxHeight = 280,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSelected;
  final EdgeInsetsGeometry margin;
  final double maxHeight;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await action();
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Could not update search history')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history =
        ref.watch(searchHistoryProvider).asData?.value ??
        const <SearchHistoryItem>[];

    return ListenableBuilder(
      listenable: Listenable.merge([focusNode, controller]),
      builder: (context, _) {
        if (!focusNode.hasFocus) return const SizedBox.shrink();
        final typed = normalizeSearchQuery(controller.text);
        final items = typed.isEmpty
            ? history
            : history.where((item) => item.query.contains(typed)).toList();
        if (items.isEmpty) return const SizedBox.shrink();

        final notifier = ref.read(searchHistoryProvider.notifier);
        return TextFieldTapRegion(
          child: Padding(
            padding: margin,
            child: Material(
              color: TerravaColors.surfaceContainerLowest,
              elevation: 6,
              shadowColor: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Recent searches',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: TerravaColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _run(context, notifier.clear),
                            child: const Text('Clear all'),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(bottom: 4),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.only(
                              left: 16,
                              right: 4,
                            ),
                            leading: Icon(
                              Icons.history,
                              size: 20,
                              color: TerravaColors.outline,
                            ),
                            title: Text(
                              item.query,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: TerravaColors.onSurface,
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: 'Remove search',
                              icon: Icon(
                                Icons.close,
                                size: 18,
                                color: TerravaColors.outline,
                              ),
                              onPressed: () =>
                                  _run(context, () => notifier.remove(item)),
                            ),
                            onTap: () {
                              controller.text = item.query;
                              focusNode.unfocus();
                              onSelected(item.query);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
