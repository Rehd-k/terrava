import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/config/app_config.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/settings/app_settings.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/core/widgets/legal_links_note.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/listings/presentation/create/create_listing_entry.dart';
import 'package:terrava/features/listings/presentation/listing_formatters.dart';
import 'package:terrava/features/moderation/presentation/blocked_users_page.dart';
import 'package:url_launcher/url_launcher.dart';

class GuestProfilePage extends ConsumerWidget {
  const GuestProfilePage({super.key, required this.bottomInset});

  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 24,
        bottom: bottomInset,
      ),
      children: [
        _AccountRow(onTap: () => context.router.push<bool>(SignInRoute())),
        const _GroupDivider(),
        const ProfileSettingsList(),
      ],
    );
  }
}

class ProfileSettingsList extends ConsumerWidget {
  const ProfileSettingsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final signedIn = ref.watch(authSessionProvider).asData?.value != null;

    return Column(
      children: [
        _ValueRow(
          title: 'Language',
          value: settings.languageLabel,
          onTap: () => _pick(
            context,
            title: 'Language',
            selected: settings.languageCode,
            options: const [('en', 'English')],
            onSelected: (_) {},
          ),
        ),
        _ValueRow(
          title: 'Currency',
          value: settings.currencyLabel,
          onTap: () => _pick(
            context,
            title: 'Currency',
            selected: settings.currency,
            options: const [
              ('NGN', 'NGN — ₦'),
              ('GBP', 'GBP — £'),
              ('USD', 'USD — \$'),
              ('EUR', 'EUR — €'),
            ],
            onSelected: notifier.setCurrency,
          ),
        ),
        _ValueRow(
          title: 'Units of measure',
          value: settings.areaLabel,
          onTap: () => _pick(
            context,
            title: 'Units of measure',
            selected: settings.areaUnit.name,
            options: const [
              ('metric', 'Square metres — m²'),
              ('imperial', 'Square Feet — ft² / Acre - Ac'),
            ],
            onSelected: (value) => notifier.setAreaUnit(
              value == 'imperial' ? AreaUnit.imperial : AreaUnit.metric,
            ),
          ),
        ),
        _ValueRow(
          title: 'Appearance',
          value: settings.appearanceLabel,
          onTap: () => _pick(
            context,
            title: 'Appearance',
            selected: settings.themeMode.name,
            options: const [
              ('system', 'System'),
              ('light', 'Light'),
              ('dark', 'Dark'),
            ],
            onSelected: (value) => notifier.setThemeMode(switch (value) {
              'light' => ThemeMode.light,
              'dark' => ThemeMode.dark,
              _ => ThemeMode.system,
            }),
          ),
        ),
        const _GroupDivider(),
        _IconRow(
          icon: Icons.edit_outlined,
          title: 'Send feedback',
          onTap: () => _sendFeedback(context),
        ),
        _IconRow(
          icon: Icons.home_outlined,
          title: 'Sell your home',
          onTap: () => openCreateListing(context, ref),
        ),
        _IconRow(
          icon: Icons.show_chart,
          title: 'Property valuation',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PropertyValuationPage(),
              ),
            );
          },
        ),
        const _GroupDivider(),
        _IconRow(
          icon: Icons.shield_outlined,
          title: 'Privacy',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LegalPage(
                  title: 'Privacy',
                  body: _privacyBody,
                  fullUrl: AppConfig.privacyPolicyUrl,
                  fullLabel: 'Read the full Privacy Policy',
                ),
              ),
            );
          },
        ),
        _IconRow(
          icon: Icons.menu_book_outlined,
          title: 'Terms and Conditions',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LegalPage(
                  title: 'Terms and Conditions',
                  body: _termsBody,
                  fullUrl: AppConfig.termsUrl,
                  fullLabel: 'Read the full Terms of Use',
                ),
              ),
            );
          },
        ),
        if (signedIn)
          _IconRow(
            icon: Icons.block,
            title: 'Blocked people',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BlockedUsersPage(),
                ),
              );
            },
          ),
        _IconRow(
          icon: Icons.help_outline,
          title: 'Help and support',
          onTap: () => openExternalUrl(context, AppConfig.supportUrl),
        ),
      ],
    );
  }

  Future<void> _pick(
    BuildContext context, {
    required String title,
    required String selected,
    required List<(String, String)> options,
    required ValueChanged<String> onSelected,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _OptionPage(
          title: title,
          selected: selected,
          options: options,
          onSelected: (value) {
            onSelected(value);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  Future<void> _sendFeedback(BuildContext context) async {
    final controller = TextEditingController();
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TerravaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Send feedback',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'What should we improve?',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Send'),
              ),
            ],
          ),
        );
      },
    );
    final message = controller.text.trim();
    controller.dispose();
    if (sent != true || message.isEmpty || !context.mounted) return;
    final uri = Uri.parse(
      'mailto:?subject=${Uri.encodeComponent('Terra feedback')}&body=${Uri.encodeComponent(message)}',
    );
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No mail app is available on this device.'),
        ),
      );
    }
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: TerravaColors.surfaceContainer,
              child: Icon(
                Icons.person_outline,
                color: TerravaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Sign up or log in',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.chevron_right, color: TerravaColors.outline),
          ],
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: TerravaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: TerravaColors.outline),
          ],
        ),
      ),
    );
  }
}

