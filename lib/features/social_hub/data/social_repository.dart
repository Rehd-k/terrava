import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_client.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/features/social_hub/data/social_models.dart';

final socialRepositoryProvider = Provider<SocialRepository>((ref) {
  return SocialRepository(ref.watch(apiClientProvider));
});

class SocialRepository {
  SocialRepository(this._dio);

  final Dio _dio;

  Future<List<SocialAccount>> listAccounts() async {
    try {
      final response = await _dio.get<List<dynamic>>('/social/accounts');
      return (response.data ?? const [])
          .whereType<Map>()
          .map((e) => SocialAccount.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<SocialConnectionGuide> getGuide(String platform) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/social/guides/$platform',
      );
      return SocialConnectionGuide.fromJson(response.data!);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<String> startOAuth(String platform) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/social/oauth/$platform/start',
      );
      return response.data!['url'] as String;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> disconnect(String accountId) async {
    try {
      await _dio.delete('/social/accounts/$accountId');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<GeneratedCaptions> generateCaptions({
    required String listingId,
    String? tone,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/social/captions/generate',
        data: {
          'listingId': listingId,
          if (tone != null) 'tone': tone,
        },
      );
      return GeneratedCaptions.fromJson(response.data!);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<Map<String, dynamic>> composePreview({
    required String listingId,
    required List<String> platforms,
    List<String>? mediaIds,
    bool includeCta = true,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/social/publications/compose-preview',
        data: {
          'listingId': listingId,
          'platforms': platforms,
          if (mediaIds != null) 'mediaIds': mediaIds,
          'includeCta': includeCta,
        },
      );
      return response.data!;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<SocialPublicationSummary> createPublication({
    required String listingId,
    required List<Map<String, String>> targets,
    List<String>? mediaIds,
    bool includeCta = true,
    List<String>? manualChannels,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/social/publications',
        data: {
          'listingId': listingId,
          'targets': targets,
          if (mediaIds != null) 'mediaIds': mediaIds,
          'includeCta': includeCta,
          if (manualChannels != null) 'manualChannels': manualChannels,
        },
      );
      return SocialPublicationSummary.fromJson(response.data!);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<List<SocialPublicationSummary>> listPublications() async {
    try {
      final response = await _dio.get<List<dynamic>>('/social/publications');
      return (response.data ?? const [])
          .whereType<Map>()
          .map(
            (e) => SocialPublicationSummary.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<SocialPublicationSummary> getPublication(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/social/publications/$id',
      );
      return SocialPublicationSummary.fromJson(response.data!);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> retryPost(String postId) async {
    try {
      await _dio.post('/social/posts/$postId/retry');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> markManual(String postId, {String? externalUrl}) async {
    try {
      await _dio.post(
        '/social/posts/$postId/mark-manual',
        data: {if (externalUrl != null) 'externalUrl': externalUrl},
      );
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await _dio.delete('/social/posts/$postId');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> editCaption(String postId, String caption) async {
    try {
      await _dio.patch('/social/posts/$postId', data: {'caption': caption});
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<SocialAnalytics> getAnalytics(String postId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/social/posts/$postId/analytics',
      );
      return SocialAnalytics.fromJson(response.data!);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Exception _map(DioException e) {
    final error = e.error;
    if (error is ApiException) return error;
    return ApiException(message: e.message ?? 'Social Hub request failed');
  }
}
