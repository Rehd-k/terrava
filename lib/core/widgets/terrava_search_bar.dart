import 'package:flutter/material.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/core/widgets/terrava_logo.dart';

class TerravaSearchBar extends StatelessWidget {
  const TerravaSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onLocate,
    required this.onFilter,
    required this.onSubmit,
    this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onLocate;
  final VoidCallback onFilter;
  final ValueChanged<String> onSubmit;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: TerravaColors.surfaceContainerLowest.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const TerravaLogo(height: 18),
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: TerravaColors.outlineVariant,
              shape: BoxShape.circle,
            ),
          ),
          Icon(Icons.search, size: 19, color: TerravaColors.outline),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmit,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search parcel, city or sanctuary...',
                hintStyle: TextStyle(
                  color: TerravaColors.outline,
                  fontSize: 13,
                ),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _RoundIconButton(
                  icon: Icons.close,
                  background: TerravaColors.surfaceContainer,
                  onTap: () {
                    controller.clear();
                    focusNode.unfocus();
                    onClear?.call();
                  },
                ),
              );
            },
          ),
          _RoundIconButton(
            icon: Icons.my_location,
            background: TerravaColors.surfaceContainer,
            onTap: onLocate,
          ),
          const SizedBox(width: 4),
          _RoundIconButton(
            icon: Icons.tune,
            background: TerravaColors.primary,
            foreground: TerravaColors.onPrimary,
            onTap: onFilter,
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.background,
    this.foreground,
    this.onTap,
  });

  final IconData icon;
  final Color background;
  final Color? foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 18,
            color: foreground ?? TerravaColors.onSurface,
          ),
        ),
      ),
    );
  }
}
