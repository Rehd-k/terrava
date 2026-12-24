import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/features/social_hub/data/social_models.dart';
import 'package:terrava/features/social_hub/data/social_repository.dart';

final socialAccountsProvider =
    FutureProvider.autoDispose<List<SocialAccount>>((ref) async {
  return ref.watch(socialRepositoryProvider).listAccounts();
});

final socialPublicationsProvider =
    FutureProvider.autoDispose<List<SocialPublicationSummary>>((ref) async {
  return ref.watch(socialRepositoryProvider).listPublications();
});

final socialGuideProvider = FutureProvider.autoDispose
    .family<SocialConnectionGuide, String>((ref, platform) async {
  return ref.watch(socialRepositoryProvider).getGuide(platform);
});
