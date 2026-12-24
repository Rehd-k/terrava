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

Exception _map(DioException error) {
  final wrapped = error.error;
  if (wrapped is ApiException) return wrapped;
  return ApiException(message: error.message ?? 'Request failed');
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(apiClientProvider));
});
