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
