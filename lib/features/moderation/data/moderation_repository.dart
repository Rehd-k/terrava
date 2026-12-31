import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_client.dart';
import 'package:terrava/core/network/api_exception.dart';

enum ReportTarget {
  listing('LISTING'),
  user('USER'),
  message('MESSAGE');

  const ReportTarget(this.apiValue);

  final String apiValue;
}

const reportReasons = <(String, String)>[
  ('SCAM', 'Scam or fraud'),
  ('FAKE', 'Fake or misleading'),
  ('INAPPROPRIATE', 'Offensive or inappropriate'),
  ('HARASSMENT', 'Harassment or abuse'),
  ('SPAM', 'Spam'),
  ('OTHER', 'Something else'),
];

class BlockedUser {
  const BlockedUser({
    required this.userId,
    required this.name,
    this.profileImageUrl,
    required this.blockedAt,
  });

  final String userId;
  final String name;
  final String? profileImageUrl;
  final DateTime blockedAt;

  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    return BlockedUser(
      userId: json['userId'] as String,
      name: json['name'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      blockedAt: DateTime.parse(json['blockedAt'] as String).toLocal(),
    );
  }
}

class ModerationRepository {
  ModerationRepository(this._dio);

  final Dio _dio;

  Future<void> report({
    required ReportTarget target,
    required String targetId,
    required String reason,
    String? details,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/reports',
        data: {
          'targetType': target.apiValue,
          'targetId': targetId,
          'reason': reason,
          if (details != null && details.trim().isNotEmpty)
            'details': details.trim(),
        },
      );
    } on DioException catch (e) {
      throw _map(e, 'Could not send report');
    }
  }

  Future<List<BlockedUser>> listBlocked() async {
    try {
      final response = await _dio.get<List<dynamic>>('/blocks');
      return (response.data ?? const [])
          .map((e) => BlockedUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _map(e, 'Could not load blocked people');
    }
  }

  Future<void> block(String userId) async {
    try {
      await _dio.put<Map<String, dynamic>>('/blocks/$userId');
    } on DioException catch (e) {
      throw _map(e, 'Could not block this person');
    }
  }

  Future<void> unblock(String userId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/blocks/$userId');
    } on DioException catch (e) {
      throw _map(e, 'Could not unblock this person');
    }
  }

  Exception _map(DioException e, String fallback) {
    if (e.type == DioExceptionType.cancel) {
      return e;
    }
    final error = e.error;
    if (error is ApiException) return error;
    return ApiException(message: e.message ?? fallback);
  }
}

final moderationRepositoryProvider = Provider<ModerationRepository>((ref) {
  return ModerationRepository(ref.watch(apiClientProvider));
});
