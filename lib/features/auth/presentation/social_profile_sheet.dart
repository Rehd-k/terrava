import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';

/// Collects the same account details email signup asks for, after Google or
/// Apple creates a new account.
Future<bool> showSocialProfileSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<bool>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: TerravaColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const _SocialProfileSheet(),
  ).then((value) => value ?? false);
}

class _SocialProfileSheet extends ConsumerStatefulWidget {
  const _SocialProfileSheet();

  @override
  ConsumerState<_SocialProfileSheet> createState() =>
      _SocialProfileSheetState();
}

class _SocialProfileSheetState extends ConsumerState<_SocialProfileSheet> {
  final _phoneController = TextEditingController();
  String? _purpose;
  String? _listerRole;
  String? _error;
  var _saving = false;

  bool get _needsListerRole => _purpose == 'LIST' || _purpose == 'BOTH';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 15) {
      setState(() => _error = 'Enter a phone number');
      return;
    }
    if (_purpose == null) {
      setState(() => _error = 'Choose how you will use Terrava.');
      return;
    }
    if (_needsListerRole && _listerRole == null) {
      setState(() => _error = 'Choose how you list property.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authSessionProvider.notifier)
          .updateProfile(
            phone: _phoneController.text.trim(),
            accountPurpose: _purpose,
            listerRole: _needsListerRole ? _listerRole : null,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      setState(() {
        _error = error is ApiException ? error.message : error.toString();
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Finish your account',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'A phone number and how you will use Terrava stay on your account.',
              style: TextStyle(
                color: TerravaColors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: _decoration('Phone'),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  label: 'Find a property',
                  selected: _purpose == 'BROWSE',
                  onTap: () => setState(() {
                    _purpose = 'BROWSE';
                    _listerRole = null;
                  }),
                ),
                _Chip(
                  label: 'List a property',
                  selected: _purpose == 'LIST',
                  onTap: () => setState(() => _purpose = 'LIST'),
                ),
                _Chip(
                  label: 'Both',
                  selected: _purpose == 'BOTH',
                  onTap: () => setState(() => _purpose = 'BOTH'),
                ),
              ],
            ),
            if (_needsListerRole) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in const [
                    ('OWNER', 'Owner'),
                    ('AGENT', 'Agent'),
                    ('ESTATE_MANAGER', 'Estate manager'),
                    ('TENANT', 'Tenant'),
                  ])
                    _Chip(
                      label: option.$2,
                      selected: _listerRole == option.$1,
                      onTap: () => setState(() => _listerRole = option.$1),
                    ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: TerravaColors.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: TerravaColors.primary,
                foregroundColor: TerravaColors.onPrimary,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(_saving ? 'Saving' : 'Continue'),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _decoration(String label) {
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: TerravaColors.surfaceContainerLowest,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? TerravaColors.primary
          : TerravaColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? TerravaColors.onPrimary
                  : TerravaColors.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
