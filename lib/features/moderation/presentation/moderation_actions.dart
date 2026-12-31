import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/moderation/data/moderation_repository.dart';

Future<bool> _ensureSignedIn(BuildContext context, WidgetRef ref) async {
  if (ref.read(authSessionProvider).asData?.value != null) {
    return true;
  }
  final signedIn = await context.router.push<bool>(
    SignInRoute(intent: 'report'),
  );
  return signedIn == true && context.mounted;
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Returns true when a report was sent.
Future<bool> showReportSheet(
  BuildContext context,
  WidgetRef ref, {
  required ReportTarget target,
  required String targetId,
  required String title,
}) async {
  if (!await _ensureSignedIn(context, ref) || !context.mounted) {
    return false;
  }
  final result = await showModalBottomSheet<(String, String)>(
    context: context,
    isScrollControlled: true,
    backgroundColor: TerravaColors.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReportSheet(title: title),
  );
  if (result == null || !context.mounted) {
    return false;
  }
  try {
    await ref
        .read(moderationRepositoryProvider)
        .report(
          target: target,
          targetId: targetId,
          reason: result.$1,
          details: result.$2,
        );
    if (context.mounted) {
      _snack(context, 'Thanks. Our team reviews every report within 24 hours.');
    }
    return true;
  } catch (error) {
    if (context.mounted) {
      _snack(
        context,
        error is ApiException ? error.message : 'Could not send report',
      );
    }
    return false;
  }
}

/// Asks for confirmation, then blocks. Returns true when blocked.
Future<bool> confirmAndBlock(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
  required String name,
}) async {
  if (!await _ensureSignedIn(context, ref) || !context.mounted) {
    return false;
  }
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Block $name?'),
      content: const Text(
        'They won’t be able to message you, and your chat with them will be '
        'hidden. They aren’t told that you blocked them. You can unblock '
        'them from your profile settings.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: TerravaColors.error),
          child: const Text('Block'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) {
    return false;
  }
  try {
    await ref.read(moderationRepositoryProvider).block(userId);
    if (context.mounted) {
      _snack(context, '$name is blocked');
    }
    return true;
  } catch (error) {
    if (context.mounted) {
      _snack(
        context,
        error is ApiException ? error.message : 'Could not block this person',
      );
    }
    return false;
  }
}

/// Returns true when unblocked.
Future<bool> unblockUser(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
  required String name,
}) async {
  try {
    await ref.read(moderationRepositoryProvider).unblock(userId);
    if (context.mounted) {
      _snack(context, '$name is unblocked');
    }
    return true;
  } catch (error) {
    if (context.mounted) {
      _snack(
        context,
        error is ApiException ? error.message : 'Could not unblock this person',
      );
    }
    return false;
  }
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.title});

  final String title;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _details = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Reports are confidential. Our team reviews them within 24 hours '
                'and removes content or accounts that break our Terms.',
                style: TextStyle(
                  color: TerravaColors.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: _reason,
                onChanged: (value) => setState(() => _reason = value),
                child: Column(
                  children: [
                    for (final option in reportReasons)
                      RadioListTile<String>(
                        value: option.$1,
                        title: Text(option.$2),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _details,
                maxLength: 500,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Details (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _reason == null
                    ? null
                    : () =>
                          Navigator.of(context).pop((_reason!, _details.text)),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Send report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
