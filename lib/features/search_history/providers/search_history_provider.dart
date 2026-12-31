import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/search_history/data/search_history_repository.dart';

class SearchHistoryNotifier extends AsyncNotifier<List<SearchHistoryItem>> {
  String? _userId;

  @override
  Future<List<SearchHistoryItem>> build() async {
    final userId = ref.watch(
      authSessionProvider.select((auth) => auth.asData?.value?.id),
    );
    _userId = userId;
    if (userId == null) {
      return ref.read(guestSearchHistoryStoreProvider).load();
    }
    return ref.read(searchHistoryRepositoryProvider).list();
  }

  List<SearchHistoryItem> get _items => state.asData?.value ?? const [];

  Future<void> _settle() async {
    try {
      await future;
    } catch (_) {}
  }

  /// Called after a search has run. Signed-in searches are already stored
  /// by the server, so this reloads them; guest searches are kept locally.
  Future<void> remember(String query) async {
    final normalized = normalizeSearchQuery(query);
    if (normalized.isEmpty) return;
    try {
      await ref.read(authSessionProvider.future);
    } catch (_) {}
    if (!ref.mounted) return;
    await _settle();
    if (!ref.mounted) return;

    final userId = _userId;
    if (userId == null) {
      final next = [
        SearchHistoryItem(
          id: normalized,
          query: normalized,
          searchedAt: DateTime.now(),
        ),
        ..._items.where((item) => item.query != normalized),
      ].take(searchHistoryLimit).toList();
      state = AsyncData(next);
      await ref.read(guestSearchHistoryStoreProvider).save(next);
      return;
    }

    try {
      final next = await ref.read(searchHistoryRepositoryProvider).list();
      if (ref.mounted && _userId == userId) state = AsyncData(next);
    } catch (_) {}
  }

  Future<void> remove(SearchHistoryItem item) {
    return _change(
      _items.where((e) => e.query != item.query).toList(),
      (repo) => repo.remove(item.id),
    );
  }

  Future<void> clear() => _change(const [], (repo) => repo.clear());

  Future<void> _change(
    List<SearchHistoryItem> next,
    Future<void> Function(SearchHistoryRepository repo) remote,
  ) async {
    final previous = _items;
    final userId = _userId;
    state = AsyncData(next);
    if (userId == null) {
      await ref.read(guestSearchHistoryStoreProvider).save(next);
      return;
    }
    try {
      await remote(ref.read(searchHistoryRepositoryProvider));
    } catch (_) {
      if (ref.mounted && _userId == userId) state = AsyncData(previous);
      rethrow;
    }
  }
}

final searchHistoryProvider =
    AsyncNotifierProvider<SearchHistoryNotifier, List<SearchHistoryItem>>(
      SearchHistoryNotifier.new,
    );
