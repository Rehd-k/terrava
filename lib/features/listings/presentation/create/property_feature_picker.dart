import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/listings/data/property_features.dart';
import 'package:terrava/features/listings/providers/create_listing_controller.dart';

class PropertyFeaturePicker extends ConsumerWidget {
  const PropertyFeaturePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(createListingProvider);
    final notifier = ref.read(createListingProvider.notifier);
    final popularIds =
        popularFeatureIds[draft.propertyType] ?? popularFeatureIds['OTHER']!;
    final popular = [
      for (final id in popularIds)
        if (featureById(id) != null) featureById(id)!,
    ];
    final extras = [
      for (final raw in draft.amenities)
        if (!popularIds.contains(resolveFeature(raw).id)) raw,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.interests_outlined, size: 20),
            const SizedBox(width: 6),
            Text(
              'Features',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Tap to add. Open the full list to choose more.',
          style: TextStyle(color: TerravaColors.onSurfaceVariant, height: 1.4),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final feature in popular)
              _FeatureChip(
                icon: feature.icon,
                label: feature.label,
                selected: amenitySelected(draft.amenities, feature.id),
                onTap: () => notifier.toggleAmenity(feature.id),
              ),
          ],
        ),
        if (extras.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            'Added',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: TerravaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final raw in extras)
                _FeatureChip(
                  icon: resolveFeature(raw).icon,
                  label: resolveFeature(raw).label,
                  selected: true,
                  onTap: () => notifier.toggleAmenity(raw),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _openCatalog(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Add more'),
        ),
      ],
    );
  }

  Future<void> _openCatalog(BuildContext context, WidgetRef ref) async {
    final type = ref.read(createListingProvider).propertyType;
    final popularIds = popularFeatureIds[type] ?? popularFeatureIds['OTHER']!;
    final groups = <String, List<PropertyFeature>>{};
    for (final feature in featuresFor(type)) {
      if (popularIds.contains(feature.id)) continue;
      groups.putIfAbsent(feature.group, () => []).add(feature);
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TerravaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.86,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: TerravaColors.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Add features',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ),
              ),
              Expanded(
                child: Consumer(
                  builder: (context, ref, _) {
                    final selected = ref.watch(createListingProvider).amenities;
                    final notifier = ref.read(createListingProvider.notifier);
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      children: [
                        for (final entry in groups.entries) ...[
                          Text(
                            entry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final feature in entry.value)
                                _FeatureChip(
                                  icon: feature.icon,
                                  label: feature.label,
                                  selected: amenitySelected(
                                    selected,
                                    feature.id,
                                  ),
                                  onTap: () => notifier.toggleAmenity(feature.id),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? TerravaColors.onSecondaryContainer
        : TerravaColors.onSurface;
    return Material(
      color: selected
          ? TerravaColors.secondaryContainer
          : TerravaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
