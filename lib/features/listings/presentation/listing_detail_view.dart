import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/config/app_config.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/listings/data/listing_models.dart';
import 'package:terrava/features/listings/data/property_features.dart';
import 'package:terrava/features/listings/presentation/listing_formatters.dart';
import 'package:terrava/features/listings/presentation/listing_street_view_screen.dart';
import 'package:terrava/features/map/providers/location_provider.dart';
import 'package:terrava/features/messaging/data/messaging_repository.dart';
import 'package:terrava/features/messaging/providers/conversations_provider.dart';
import 'package:terrava/features/moderation/data/moderation_repository.dart';
import 'package:terrava/features/moderation/presentation/moderation_actions.dart';
import 'package:terrava/features/saved/presentation/save_listing_button.dart';
import 'package:url_launcher/url_launcher.dart';

class ListingDetailView extends ConsumerStatefulWidget {
  const ListingDetailView({
    super.key,
    required this.listing,
    this.scrollController,
    this.showChrome = true,
    this.header,
    this.padding = const EdgeInsets.fromLTRB(8, 12, 8, 24),
  });

  final ListingDetail listing;
  final ScrollController? scrollController;
  final bool showChrome;
  final Widget? header;
  final EdgeInsets padding;

  @override
  ConsumerState<ListingDetailView> createState() => _ListingDetailViewState();
}

class _ListingDetailViewState extends ConsumerState<ListingDetailView> {
  bool _barSolid = false;
  late final PageController _pageController;

  ListingDetail get listing => widget.listing;

  bool get _hasImages => listing.media.any((m) => m.mediaType == 'IMAGE');

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    Future.microtask(
      () => ref.read(locationControllerProvider.notifier).initialize(),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return;
    final solid = notification.metrics.pixels > 240;
    if (solid != _barSolid) {
      setState(() => _barSolid = solid);
    }
  }

