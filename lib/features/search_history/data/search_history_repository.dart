import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:terrava/core/network/api_client.dart';
import 'package:terrava/core/network/api_exception.dart';

const searchHistoryLimit = 10;

String normalizeSearchQuery(String query) =>
    query.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

class SearchHistoryItem {
  const SearchHistoryItem({
    required this.id,
    required this.query,
    required this.searchedAt,
  });

  final String id;
  final String query;
  final DateTime searchedAt;

  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) {
    return SearchHistoryItem(
      id: json['id'] as String,
      query: json['query'] as String,
      searchedAt:
          DateTime.tryParse(json['searchedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'query': query,
    'searchedAt': searchedAt.toIso8601String(),
  };
}

class SearchHistoryRepository {
  SearchHistoryRepository(this._dio);

  final Dio _dio;

  Future<List<SearchHistoryItem>> list() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/search/history',
        queryParameters: {'limit': searchHistoryLimit},
      );
      return (response.data ?? const [])
          .map((e) => SearchHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> remove(String id) async {
    try {
      await _dio.delete<void>('/search/history/$id');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> clear() async {
    try {
      await _dio.delete<void>('/search/history');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Exception _map(DioException e) {
    final error = e.error;
    if (error is ApiException) return error;
    return ApiException(message: e.message ?? 'Search history request failed');
  }
}

/// Recent searches for signed-out visitors, kept on this device only.
class GuestSearchHistoryStore {
  GuestSearchHistoryStore(this._storage);

  static const _key = 'guest_search_history';

  final FlutterSecureStorage _storage;

  Future<List<SearchHistoryItem>> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) return const [];
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => SearchHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> save(List<SearchHistoryItem> items) async {
    try {
      if (items.isEmpty) {
        await _storage.delete(key: _key);
      } else {
        await _storage.write(
          key: _key,
          value: jsonEncode(items.map((e) => e.toJson()).toList()),
        );
      }
    } catch (_) {}
  }
}

final searchHistoryRepositoryProvider = Provider<SearchHistoryRepository>((
  ref,
) {
  return SearchHistoryRepository(ref.watch(apiClientProvider));
});

final guestSearchHistoryStoreProvider = Provider<GuestSearchHistoryStore>((
  ref,
) {
  return GuestSearchHistoryStore(const FlutterSecureStorage());
});
