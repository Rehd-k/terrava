import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/listings/data/listing_models.dart';
import 'package:terrava/features/listings/providers/my_listings_provider.dart';
import 'package:terrava/features/roommates/data/roommate_models.dart';
import 'package:terrava/features/roommates/data/roommate_repository.dart';
import 'package:terrava/features/roommates/presentation/roommate_formatters.dart';

@RoutePage()
class RoommateEditorScreen extends ConsumerStatefulWidget {
  const RoommateEditorScreen({super.key});

  @override
  ConsumerState<RoommateEditorScreen> createState() =>
      _RoommateEditorScreenState();
}

class _RoommateEditorScreenState extends ConsumerState<RoommateEditorScreen> {
  final _area = TextEditingController();
  final _amount = TextEditingController();
  final _bio = TextEditingController();

  String _role = 'NEED_PLACE';
  int _radius = 15;
  String? _moveIn;
  String? _listingId;
  String? _listingCityApplied;
  MyRoommateProfile? _saved;
  var _loading = true;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final choices = roommateMoveInChoices(DateTime.now());
    _moveIn = choices.first;
    _load();
  }

  @override
  void dispose() {
    _area.dispose();
    _amount.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final mine = await ref.read(roommateRepositoryProvider).fetchMine();
      if (!mounted) {
        return;
      }
      if (mine != null) {
        _saved = mine;
        _role = mine.role;
        _area.text = mine.area;
        _amount.text = '${mine.monthlyAmount}';
        _bio.text = mine.bio ?? '';
        _radius = mine.radiusKm ?? 15;
        _moveIn = mine.moveInMonth;
        if (mine.listingLive) {
          _listingId = mine.listingId;
          _listingCityApplied = mine.listingCity;
        }
      }
      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = error is ApiException ? error.message : error.toString();
      });
    }
  }

  bool get _canPublish {
    final area = _area.text.trim();
    final amount = int.tryParse(_amount.text.trim());
    if (area.isEmpty || area.length > 80) {
      return false;
    }
    if (amount == null || amount < 1) {
      return false;
    }
    if (!roommateMoveInChoices(DateTime.now()).contains(_moveIn)) {
      return false;
    }
    if (_bio.text.trim().length > 280) {
      return false;
    }
    if (_role == 'NEED_PLACE' && ![5, 15, 30].contains(_radius)) {
      return false;
    }
    return true;
  }

  void _selectListing(String? id, List<OwnerListing> listings) {
    final previousCity = _listingCityApplied;
    OwnerListing? next;
    for (final listing in listings) {
      if (listing.id == id) {
        next = listing;
      }
    }
    setState(() {
      _listingId = id;
      final area = _area.text.trim();
      if (next?.city != null && (area.isEmpty || area == previousCity)) {
        _area.text = next!.city!;
      }
      _listingCityApplied = next?.city;
    });
  }

  Future<void> _publish() async {
    if (!_canPublish || _saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(roommateRepositoryProvider)
          .publish(
            role: _role,
            area: _area.text.trim(),
            radiusKm: _role == 'NEED_PLACE' ? _radius : null,
            monthlyAmount: int.parse(_amount.text.trim()),
            moveInMonth: _moveIn!,
            bio: _bio.text.trim(),
            listingId: _role == 'HAVE_PLACE' ? _listingId : null,
          );
      if (!mounted) {
        return;
      }
      setState(() => _saved = saved);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Roommate profile published')),
      );
      context.router.maybePop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Could not publish',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _takeDown() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Take down your profile?'),
        content: const Text(
          'You leave the list. Your answers stay here so you can publish again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it up'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Take down'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await ref.read(roommateRepositoryProvider).takeDown();
      if (!mounted) {
        return;
      }
      setState(() => _saved = saved);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Your profile is hidden')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Could not take down',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final listings = ref.watch(myListingsProvider).asData?.value ?? const [];
    final liveListings = listings
        .where((listing) => listing.status == 'APPROVED')
        .toList();
    final months = roommateMoveInChoices(DateTime.now());
    final choices = [
      if (_moveIn != null && !months.contains(_moveIn)) _moveIn!,
      ...months,
    ];
    final moveIn = choices.contains(_moveIn) ? _moveIn : choices.first;

    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Roommate profile'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (_saved != null && !_saved!.isLive)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Your profile is hidden. Publish to join the list again.',
                      style: TextStyle(color: TerravaColors.onSurfaceVariant),
                    ),
                  ),
                if (_saved != null &&
                    _saved!.listingId != null &&
                    !_saved!.listingLive)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'The listing you linked is no longer live. The words in the area stay.',
                      style: TextStyle(
                        color: TerravaColors.onTertiaryContainer,
                      ),
                    ),
                  ),
                const Text(
                  'I am looking to',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'NEED_PLACE',
                      label: Text('Need a place'),
                    ),
                    ButtonSegment(
                      value: 'HAVE_PLACE',
                      label: Text('Have a place'),
                    ),
                  ],
                  selected: {_role},
                  onSelectionChanged: (value) {
                    setState(() {
                      _role = value.first;
                      if (_role == 'NEED_PLACE') {
                        _listingId = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _area,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: _role == 'NEED_PLACE'
                        ? 'Area you want'
                        : 'Neighborhood of the place',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (_role == 'NEED_PLACE') ...[
                  const SizedBox(height: 8),
                  const Text(
                    'How far you will look',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 5, label: Text('5 km')),
                      ButtonSegment(value: 15, label: Text('15 km')),
                      ButtonSegment(value: 30, label: Text('30 km')),
                    ],
                    selected: {_radius},
                    onSelectionChanged: (value) {
                      setState(() => _radius = value.first);
                    },
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String?>(
                    initialValue:
                        liveListings.any((item) => item.id == _listingId)
                        ? _listingId
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Live listing (optional)',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('No listing'),
                      ),
                      for (final listing in liveListings)
                        DropdownMenuItem<String?>(
                          value: listing.id,
                          child: Text(
                            listing.city == null
                                ? listing.title
                                : '${listing.title} · ${listing.city}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) => _selectListing(id, liveListings),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: _role == 'NEED_PLACE'
                        ? 'Most you will pay each month (₦)'
                        : 'What the new person pays each month (₦)',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: moveIn,
                  decoration: const InputDecoration(
                    labelText: 'Move-in month',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final month in choices)
                      DropdownMenuItem(
                        value: month,
                        child: Text(formatRoommateMoveIn(month)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _moveIn = value),
                ),
                if (_moveIn != null &&
                    !roommateMoveInChoices(DateTime.now()).contains(_moveIn))
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Pick a move-in month from this month onward to publish.',
                      style: TextStyle(color: TerravaColors.onSurfaceVariant),
                    ),
                  ),
                const SizedBox(height: 16),
                TextField(
                  controller: _bio,
                  maxLength: 280,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Bio (optional)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _canPublish && !_saving ? _publish : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: TerravaColors.primary,
                    foregroundColor: TerravaColors.onPrimary,
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(_saving ? 'Saving…' : 'Publish'),
                ),
                if (_saved != null && _saved!.isLive) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _saving ? null : _takeDown,
                    child: const Text('Take down'),
                  ),
                ],
              ],
            ),
    );
  }
}