  Future<void> _showAllPhotos(List<ListingMedia> images) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TerravaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.88,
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
                    'All photos',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, i) {
                    return GestureDetector(
                      onTap: () => Navigator.of(context).pop(i),
                      child: CachedNetworkImage(
                        imageUrl: images[i].url,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          color: TerravaColors.surfaceContainer,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || selected == null) return;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(selected);
    }
  }

  void _openStreetView() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingStreetViewScreen(
          latitude: listing.property.latitude,
          longitude: listing.property.longitude,
          title: listing.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationControllerProvider);
    final images = listing.media
        .where((m) => m.mediaType == 'IMAGE')
        .toList(growable: false);
    final distance = formatDistanceFromUser(
      listingLat: listing.property.latitude,
      listingLng: listing.property.longitude,
      userLat: location.position?.latitude,
      userLng: location.position?.longitude,
    );
    final about = listing.description ?? listing.property.description;
    final hasAbout = about != null && about.trim().isNotEmpty;
    final isOwnListing =
        ref.watch(authSessionProvider).asData?.value?.id == listing.lister.id;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _barSolid || !_hasImages
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _onScroll(notification);
          return false;
        },
        child: CustomScrollView(
          controller: widget.scrollController,
          slivers: [
            _PhotoHero(
              listing: listing,
              images: images,
              pageController: _pageController,
              showChrome: widget.showChrome,
              onAllPhotos: images.isEmpty ? null : () => _showAllPhotos(images),
              onStreetView: _openStreetView,
            ),
            SliverPadding(
              padding: widget.padding,
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (widget.header != null) widget.header!,
                  if (listing.reviewNote != null &&
                      listing.reviewNote!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TerravaColors.tertiaryFixed,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Reviewer note',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(listing.reviewNote!),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _TitleCard(listing: listing, distance: distance),
                  if (hasAbout) ...[
                    const SizedBox(height: 12),
                    _NarrativeCard(listing: listing),
                  ],
                  const SizedBox(height: 12),
                  _SpecsGrid(listing: listing),
                  if (listing.property.amenities.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _AmenitiesCard(listing: listing),
                  ],
                  const SizedBox(height: 12),
                  _ListerCard(listing: listing),
                  const SizedBox(height: 12),
                  _LocationCard(listing: listing, distance: distance),
                  const SizedBox(height: 12),
                  _CostBreakdownCard(listing: listing),
                  if (!isOwnListing) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => showReportSheet(
                          context,
                          ref,
                          target: ReportTarget.listing,
                          targetId: listing.id,
                          title: 'Report this listing',
                        ),
                        icon: const Icon(Icons.flag_outlined, size: 18),
                        label: const Text('Report this listing'),
                        style: TextButton.styleFrom(
                          foregroundColor: TerravaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 132),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> shareListing(BuildContext context, ListingDetail listing) async {
  final shareUrl = AppConfig.shareUrlForListing(listing.id);
  final address = [
    if (listing.property.unitLabel?.trim().isNotEmpty == true)
      'Unit ${listing.property.unitLabel!.trim()}',
    listing.property.address,
    listing.property.city,
    listing.property.state,
  ].whereType<String>().where((e) => e.isNotEmpty).join(', ');

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Copy listing link'),
              subtitle: Text(shareUrl),
              onTap: () async {
                await Clipboard.setData(
                  ClipboardData(text: '${listing.title}\n$address\n$shareUrl'),
                );
                if (sheetContext.mounted) Navigator.pop(sheetContext);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Listing link copied to clipboard'),
                    ),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: const Text('Publish to Social Hub'),
              subtitle: const Text('Facebook, Instagram, TikTok'),
              onTap: () async {
                Navigator.pop(sheetContext);
                await context.router.push(
                  SocialComposerRoute(listingId: listing.id),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

class ListingContactBar extends StatelessWidget {
  const ListingContactBar({super.key, required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TerravaColors.surfaceContainerLowest.withValues(alpha: 0.94),
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                formatFullPrice(
                  price: listing.price,
                  currency: listing.currency,
                  pricePeriod: listing.pricePeriod,
                  transactionType: listing.transactionType,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              Text(
                '${listedByLabel(listing.listedBy)} · ${listing.lister.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: TerravaColors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              ListingContactActions(listing: listing),
            ],
          ),
        ),
      ),
    );
  }
}

class ListingContactActions extends ConsumerWidget {
  const ListingContactActions({super.key, required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget label(IconData icon, String text) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 6),
            Text(text),
          ],
        ),
      );
    }

    const padding = EdgeInsets.symmetric(horizontal: 8, vertical: 12);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => callLister(context, ref, listing),
            style: OutlinedButton.styleFrom(
              padding: padding,
              foregroundColor: TerravaColors.onSurface,
            ),
            child: label(Icons.call, 'Call'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            onPressed: () => openListerWhatsApp(context, ref, listing),
            style: OutlinedButton.styleFrom(
              padding: padding,
              foregroundColor: TerravaColors.onSurface,
            ),
            child: label(Icons.chat_outlined, 'Chat'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton(
            onPressed: () => openListingInquiry(context, ref, listing),
            style: FilledButton.styleFrom(
              backgroundColor: TerravaColors.primary,
              foregroundColor: TerravaColors.onPrimary,
              padding: padding,
            ),
            child: label(Icons.forum_outlined, 'Message'),
          ),
        ),
      ],
    );
  }
}

String? dialablePhone(String? phone) {
  if (phone == null) return null;
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 10 || digits.length > 15) return null;
  if (digits.startsWith('0') && digits.length == 11) {
    return '+234${digits.substring(1)}';
  }
  return '+$digits';
}

bool _isOwnListing(WidgetRef ref, ListingDetail listing) {
  final user = ref.read(authSessionProvider).asData?.value;
  return user != null && user.id == listing.lister.id;
}

void _contactSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<void> callLister(
  BuildContext context,
  WidgetRef ref,
  ListingDetail listing,
) async {
  if (_isOwnListing(ref, listing)) {
    _contactSnack(context, 'This is your listing');
    return;
  }
  final phone = dialablePhone(listing.lister.phone);
  if (phone == null) {
    _contactSnack(context, 'This account has no phone number yet.');
    return;
  }
  final opened = await launchUrl(
    Uri.parse('tel:$phone'),
    mode: LaunchMode.externalApplication,
  );
  if (!opened && context.mounted) {
    _contactSnack(context, 'Could not open the phone app.');
  }
}

