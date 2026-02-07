import 'package:dio/dio.dart';
import 'api_response.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final ApiError? apiError;

  const ApiException({
    required this.message,
    this.statusCode,
    this.apiError,
  });

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
            message: 'Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException(message: 'No internet connection.');
      case DioExceptionType.badResponse:
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          final error = data['error'] != null
              ? ApiError.fromJson(data['error'] as Map<String, dynamic>)
              : null;
          return ApiException(
            message: error?.message ??
                data['message'] as String? ??
                'Server error',
            statusCode: e.response?.statusCode,
            apiError: error,
          );
        }
        return ApiException(
          message: 'Server error (${e.response?.statusCode})',
          statusCode: e.response?.statusCode,
        );
      case DioExceptionType.cancel:
        return const ApiException(message: 'Request cancelled.');
      default:
        return ApiException(
            message: e.message ?? 'Unexpected error occurred.');
    }
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}