class _IconRow extends StatelessWidget {
  const _IconRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
        child: Row(
          children: [
            Icon(icon, size: 22, color: TerravaColors.onSurface),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: TerravaColors.outline),
          ],
        ),
      ),
    );
  }
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 24,
      thickness: 0.6,
      color: TerravaColors.outlineVariant,
    );
  }
}

class _OptionPage extends StatelessWidget {
  const _OptionPage({
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String title;
  final String selected;
  final List<(String, String)> options;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(title: Text(title)),
      body: ListView(
        children: [
          for (final option in options)
            ListTile(
              title: Text(option.$2),
              trailing: option.$1 == selected
                  ? Icon(Icons.check, color: TerravaColors.secondary)
                  : null,
              onTap: () => onSelected(option.$1),
            ),
        ],
      ),
    );
  }
}

class LegalPage extends StatelessWidget {
  const LegalPage({
    super.key,
    required this.title,
    required this.body,
    this.fullUrl,
    this.fullLabel,
  });

  final String title;
  final String body;
  final String? fullUrl;
  final String? fullLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            body,
            style: TextStyle(
              height: 1.5,
              color: TerravaColors.onSurfaceVariant,
            ),
          ),
          if (fullUrl != null) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => openExternalUrl(context, fullUrl!),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(fullLabel ?? 'Read more'),
            ),
          ],
        ],
      ),
    );
  }
}

class PropertyValuationPage extends StatelessWidget {
  const PropertyValuationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(title: const Text('Property valuation')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compare a home with live listings around it.',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              'Terra shows asking prices on the map. Open a neighbourhood, look at similar homes and plots nearby, and use those prices as the current market read.',
              style: TextStyle(
                height: 1.45,
                color: TerravaColors.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () {
                final tabs = AutoTabsRouter.of(context);
                Navigator.of(context).pop();
                tabs.setActiveIndex(1);
              },
              child: const Text('Explore the map'),
            ),
          ],
        ),
      ),
    );
  }
}

const _privacyBody = '''
Terra uses your account details, saved homes, messages, and the location you choose to share so you can discover property and talk to a lister.

Your street address on a listing stays private until you approve a tour. Map discovery shows an approximate beacon, not the exact door.

We store photos you upload for a listing, and we record when a signed-in person opens a listing so the lister can see interest. You can sign out at any time. To remove your account and its data, open Profile and tap Delete account.
''';

const _termsBody = '''
Terra is a place to discover homes and land and to message the person who listed them. A listing price, fee, and description come from the lister. Terra does not complete the sale or the lease for you.

List a property only if you are allowed to offer it. Photos must be of the property, taken on site. Do not post another person's home, a misleading location, or a price you will not honour.

You are responsible for what you send in messages. There is no tolerance for objectionable content, fraud, harassment, or abusive users. We can remove a listing or an account that breaks these terms or the law.

To report a listing, tap "Report this listing" at the bottom of it. To report or block a member, use the menu in your chat with them or on their profile. Press and hold a message to report it. You can also email support@theterrang.com. We review reports within 24 hours.

Blocking someone stops them from messaging you and hides your chat with them. Manage blocked people in Profile > Blocked people.

You must be 18 or older to use Terra.
''';