Future<void> openListerWhatsApp(
  BuildContext context,
  WidgetRef ref,
  ListingDetail listing,
) async {
  if (_isOwnListing(ref, listing)) {
    _contactSnack(context, 'This is your listing');
    return;
  }
  final phone = dialablePhone(listing.lister.phone);
  if (phone == null) {
    _contactSnack(context, 'This account has no phone number yet.');
    return;
  }
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  final place = listing.property.city;
  final where = place == null || place.trim().isEmpty
      ? listing.title
      : '${listing.title} in ${place.trim()}';
  final uri = Uri.https('wa.me', '/$digits', {
    'text': "Hi, I'm asking about $where. Is this property still available?",
  });
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    _contactSnack(context, 'Could not open WhatsApp.');
  }
}

Future<void> openListingInquiry(
  BuildContext context,
  WidgetRef ref,
  ListingDetail listing,
) async {
  var user = ref.read(authSessionProvider).asData?.value;
  if (user == null) {
    final signedIn = await context.router.push<bool>(
      SignInRoute(intent: 'inquire'),
    );
    if (signedIn != true || !context.mounted) {
      return;
    }
    user = ref.read(authSessionProvider).asData?.value;
  }
  if (user == null) {
    return;
  }
  if (user.id == listing.lister.id) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('This is your listing')));
    }
    return;
  }

  try {
    final conversation = await ref
        .read(messagingRepositoryProvider)
        .startConversation(listingId: listing.id);
    ref.read(conversationsProvider.notifier).upsert(conversation);
    if (context.mounted) {
      await context.router.push(ConversationRoute(id: conversation.id));
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException
                ? error.message
                : 'Could not start conversation',
          ),
        ),
      );
    }
  }
}

class _PhotoHero extends StatelessWidget {
  const _PhotoHero({
    required this.listing,
    required this.images,
    required this.pageController,
    required this.showChrome,
    required this.onAllPhotos,
    required this.onStreetView,
  });

  final ListingDetail listing;
  final List<ListingMedia> images;
  final PageController pageController;
  final bool showChrome;
  final VoidCallback? onAllPhotos;
  final VoidCallback onStreetView;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SliverAppBar(
      pinned: true,
      stretch: true,
      primary: true,
      automaticallyImplyLeading: false,
      expandedHeight: 320,
      toolbarHeight: 64,
      backgroundColor: TerravaColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: Builder(
        builder: (context) {
          final settings = context
              .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
          final min = settings?.minExtent ?? top + 64;
          final max = settings?.maxExtent ?? top + 320;
          final current = settings?.currentExtent ?? max;
          final solid = settings != null && current <= min + 8;
          final showBoxes = current > min + 150;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (solid)
                ColoredBox(color: TerravaColors.surfaceContainerLowest)
              else
                _HeroPhotos(images: images, pageController: pageController),
              if (showBoxes)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 16,
                  child: Row(
                    children: [
                      if (onAllPhotos != null) ...[
                        Expanded(
                          child: _HeroBox(
                            icon: Icons.grid_view_rounded,
                            label: 'All photos',
                            onTap: onAllPhotos!,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: _HeroBox(
                          icon: Icons.streetview,
                          label: 'Street view',
                          onTap: onStreetView,
                        ),
                      ),
                    ],
                  ),
                ),
              if (showChrome)
                Positioned(
                  top: 0,
                  left: 4,
                  right: 4,
                  child: Padding(
                    padding: EdgeInsets.only(top: top),
                    child: Row(
                      children: [
                        _HeroIconButton(
                          solid: solid,
                          icon: Icons.chevron_left,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const Spacer(),
                        _HeroIconButton(
                          solid: solid,
                          icon: Icons.share_outlined,
                          onPressed: () => shareListing(context, listing),
                        ),
                        _HeroSaveButton(solid: solid, listingId: listing.id),
                      ],
                    ),
                  ),
                ),
              if (solid)
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Divider(height: 1),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroPhotos extends StatelessWidget {
  const _HeroPhotos({required this.images, required this.pageController});

  final List<ListingMedia> images;
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return ColoredBox(
        color: TerravaColors.surfaceContainer,
        child: Center(
          child: Icon(
            Icons.photo_outlined,
            size: 48,
            color: TerravaColors.onSurfaceVariant,
          ),
        ),
      );
    }

    return PageView.builder(
      controller: pageController,
      itemCount: images.length,
      itemBuilder: (context, i) {
        return CachedNetworkImage(
          imageUrl: images[i].url,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorWidget: (_, __, ___) => Container(
            color: TerravaColors.surfaceContainer,
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image_outlined),
          ),
        );
      },
    );
  }
}

class _HeroBox extends StatelessWidget {
  const _HeroBox({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TerravaColors.surfaceContainerLowest.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  const _HeroIconButton({
    required this.solid,
    required this.icon,
    required this.onPressed,
  });

  final bool solid;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final button = IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: solid ? TerravaColors.onSurface : Colors.white),
    );
    if (solid) return button;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: button,
      ),
    );
  }
}

