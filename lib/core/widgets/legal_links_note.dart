import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:terrava/core/config/app_config.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openExternalUrl(BuildContext context, String url) async {
  final opened = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not open $url')),
    );
  }
}

/// "By continuing you agree to the Terms of Use and Privacy Policy."
class LegalLinksNote extends StatefulWidget {
  const LegalLinksNote({super.key});

  @override
  State<LegalLinksNote> createState() => _LegalLinksNoteState();
}

class _LegalLinksNoteState extends State<LegalLinksNote> {
  late final TapGestureRecognizer _terms;
  late final TapGestureRecognizer _privacy;

  @override
  void initState() {
    super.initState();
    _terms = TapGestureRecognizer()
      ..onTap = () => openExternalUrl(context, AppConfig.termsUrl);
    _privacy = TapGestureRecognizer()
      ..onTap = () => openExternalUrl(context, AppConfig.privacyPolicyUrl);
  }

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      color: TerravaColors.onSurfaceVariant,
      fontSize: 12.5,
      height: 1.45,
    );
    final link = base.copyWith(
      color: TerravaColors.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          const TextSpan(text: 'By continuing you agree to the '),
          TextSpan(text: 'Terms of Use', style: link, recognizer: _terms),
          const TextSpan(text: ' and '),
          TextSpan(text: 'Privacy Policy', style: link, recognizer: _privacy),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
