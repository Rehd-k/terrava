import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_client.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/features/home/data/home_models.dart';

class HomeRepository {
  HomeRepository(this._dio);

  final Dio _dio;

  Future<HomeFeed> fetchFeed() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/home');
      return HomeFeed.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<AgentProfile> fetchAgent(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/home/agents/$id',
      );
      return AgentProfile.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<String> subscribe(String email) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/home/newsletter',
        data: {'email': email.trim()},
      );
      return response.data?['status'] as String? ?? 'subscribed';
    } on DioException catch (error) {
      throw _map(error);
    }
  }
}

class HomeAdminRepository {
  HomeAdminRepository(this._dio);

  final Dio _dio;

  Future<List<HeroSlide>> fetchSlides() =>
      _list('/admin/home/slides', HeroSlide.fromJson);

  Future<HeroSlide> saveSlide({
    String? id,
    required String imageUrl,
    required String headline,
    String? listingId,
    required bool active,
  }) {
    final data = {
      'imageUrl': imageUrl.trim(),
      'headline': headline.trim(),
      'active': active,
      'listingId': listingId?.trim().isEmpty ?? true ? null : listingId!.trim(),
    };
    return _save(
      id == null ? '/admin/home/slides' : '/admin/home/slides/$id',
      data,
      id == null,
      HeroSlide.fromJson,
    );
  }

  Future<void> reorderSlides(List<String> ids) =>
      _reorder('/admin/home/slides/reorder', ids);

  Future<List<PromoCard>> fetchPromos() =>
      _list('/admin/home/promos', PromoCard.fromJson);

  Future<PromoCard> savePromo({
    String? id,
    required String icon,
    required String title,
    required String body,
    required bool active,
    required List<PromoButton> buttons,
  }) {
    final data = {
      'icon': icon,
      'title': title.trim(),
      'body': body.trim(),
      'active': active,
      'buttons': buttons.map((button) => button.toJson()).toList(),
    };
    return _save(
      id == null ? '/admin/home/promos' : '/admin/home/promos/$id',
      data,
      id == null,
      PromoCard.fromJson,
    );
  }

  Future<void> reorderPromos(List<String> ids) =>
      _reorder('/admin/home/promos/reorder', ids);

  Future<List<HomeStory>> fetchStories() =>
      _list('/admin/home/stories', HomeStory.fromJson);

  Future<HomeStory> saveStory({
    String? id,
    required String title,
    required String mediaType,
    required String mediaUrl,
    String? thumbnailUrl,
    required String linkUrl,
    required bool active,
  }) {
    final data = {
      'title': title.trim(),
      'mediaType': mediaType,
      'mediaUrl': mediaUrl.trim(),
      'thumbnailUrl': thumbnailUrl?.trim().isEmpty ?? true
          ? null
          : thumbnailUrl!.trim(),
      'linkUrl': linkUrl.trim(),
      'active': active,
    };
    return _save(
      id == null ? '/admin/home/stories' : '/admin/home/stories/$id',
      data,
      id == null,
      HomeStory.fromJson,
    );
  }

  Future<void> reorderStories(List<String> ids) =>
      _reorder('/admin/home/stories/reorder', ids);

  Future<List<PopularSearch>> fetchSearches() =>
      _list('/admin/home/searches', PopularSearch.fromJson);

  Future<PopularSearch> saveSearch({
    String? id,
    required String label,
    required String query,
    required bool active,
  }) {
    final data = {
      'label': label.trim(),
      'query': query.trim(),
      'active': active,
    };
    return _save(
      id == null ? '/admin/home/searches' : '/admin/home/searches/$id',
      data,
      id == null,
      PopularSearch.fromJson,
    );
  }

  Future<void> reorderSearches(List<String> ids) =>
      _reorder('/admin/home/searches/reorder', ids);

  Future<List<HomeAgent>> fetchAgents() =>
      _list('/admin/home/agents', HomeAgent.fromJson);

  Future<HomeAgent> updateAgent(
    String id, {
    bool? featuredOnHome,
    int? homeSortOrder,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/admin/home/agents/$id',
        data: {
          if (featuredOnHome != null) 'featuredOnHome': featuredOnHome,
          if (homeSortOrder != null) 'homeSortOrder': homeSortOrder,
        },
      );
      return HomeAgent.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<void> reorderAgents(List<String> ids) =>
      _reorder('/admin/home/agents/reorder', ids);

  Future<List<NewsletterSubscriber>> fetchSubscribers() =>
      _list('/admin/home/subscribers', NewsletterSubscriber.fromJson);

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic> json) parse,
  ) async {
    try {
      final response = await _dio.get<List<dynamic>>(path);
      return (response.data ?? const [])
          .map((item) => parse(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<T> _save<T>(
    String path,
    Map<String, dynamic> data,
    bool create,
    T Function(Map<String, dynamic> json) parse,
  ) async {
    try {
      final response = create
          ? await _dio.post<Map<String, dynamic>>(path, data: data)
          : await _dio.patch<Map<String, dynamic>>(path, data: data);
      return parse(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<void> _reorder(String path, List<String> ids) async {
    try {
      await _dio.post<dynamic>(path, data: {'ids': ids});
    } on DioException catch (error) {
      throw _map(error);
    }
  }
}

Exception _map(DioException error) {
  final wrapped = error.error;
  if (wrapped is ApiException) return wrapped;
  return ApiException(message: error.message ?? 'Request failed');
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(apiClientProvider));
});

final homeAdminRepositoryProvider = Provider<HomeAdminRepository>((ref) {
  return HomeAdminRepository(ref.watch(apiClientProvider));
});