class _HeroSaveButton extends StatelessWidget {
  const _HeroSaveButton({required this.solid, required this.listingId});

  final bool solid;
  final String listingId;

  @override
  Widget build(BuildContext context) {
    final button = SaveListingButton(
      listingId: listingId,
      foregroundColor: solid ? TerravaColors.onSurface : Colors.white,
    );
    if (solid) return button;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: button,
      ),
    );
  }
}

class _TitleCard extends StatelessWidget {
  const _TitleCard({required this.listing, required this.distance});

  final ListingDetail listing;
  final String distance;

  @override
  Widget build(BuildContext context) {
    final address = [
      if (listing.property.unitLabel?.trim().isNotEmpty == true)
        'Unit ${listing.property.unitLabel!.trim()}',
      listing.property.address,
      listing.property.city,
      listing.property.state,
    ].whereType<String>().where((e) => e.isNotEmpty).join(', ');
    final isLand = listing.property.type == 'LAND';
    final badge = isLand
        ? 'Land Plot · ${transactionLabel(listing.transactionType)}'
        : '${transactionLabel(listing.transactionType)} · ${propertyTypeLabel(listing.property.type)}';

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: TerravaColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge.toUpperCase(),
                  style: TextStyle(
                    color: TerravaColors.onSecondaryContainer,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            listing.title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 24),
          ),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on,
                  size: 18,
                  color: TerravaColors.secondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(address),
                      const SizedBox(height: 2),
                      Text(
                        distance,
                        style: TextStyle(
                          color: TerravaColors.secondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetaItem(
                icon: Icons.update,
                label: formatUpdatedAgo(listing.updatedAt),
              ),
              _MetaItem(
                icon: Icons.visibility_outlined,
                label: formatCountLabel(listing.viewCount, 'view', 'views'),
              ),
              _MetaItem(
                icon: Icons.favorite_border,
                label: formatCountLabel(listing.saveCount, 'save', 'saves'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: TerravaColors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: TerravaColors.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CostBreakdownCard extends StatelessWidget {
  const _CostBreakdownCard({required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    final principalLabel = listing.isRecurring
        ? 'Annual ${listing.transactionType == 'LEASE' ? 'lease' : 'rent'}'
        : 'Property cost';

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cost breakdown',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            pricePeriodLabel(
              listing.pricePeriod,
              transactionType: listing.transactionType,
            ),
            style: TextStyle(
              color: TerravaColors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          _FeeRow(
            label: principalLabel,
            value: formatFullPrice(
              price: listing.price,
              currency: listing.currency,
              pricePeriod: listing.pricePeriod,
              transactionType: listing.transactionType,
            ),
            emphasis: true,
          ),
          _FeeRow(
            label: 'Agency fee',
            value: listing.agencyFee == null || listing.agencyFee == 0
                ? 'None'
                : formatFullPrice(
                    price: listing.agencyFee!,
                    currency: listing.currency,
                  ),
          ),
          _FeeRow(
            label: 'Legal fee',
            value: listing.legalFee == null || listing.legalFee == 0
                ? 'None'
                : formatFullPrice(
                    price: listing.legalFee!,
                    currency: listing.currency,
                  ),
          ),
          const Divider(height: 20),
          _FeeRow(
            label: 'Total due',
            value: formatFullPrice(
              price: listing.totalDue,
              currency: listing.currency,
              pricePeriod: listing.pricePeriod,
              transactionType: listing.transactionType,
            ),
            emphasis: true,
          ),
        ],
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  const _FeeRow({
    required this.label,
    required this.value,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: emphasis
                    ? TerravaColors.onSurface
                    : TerravaColors.onSurfaceVariant,
                fontWeight: emphasis ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: emphasis ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecsGrid extends StatelessWidget {
  const _SpecsGrid({required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    final tiles = <_SpecData>[];
    final property = listing.property;
    final isLand = property.type == 'LAND';
    final isRent =
        listing.transactionType == 'RENT' || listing.transactionType == 'LEASE';

    if (isLand) {
      if (property.landSize != null) {
        tiles.add(
          _SpecData(
            Icons.landscape_outlined,
            formatLandSize(property.landSize!),
            'Plot size',
          ),
        );
      }
      tiles.add(
        _SpecData(
          Icons.description_outlined,
          listedByLabel(listing.listedBy),
          'Seller',
        ),
      );
      final docs = titleDocumentLabel(property.amenities);
      if (docs != null) {
        tiles.add(_SpecData(Icons.policy_outlined, docs, 'Title / docs'));
      }
      tiles.add(const _SpecData(Icons.crop_free, 'Vacant plot', 'Use'));
    } else {
      if (property.bedrooms != null) {
        tiles.add(
          _SpecData(Icons.bed_outlined, '${property.bedrooms} Beds', 'Rooms'),
        );
      }
      if (property.bathrooms != null) {
        tiles.add(
          _SpecData(
            Icons.bathtub_outlined,
            '${property.bathrooms} Baths',
            'Bathrooms',
          ),
        );
      }
      if (property.propertySize != null) {
        tiles.add(
          _SpecData(
            Icons.square_foot,
            formatInteriorSize(property.propertySize!),
            'Interior',
          ),
        );
      }
      if (property.landSize != null) {
        tiles.add(
          _SpecData(
            Icons.landscape_outlined,
            formatLandSize(property.landSize!),
            'Lot',
          ),
        );
      }
      if (isRent) {
        tiles.add(
          const _SpecData(Icons.calendar_month, 'Annual term', 'Tenancy'),
        );
      }
    }

    if (tiles.isEmpty) return const SizedBox.shrink();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.55,
      children: [
        for (final tile in tiles)
          _SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(tile.icon, size: 18, color: TerravaColors.onSurface),
                const Spacer(),
                Text(
                  tile.value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  tile.caption,
                  style: TextStyle(
                    color: TerravaColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SpecData {
  const _SpecData(this.icon, this.value, this.caption);

  final IconData icon;
  final String value;
  final String caption;
}

class _ListerCard extends StatelessWidget {
  const _ListerCard({required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    final lister = listing.lister;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: lister.profileImageUrl == null
                    ? null
                    : CachedNetworkImageProvider(lister.profileImageUrl!),
                child: lister.profileImageUrl == null
                    ? Text(
                        lister.name.isNotEmpty
                            ? lister.name[0].toUpperCase()
                            : '?',
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            lister.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (lister.verificationStatus == 'VERIFIED') ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            size: 16,
                            color: TerravaColors.secondary,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      listedByLabel(listing.listedBy),
                      style: TextStyle(
                        color: TerravaColors.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListingContactActions(listing: listing),
        ],
      ),
    );
  }
}

class _NarrativeCard extends StatelessWidget {
  const _NarrativeCard({required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About this property',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            listing.description ?? listing.property.description ?? '',
            style: TextStyle(
              color: TerravaColors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmenitiesCard extends StatelessWidget {
  const _AmenitiesCard({required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Features',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 12,
            children: [
              for (final amenity in listing.property.amenities)
                _FeatureTile(feature: resolveFeature(amenity)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.feature});

  final FeatureView feature;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: TerravaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(feature.icon, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            feature.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.listing, required this.distance});

  final ListingDetail listing;
  final String distance;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Location',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            [
              if (listing.property.unitLabel?.trim().isNotEmpty == true)
                'Unit ${listing.property.unitLabel!.trim()}',
              listing.property.address,
              listing.property.city,
              listing.property.state,
              listing.property.country,
            ].whereType<String>().where((e) => e.isNotEmpty).join(', '),
            style: TextStyle(color: TerravaColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.near_me, size: 16, color: TerravaColors.secondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  distance,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TerravaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
