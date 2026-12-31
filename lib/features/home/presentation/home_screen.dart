import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/home/presentation/home_actions.dart';
import 'package:terrava/features/home/presentation/home_sections.dart';
import 'package:terrava/features/home/providers/home_providers.dart';

@RoutePage()
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(homeFeedProvider);
    final user = ref.watch(authSessionProvider).asData?.value;
    ref.listen(authSessionProvider, (previous, next) {
      final before = previous?.asData?.value?.id;
      final after = next.asData?.value?.id;
      if (before != after) {
        ref.invalidate(homeFeedProvider);
      }
    });

    final bottom = MediaQuery.paddingOf(context).bottom + 108;
    return Theme(
      data: buildTerravaHomeTheme(),
      child: Scaffold(
        backgroundColor: TerravaHomeColors.background,
        body: feed.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => ref.invalidate(homeFeedProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (data) {
            final signedIn = user != null;
            return RefreshIndicator(
              color: TerravaHomeColors.ink,
              backgroundColor: TerravaHomeColors.card,
              onRefresh: () async {
                ref.invalidate(homeFeedProvider);
                await ref.read(homeFeedProvider.future);
              },
              child: ListView(
                padding: EdgeInsets.only(bottom: bottom),
                children: [
                  HomeHero(
                    slides: data.slides,
                    searchController: _searchController,
                    searchFocus: _searchFocus,
                    onFilter: () => openMapFilters(context, ref),
                    onSubmit: (query) {
                      _searchFocus.unfocus();
                      openMapSearch(context, ref, query);
                    },
                  ),
                  HomesYoullLove(
                    signedIn: signedIn,
                    listings: signedIn
                        ? data.recommendations.listings
                        : const [],
                  ),
                  PromoCardList(cards: data.promos),
                  const HomeNewsletter(),
                  PopularSearches(searches: data.popularSearches),
                  AgentsForYou(agents: data.agents),
                  HomeStories(stories: data.stories),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
