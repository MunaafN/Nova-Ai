import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../errors/failures.dart';

class ApiClient {
  final Dio _dio;

  ApiClient({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint('ApiClient: $obj'),
      ),
    );
  }

  Future<Response> post(
    String url, {
    required dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ServerFailure('Unexpected network error: $e');
    }
  }

  Future<Response> get(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ServerFailure('Unexpected network error: $e');
    }
  }

  Failure _handleDioError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response?.statusCode;
      final statusMessage = error.response?.statusMessage;
      final data = error.response?.data;

      // Extract error message from API response if possible
      String detailedMessage = '';
      if (data is Map) {
        if (data['error'] is Map) {
          detailedMessage = data['error']['message'] ?? '';
        } else if (data['error'] is String) {
          detailedMessage = data['error'];
        } else if (data['message'] != null) {
          detailedMessage = data['message'];
        }
      }

      final message = detailedMessage.isNotEmpty
          ? detailedMessage
          : (statusMessage ?? 'Server Error ($statusCode)');

      if (statusCode == 401 || statusCode == 403) {
        return AuthFailure(
          'Unauthorized: Please check your API key ($message)',
        );
      }
      if (statusCode == 429) {
        return const RateLimitFailure();
      }
      return ServerFailure('Server error ($statusCode): $message');
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const NetworkFailure(
          'Unable to connect to the server. Please check your internet connection.',
        );
      default:
        return NetworkFailure('Network connection error: ${error.message}');
    }
  }
}
