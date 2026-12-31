import 'dart:async';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/home/data/home_models.dart';
import 'package:terrava/features/home/data/home_repository.dart';
import 'package:terrava/features/home/presentation/home_actions.dart';
import 'package:terrava/features/home/presentation/home_format.dart';
import 'package:terrava/features/listings/data/listing_models.dart';
import 'package:terrava/features/listings/presentation/listing_formatters.dart';
import 'package:terrava/features/search_history/presentation/recent_searches_panel.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class HomeHero extends StatefulWidget {
  const HomeHero({
    super.key,
    required this.slides,
    required this.searchController,
    required this.searchFocus,
    required this.onFilter,
    required this.onSubmit,
  });

  final List<HeroSlide> slides;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final VoidCallback onFilter;
  final ValueChanged<String> onSubmit;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> {
  late final PageController _controller;
  Timer? _timer;
  int _page = 0;
  var _paused = false;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _advance());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _advance() {
    if (!mounted || _paused || widget.slides.length < 2) return;
    final next = (_page + 1) % widget.slides.length;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = math.max(MediaQuery.sizeOf(context).height * 0.62, 460.0);
    final top = MediaQuery.paddingOf(context).top + 16;
    final slide = widget.slides.isEmpty ? null : widget.slides[_page];
    final caption = slide?.caption?.trim();

    return SizedBox(
      height: height,
      child: Listener(
        onPointerDown: (_) => _paused = true,
        onPointerUp: (_) => _paused = false,
        onPointerCancel: (_) => _paused = false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (widget.slides.isEmpty)
              ColoredBox(color: TerravaHomeColors.card)
            else
              PageView.builder(
                controller: _controller,
                itemCount: widget.slides.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final item = widget.slides[index];
                  return GestureDetector(
                    onTap: () {
                      final id = item.listingId;
                      if (id == null || id.isEmpty) return;
                      context.router.root.push(ListingDetailRoute(id: id));
                    },
                    child: CachedNetworkImage(
                      imageUrl: item.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) =>
                          ColoredBox(color: TerravaHomeColors.card),
                    ),
                  );
                },
              ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x99000000),
                      Color(0x22000000),
                      Color(0x00000000),
                      Color(0xCC000000),
                    ],
                    stops: [0, 0.28, 0.55, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, top, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IgnorePointer(
                    child: Text(
                      slide?.headline ?? "Explore the world's finest homes",
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: terravaDisplay(
                        fontSize: 36,
                        height: 1.05,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxHeight < 120) {
                          return const SizedBox.shrink();
                        }
                        return Align(
                          alignment: Alignment.bottomCenter,
                          child: RecentSearchesPanel(
                            controller: widget.searchController,
                            focusNode: widget.searchFocus,
                            onSelected: widget.onSubmit,
                            margin: const EdgeInsets.only(bottom: 8),
                            maxHeight: constraints.maxHeight - 8,
                          ),
                        );
                      },
                    ),
                  ),
                  _HeroSearch(
                    controller: widget.searchController,
                    focusNode: widget.searchFocus,
                    onFilter: widget.onFilter,
                    onSubmit: widget.onSubmit,
                  ),
                  if (widget.slides.length > 1) ...[
                    const SizedBox(height: 14),
                    IgnorePointer(
                      child: _HeroLines(
                        count: widget.slides.length,
                        page: _page,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  IgnorePointer(
                    child: SizedBox(
                      height: 20,
                      child: Text(
                        (caption == null || caption.isEmpty) ? '' : caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroLines extends StatelessWidget {
  const _HeroLines({required this.count, required this.page});

  final int count;
  final int page;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: i == page ? 48 : 28,
            height: 2,
            margin: const EdgeInsets.only(right: 8),
            color: Colors.white.withValues(alpha: i == page ? 1 : 0.45),
          ),
      ],
    );
  }
}

class _HeroSearch extends StatelessWidget {
  const _HeroSearch({
    required this.controller,
    required this.focusNode,
    required this.onFilter,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onFilter;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.black, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Find home',
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    height: 1.2,
                  ),
                ),
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  cursorColor: Colors.black,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 13,
                    height: 1.2,
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: onSubmit,
                  decoration: InputDecoration(
                    isDense: true,
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    hintText: 'Search by cities, regions, countries...',
                    hintStyle: GoogleFonts.inter(
                      color: const Color(0xFF8A8A8A),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: const Color(0xFFF2F2F2),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onFilter,
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.tune, size: 18, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HomesYoullLove extends StatelessWidget {
  const HomesYoullLove({
    super.key,
    required this.signedIn,
    required this.listings,
  });

  final bool signedIn;
  final List<MapListingPin> listings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, color: TerravaHomeColors.ink, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Homes you'll love",
                  style: terravaDisplay(fontSize: 30),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!signedIn) ...[
            Text(
              'Activate personalized recommendations based on your browsing activity.',
              style: GoogleFonts.inter(
                color: TerravaHomeColors.muted,
                fontSize: 15,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.router.root.push(SignInRoute()),
              child: const Text('Sign in now'),
            ),
          ] else if (listings.isEmpty)
            Text(
              'Open a few homes and recommendations will show up here.',
              style: GoogleFonts.inter(
                color: TerravaHomeColors.muted,
                height: 1.4,
              ),
            )
          else
            SizedBox(
              height: 236,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: listings.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return _HomeListingCard(listing: listings[index]);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class PromoCardList extends ConsumerStatefulWidget {
  const PromoCardList({super.key, required this.cards});

  final List<PromoCard> cards;

  @override
  ConsumerState<PromoCardList> createState() => _PromoCardListState();
}

class _PromoCardListState extends ConsumerState<PromoCardList> {
  final _hidden = <String>{};

  @override
  Widget build(BuildContext context) {
    final visible = widget.cards
        .where((card) => !_hidden.contains(card.id))
        .toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        children: [
          for (final card in visible) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
              decoration: BoxDecoration(
                color: TerravaHomeColors.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Icon(
                          promoIcon(card.icon),
                          color: TerravaHomeColors.ink,
                          size: 28,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => setState(() => _hidden.add(card.id)),
                        icon: Icon(Icons.close, color: TerravaHomeColors.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(card.title, style: terravaDisplay(fontSize: 32)),
                  if (card.body.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      card.body,
                      style: GoogleFonts.inter(
                        color: TerravaHomeColors.muted,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (card.buttons.isNotEmpty) const SizedBox(height: 18),
                  for (var i = 0; i < card.buttons.length && i < 3; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () =>
                          openPromoButton(context, ref, card.buttons[i]),
                      child: Text(card.buttons[i].label),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class AgentsForYou extends StatelessWidget {
  const AgentsForYou({super.key, required this.agents});

  final List<HomeAgent> agents;

  @override
  Widget build(BuildContext context) {
    if (agents.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: 'Agents for you',
      child: SizedBox(
        height: 318,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: agents.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final agent = agents[index];
            return Container(
              width: 196,
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
              decoration: BoxDecoration(
                color: TerravaHomeColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: TerravaHomeColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: _AgentAvatar(url: agent.profileImageUrl)),
                  const SizedBox(height: 14),
                  Text(
                    agent.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    agent.yearsOnPlatform,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: TerravaHomeColors.muted,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    formatListingCount(agent.listingCount),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: TerravaHomeColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => context.router.root.push(
                      AgentProfileRoute(id: agent.id),
                    ),
                    child: const Text('View profile'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AgentAvatar extends StatelessWidget {
  const _AgentAvatar({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: TerravaHomeColors.border,
      child: Icon(Icons.person_outline, color: TerravaHomeColors.ink, size: 32),
    );
    return ClipOval(
      child: SizedBox(
        width: 92,
        height: 92,
        child: url == null || url!.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

class HomeStories extends StatelessWidget {
  const HomeStories({super.key, required this.stories});

  final List<HomeStory> stories;

  @override
  Widget build(BuildContext context) {
    if (stories.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: 'Stories',
      child: SizedBox(
        height: 280,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: stories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) => _StoryCard(story: stories[index]),
        ),
      ),
    );
  }
}

class HomeNewsletter extends ConsumerStatefulWidget {
  const HomeNewsletter({super.key});

  @override
  ConsumerState<HomeNewsletter> createState() => _HomeNewsletterState();
}

class _HomeNewsletterState extends ConsumerState<HomeNewsletter> {
  final _email = TextEditingController();
  var _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _message = 'Enter a valid email.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final status = await ref.read(homeRepositoryProvider).subscribe(email);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = status == 'already_subscribed'
            ? "You're already subscribed."
            : "You're on the list.";
      });
      if (status == 'subscribed') _email.clear();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        decoration: BoxDecoration(
          color: TerravaHomeColors.newsletter,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Join our weekly newsletter',
              style: terravaDisplay(fontSize: 34, height: 1.05),
            ),
            const SizedBox(height: 14),
            Text(
              'New homes and stories, once in a while.',
              style: GoogleFonts.inter(
                color: TerravaHomeColors.muted,
                fontSize: 15,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              cursorColor: TerravaHomeColors.ink,
              style: GoogleFonts.inter(color: TerravaHomeColors.ink, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Type your email',
                hintStyle: GoogleFonts.inter(
                  color: TerravaHomeColors.muted,
                  fontSize: 15,
                ),
                filled: true,
                fillColor: TerravaHomeColors.field,
                border: const OutlineInputBorder(borderSide: BorderSide.none),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide.none,
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'Joining...' : 'Join now'),
            ),
            const SizedBox(height: 10),
            Text(
              'No spam, unsubscribe any time.',
              style: GoogleFonts.inter(
                color: TerravaHomeColors.muted,
                fontSize: 12,
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: 8),
              Text(
                _message!,
                style: GoogleFonts.inter(
                  color: TerravaHomeColors.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PopularSearches extends ConsumerWidget {
  const PopularSearches({super.key, required this.searches});

  final List<PopularSearch> searches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (searches.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: 'Popular searches',
      child: SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: searches.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final search = searches[index];
            final image = search.imageUrl;
            return GestureDetector(
              onTap: () => openMapSearch(context, ref, search.query),
              child: Container(
                width: 280,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: TerravaHomeColors.card,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 96,
                      height: 96,
                      child: image == null || image.isEmpty
                          ? ColoredBox(color: TerravaHomeColors.border)
                          : CachedNetworkImage(
                              imageUrl: image,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => ColoredBox(
                                color: TerravaHomeColors.border,
                              ),
                            ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              search.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatListingCount(search.listingCount),
                              style: GoogleFonts.inter(
                                color: TerravaHomeColors.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: TerravaHomeColors.ink),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeListingCard extends StatelessWidget {
  const _HomeListingCard({required this.listing});

  final MapListingPin listing;

  @override
  Widget build(BuildContext context) {
    final price = formatListingPrice(
      price: listing.price,
      currency: listing.currency,
      transactionType: listing.transactionType,
      pricePeriod: listing.pricePeriod,
      propertyType: listing.propertyType,
      landSize: listing.landSize,
    );
    return GestureDetector(
      onTap: () => context.router.root.push(ListingDetailRoute(id: listing.id)),
      child: SizedBox(
        width: 210,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 148,
                width: double.infinity,
                child: listing.thumbnailUrl == null
                    ? ColoredBox(color: TerravaHomeColors.card)
                    : CachedNetworkImage(
                        imageUrl: listing.thumbnailUrl!,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              listing.city ?? 'Nearby',
              style: GoogleFonts.inter(
                color: TerravaHomeColors.muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              listing.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: TerravaHomeColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryCard extends StatefulWidget {
  const _StoryCard({required this.story});

  final HomeStory story;

  @override
  State<_StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<_StoryCard> {
  var _visible = false;

  Future<void> _open() async {
    final uri = Uri.tryParse(widget.story.linkUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final preview =
        story.thumbnailUrl ?? (story.isVideo ? null : story.mediaUrl);
    return SizedBox(
      width: 230,
      child: GestureDetector(
        onTap: _open,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (story.isVideo)
                VisibilityDetector(
                  key: Key('story-${story.id}'),
                  onVisibilityChanged: (info) {
                    final visible = info.visibleFraction > 0;
                    if (visible != _visible && mounted) {
                      setState(() => _visible = visible);
                    }
                  },
                  child: _visible
                      ? _StoryClip(url: story.mediaUrl)
                      : _StoryStill(url: preview),
                )
              else
                _StoryStill(url: preview),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xCC000000)],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 14,
                child: Text(
                  story.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: terravaDisplay(
                    fontSize: 18,
                    height: 1.15,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryStill extends StatelessWidget {
  const _StoryStill({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return ColoredBox(color: TerravaHomeColors.card);
    }
    return CachedNetworkImage(imageUrl: url!, fit: BoxFit.cover);
  }
}

class _StoryClip extends StatefulWidget {
  const _StoryClip({required this.url});

  final String url;

  @override
  State<_StoryClip> createState() => _StoryClipState();
}

class _StoryClipState extends State<_StoryClip> {
  VideoPlayerController? _controller;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;
    controller
      ..setVolume(0)
      ..initialize()
          .then((_) {
            if (!mounted) return;
            controller.addListener(_capAtFiveSeconds);
            controller.play();
            setState(() {});
          })
          .catchError((_) {
            if (mounted) setState(() => _failed = true);
          });
  }

  void _capAtFiveSeconds() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.position >= const Duration(seconds: 5)) {
      controller.seekTo(Duration.zero);
      controller.play();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_capAtFiveSeconds);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed || controller == null) {
      return ColoredBox(color: TerravaHomeColors.card);
    }
    if (!controller.value.isInitialized) {
      return ColoredBox(
        color: TerravaHomeColors.card,
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    final size = controller.value.size;
    if (size.width <= 0 || size.height <= 0) {
      return ColoredBox(color: TerravaHomeColors.card);
    }
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: terravaDisplay(fontSize: 30)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
