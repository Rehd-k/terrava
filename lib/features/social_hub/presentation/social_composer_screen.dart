import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/listings/data/listing_models.dart';
import 'package:terrava/features/listings/data/listings_repository.dart';
import 'package:terrava/features/social_hub/data/social_repository.dart';
import 'package:terrava/features/social_hub/providers/social_hub_providers.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class SocialComposerScreen extends ConsumerStatefulWidget {
  const SocialComposerScreen({super.key, this.listingId});

  final String? listingId;

  @override
  ConsumerState<SocialComposerScreen> createState() =>
      _SocialComposerScreenState();
}

class _SocialComposerScreenState extends ConsumerState<SocialComposerScreen> {
  String? _listingId;
  List<OwnerListing> _listings = const [];
  List<String> _selectedMediaIds = const [];
  final Set<String> _selectedAccountIds = {};
  final Map<String, TextEditingController> _captions = {};
  bool _includeCta = true;
  bool _manualGroups = false;
  bool _manualMarketplace = false;
  bool _loading = true;
  bool _publishing = false;
  String? _tone = 'professional';
  Map<String, dynamic>? _preview;
  String? _error;

  @override
  void initState() {
    super.initState();
    _listingId = widget.listingId;
    _bootstrap();
  }

  @override
  void dispose() {
    for (final c in _captions.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _bootstrap() async {
    try {
      final listings = await ref
          .read(listingsRepositoryProvider)
          .fetchMine(status: 'APPROVED');
      setState(() {
        _listings = listings;
        _listingId ??= listings.isNotEmpty ? listings.first.id : null;
        _loading = false;
      });
      if (_listingId != null) {
        await _loadMediaAndCaptions();
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _loadMediaAndCaptions() async {
    final listingId = _listingId;
    if (listingId == null) return;
    final detail = await ref
        .read(listingsRepositoryProvider)
        .fetchMineById(listingId);
    final mediaIds = detail.media
        .where((m) => m.mediaType == 'IMAGE')
        .take(4)
        .map((m) => m.id)
        .toList();
    setState(() => _selectedMediaIds = mediaIds);

    final accounts = await ref.read(socialAccountsProvider.future);
    for (final account in accounts) {
      _selectedAccountIds.add(account.id);
      _captions.putIfAbsent(
        account.platform,
        () => TextEditingController(),
      );
    }

    await _generateCaptions();
    await _refreshPreview();
  }

  Future<void> _generateCaptions() async {
    final listingId = _listingId;
    if (listingId == null) return;
    final generated = await ref
        .read(socialRepositoryProvider)
        .generateCaptions(listingId: listingId, tone: _tone);
    for (final entry in _captions.entries) {
      entry.value.text = generated.forPlatform(entry.key);
    }
    setState(() {});
  }

  Future<void> _refreshPreview() async {
    final listingId = _listingId;
    if (listingId == null) return;
    final accounts = ref.read(socialAccountsProvider).asData?.value ?? const [];
    final platforms = accounts
        .where((a) => _selectedAccountIds.contains(a.id))
        .map((a) => a.platform)
        .toSet()
        .toList();
    if (platforms.isEmpty) return;
    final preview = await ref.read(socialRepositoryProvider).composePreview(
      listingId: listingId,
      platforms: platforms,
      mediaIds: _selectedMediaIds,
      includeCta: _includeCta,
    );
    setState(() => _preview = preview);
  }

  Future<void> _publish() async {
    final listingId = _listingId;
    if (listingId == null) return;
    final accounts = ref.read(socialAccountsProvider).asData?.value ?? const [];
    final targets = <Map<String, String>>[];
    for (final account in accounts) {
      if (!_selectedAccountIds.contains(account.id)) continue;
      final caption = _captions[account.platform]?.text.trim() ?? '';
      if (caption.isEmpty) {
        setState(() => _error = 'Add a caption for ${account.platform}');
        return;
      }
      targets.add({
        'platform': account.platform,
        'socialAccountId': account.id,
        'caption': caption,
      });
    }
    if (targets.isEmpty && !_manualGroups && !_manualMarketplace) {
      setState(() => _error = 'Select at least one account or manual channel');
      return;
    }

    setState(() {
      _publishing = true;
      _error = null;
    });
    try {
      final publication = await ref.read(socialRepositoryProvider).createPublication(
        listingId: listingId,
        targets: targets,
        mediaIds: _selectedMediaIds,
        includeCta: _includeCta,
        manualChannels: [
          if (_manualGroups) 'FACEBOOK_GROUP_MANUAL',
          if (_manualMarketplace) 'FACEBOOK_MARKETPLACE_MANUAL',
        ],
      );
      ref.invalidate(socialPublicationsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Publication ${publication.status}'),
        ),
      );
      context.router.maybePop(publication);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(socialAccountsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Publish to social')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                Text('Property', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _listingId,
                  items: _listings
                      .map(
                        (l) => DropdownMenuItem(
                          value: l.id,
                          child: Text(l.title, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (value) async {
                    setState(() => _listingId = value);
                    await _loadMediaAndCaptions();
                  },
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select an approved listing',
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Connected accounts',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                accountsAsync.when(
                  data: (accounts) {
                    if (accounts.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Connect accounts in Social Hub first.'),
                      );
                    }
                    return Column(
                      children: accounts
                          .map(
                            (account) => CheckboxListTile(
                              value: _selectedAccountIds.contains(account.id),
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedAccountIds.add(account.id);
                                    _captions.putIfAbsent(
                                      account.platform,
                                      () => TextEditingController(),
                                    );
                                  } else {
                                    _selectedAccountIds.remove(account.id);
                                  }
                                });
                                _refreshPreview();
                              },
                              title: Text(account.displayName),
                              subtitle: Text(account.platform),
                            ),
                          )
                          .toList(),
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('$e'),
                ),
                SwitchListTile(
                  value: _includeCta,
                  onChanged: (v) {
                    setState(() => _includeCta = v);
                    _refreshPreview();
                  },
                  title: const Text('Include “View Full Property” CTA slide'),
                  subtitle: const Text(
                    'Skipped automatically for TikTok to respect content guidelines',
                  ),
                ),
                SwitchListTile(
                  value: _manualGroups,
                  onChanged: (v) => setState(() => _manualGroups = v),
                  title: const Text('Prepare Facebook Groups kit (manual)'),
                ),
                SwitchListTile(
                  value: _manualMarketplace,
                  onChanged: (v) => setState(() => _manualMarketplace = v),
                  title: const Text('Prepare Marketplace kit (manual)'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Captions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    DropdownButton<String>(
                      // ignore: deprecated_member_use
                      value: _tone,
                      items: const [
                        DropdownMenuItem(
                          value: 'professional',
                          child: Text('Professional'),
                        ),
                        DropdownMenuItem(
                          value: 'friendly',
                          child: Text('Friendly'),
                        ),
                        DropdownMenuItem(
                          value: 'luxury',
                          child: Text('Luxury'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _tone = v),
                    ),
                    TextButton(
                      onPressed: _generateCaptions,
                      child: const Text('Regenerate'),
                    ),
                  ],
                ),
                ..._captions.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: entry.value,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: '${entry.key} caption',
                        border: const OutlineInputBorder(),
                        helperText: entry.key == 'INSTAGRAM' || entry.key == 'TIKTOK'
                            ? 'URLs in captions may not be clickable on this platform.'
                            : null,
                      ),
                    ),
                  ),
                ),
                if (_preview != null) ...[
                  Text(
                    'Media preparation notes',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...((_preview!['platforms'] as Map?) ?? {}).entries.map((e) {
                    final value = e.value;
                    if (value is! Map) return const SizedBox.shrink();
                    final notes = (value['notes'] as List?) ?? const [];
                    final exclusions = (value['exclusions'] as List?) ?? const [];
                    return Card(
                      child: ListTile(
                        title: Text('${e.key}'),
                        subtitle: Text(
                          [
                            ...notes.map((n) => '• $n'),
                            ...exclusions.map(
                              (ex) =>
                                  '• Excluded ${ex is Map ? ex['mediaId'] : ex}: ${ex is Map ? ex['reason'] : ''}',
                            ),
                          ].join('\n'),
                        ),
                        isThreeLine: true,
                      ),
                    );
                  }),
                ],
                if (_manualGroups || _manualMarketplace)
                  Card(
                    color: TerravaColors.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Manual workflows prepare caption + media for Facebook Groups / Marketplace. They are not auto-published.',
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () async {
                              final caption =
                                  _captions['FACEBOOK']?.text ?? '';
                              await Clipboard.setData(
                                ClipboardData(text: caption),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Caption copied'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text('Copy Facebook caption'),
                          ),
                          TextButton.icon(
                            onPressed: () => launchUrl(
                              Uri.parse('https://www.facebook.com/groups/feed/'),
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Open Facebook Groups'),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _publishing ? null : _publish,
                  child: _publishing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Publish'),
                ),
              ],
            ),
    );
  }
}
