import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_client.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/features/roommates/data/roommate_models.dart';

class RoommateRepository {
  RoommateRepository(this._dio);

  final Dio _dio;

  Future<RoommatePage> list({String? cursor}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/roommates',
        queryParameters: {if (cursor != null) 'cursor': cursor},
      );
      return RoommatePage.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<RoommateProfileView> fetchProfile(String userId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/roommates/$userId',
      );
      return RoommateProfileView.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<MyRoommateProfile?> fetchMine() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/roommates/me');
      final profile = response.data?['profile'];
      if (profile == null) {
        return null;
      }
      return MyRoommateProfile.fromJson(profile as Map<String, dynamic>);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<MyRoommateProfile> publish({
    required String role,
    required String area,
    int? radiusKm,
    required int monthlyAmount,
    required String moveInMonth,
    String? bio,
    String? listingId,
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/roommates/me',
        data: {
          'role': role,
          'area': area,
          if (radiusKm != null) 'radiusKm': radiusKm,
          'monthlyAmount': monthlyAmount,
          'moveInMonth': moveInMonth,
          'bio': (bio ?? '').trim(),
          if (listingId != null || role == 'HAVE_PLACE') 'listingId': listingId,
        },
      );
      return MyRoommateProfile.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<MyRoommateProfile> takeDown() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/roommates/me/takedown',
      );
      return MyRoommateProfile.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<RoommateSwipeResult> swipe({
    required String userId,
    required bool like,
    String? reason,
  }) async {
    try {
      final note = reason?.trim();
      final response = await _dio.post<Map<String, dynamic>>(
        '/roommates/$userId/swipe',
        data: {
          'direction': like ? 'LIKE' : 'PASS',
          if (!like && note != null && note.isNotEmpty) 'reason': note,
        },
      );
      return RoommateSwipeResult.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<void> report({required String userId, required String reason}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/roommates/$userId/report',
        data: {'reason': reason},
      );
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<List<AdminRoommateReport>> fetchAdminQueue() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/admin/roommates/reports',
      );
      return (response.data ?? const [])
          .map(
            (item) =>
                AdminRoommateReport.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<AdminRoommateReport> fetchAdminReport(String userId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/roommates/reports/$userId',
      );
      return AdminRoommateReport.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<AdminRoommateReport> dismissReports(String userId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/roommates/reports/$userId/dismiss',
      );
      return AdminRoommateReport.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<AdminRoommateReport> adminTakeDown(String userId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/roommates/reports/$userId/takedown',
      );
      return AdminRoommateReport.fromJson(response.data!);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Exception _map(DioException error) {
    if (error.type == DioExceptionType.cancel) {
      return error;
    }
    final mapped = error.error;
    if (mapped is ApiException) {
      return mapped;
    }
    return ApiException(message: error.message ?? 'Roommate request failed');
  }
}

final roommateRepositoryProvider = Provider<RoommateRepository>((ref) {
  return RoommateRepository(ref.watch(apiClientProvider));
});
