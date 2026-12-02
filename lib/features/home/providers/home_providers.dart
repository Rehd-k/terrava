import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/features/home/data/home_models.dart';
import 'package:terrava/features/home/data/home_repository.dart';

final homeFeedProvider = FutureProvider.autoDispose<HomeFeed>((ref) {
  return ref.watch(homeRepositoryProvider).fetchFeed();
});

final agentProfileProvider = FutureProvider.autoDispose
    .family<AgentProfile, String>((ref, id) {
      return ref.watch(homeRepositoryProvider).fetchAgent(id);
    });

final adminHeroSlidesProvider = FutureProvider.autoDispose<List<HeroSlide>>((
  ref,
) {
  return ref.watch(homeAdminRepositoryProvider).fetchSlides();
});

final adminPromosProvider = FutureProvider.autoDispose<List<PromoCard>>((ref) {
  return ref.watch(homeAdminRepositoryProvider).fetchPromos();
});

final adminStoriesProvider = FutureProvider.autoDispose<List<HomeStory>>((
  ref,
) {
  return ref.watch(homeAdminRepositoryProvider).fetchStories();
});

final adminHomeAgentsProvider = FutureProvider.autoDispose<List<HomeAgent>>((
  ref,
) {
  return ref.watch(homeAdminRepositoryProvider).fetchAgents();
});

final adminPopularSearchesProvider =
    FutureProvider.autoDispose<List<PopularSearch>>((ref) {
      return ref.watch(homeAdminRepositoryProvider).fetchSearches();
    });

final adminSubscribersProvider =
    FutureProvider.autoDispose<List<NewsletterSubscriber>>((ref) {
      return ref.watch(homeAdminRepositoryProvider).fetchSubscribers();
    });
