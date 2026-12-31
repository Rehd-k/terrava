import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terrava/features/auth/data/auth_models.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';
import 'package:terrava/features/search_history/data/search_history_repository.dart';
import 'package:terrava/features/search_history/presentation/recent_searches_panel.dart';
import 'package:terrava/features/search_history/providers/search_history_provider.dart';

class _Session extends AuthSessionNotifier {
  _Session(this.user);
  final AuthUser? user;

  @override
  Future<AuthUser?> build() async => user;
}

SearchHistoryItem _item(String query) =>
    SearchHistoryItem(id: query, query: query, searchedAt: DateTime(2026));

class _FakeRepo extends SearchHistoryRepository {
  _FakeRepo(this.items) : super(Dio());
  List<SearchHistoryItem> items;
  bool fail = false;

  @override
  Future<List<SearchHistoryItem>> list() async => [...items];

  @override
  Future<void> remove(String id) async {
    if (fail) throw Exception('offline');
    items = items.where((e) => e.id != id).toList();
  }

  @override
  Future<void> clear() async => items = [];
}

class _MemoryStore extends GuestSearchHistoryStore {
  _MemoryStore() : super(const FlutterSecureStorage());
  List<SearchHistoryItem> items = [];

  @override
  Future<List<SearchHistoryItem>> load() async => items;

  @override
  Future<void> save(List<SearchHistoryItem> next) async => items = next;
}

const _user = AuthUser(
  id: 'u1',
  name: 'Ada',
  email: 'ada@example.com',
  verificationStatus: 'VERIFIED',
  accountStatus: 'ACTIVE',
  role: 'USER',
);

void main() {
  test('guest searches are deduplicated and kept on device', () async {
    final store = _MemoryStore();
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(() => _Session(null)),
        guestSearchHistoryStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authSessionProvider.future);
    final notifier = container.read(searchHistoryProvider.notifier);

    await notifier.remember('Ewet  Housing');
    await notifier.remember('Itam');
    await notifier.remember('ewet housing');
    expect(store.items.map((e) => e.query), ['ewet housing', 'itam']);

    await notifier.clear();
    expect(store.items, isEmpty);
  });

  test('a failed removal restores the signed-in history', () async {
    final repo = _FakeRepo([_item('uyo')])..fail = true;
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(() => _Session(_user)),
        searchHistoryRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authSessionProvider.future);
    final items = await container.read(searchHistoryProvider.future);

    await expectLater(
      container.read(searchHistoryProvider.notifier).remove(items.first),
      throwsException,
    );
    expect(container.read(searchHistoryProvider).value, hasLength(1));
  });

  testWidgets('panel selects, removes and clears searches', (tester) async {
    final repo = _FakeRepo([_item('uyo'), _item('itam'), _item('ewet')]);
    final controller = TextEditingController();
    final focus = FocusNode();
    String? selected;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(() => _Session(_user)),
          searchHistoryRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextField(controller: controller, focusNode: focus),
                RecentSearchesPanel(
                  controller: controller,
                  focusNode: focus,
                  onSelected: (query) => selected = query,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Recent searches'), findsNothing);

    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('Recent searches'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove search').first);
    await tester.pumpAndSettle();
    expect(repo.items.map((e) => e.query), ['itam', 'ewet']);

    await tester.tap(find.text('itam'));
    await tester.pumpAndSettle();
    expect(selected, 'itam');
    expect(find.text('Recent searches'), findsNothing);

    controller.clear();
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(repo.items, isEmpty);
    expect(find.text('Recent searches'), findsNothing);
  });
}
