import 'package:app_core/app_core.dart';
import 'package:dio/dio.dart';

import 'auth/network_request_flags.dart';

/// Legacy API client wrapper around Dio.
///
/// Provides convenience helpers that:
/// - enforce 2xx status codes
/// - normalize list/map payloads
/// - map Dio exceptions into [AppException] types
///
/// Prefer the app-level `APIService` for new code. This client is kept for
/// legacy features and scripts.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  /// Perform a GET request expecting a list payload.
  ///
  /// Supports responses shaped as:
  /// - `[...]`
  /// - `{ data: [...] }`
  /// - `{ items: [...] }`
  ///
  /// Throws [NetworkException], [ServerException], or [ParseException].
  Future<List<Map<String, dynamic>>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );

      _assertSuccessStatus(response.statusCode);

      final data = response.data;
      final list = _extractList(data);

      return list.map(_normalizeMap).toList(growable: false);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw ParseException(error.message);
    } catch (error) {
      throw UnknownException(error.toString());
    }
  }

  /// Perform a PATCH request and only assert success status.
  ///
  /// Throws [NetworkException] or [ServerException] on error.
  Future<void> patch(
    String path, {
    Map<String, dynamic>? data,
    bool skipAuth = false,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        path,
        data: data,
        options: _options(skipAuth: skipAuth),
      );
      _assertSuccessStatus(response.statusCode);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (error) {
      throw UnknownException(error.toString());
    }
  }

  /// Perform a POST request expecting a map payload.
  ///
  /// Throws [NetworkException], [ServerException], or [ParseException].
  Future<Map<String, dynamic>> postMap(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );

      _assertSuccessStatus(response.statusCode);
      return _normalizeMap(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw ParseException(error.message);
    } catch (error) {
      throw UnknownException(error.toString());
    }
  }

  /// Perform a POST request when the caller only cares about success.
  ///
  /// Throws [NetworkException] or [ServerException] on error.
  Future<void> postVoid(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );

      _assertSuccessStatus(response.statusCode);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (error) {
      throw UnknownException(error.toString());
    }
  }

  /// Ensure the HTTP status code indicates success (2xx).
  void _assertSuccessStatus(int? statusCode) {
    if (statusCode == null) {
      throw const ServerException(message: 'Missing response status code.');
    }

    if (statusCode < 200 || statusCode >= 300) {
      throw ServerException(
        message: 'Unexpected response status: $statusCode',
        statusCode: statusCode,
      );
    }
  }

  /// Extract list payloads from common API response shapes.
  List<dynamic> _extractList(dynamic data) {
    if (data is List<dynamic>) {
      return data;
    }

    if (data is Map<String, dynamic>) {
      final payload = data['data'];
      if (payload is List<dynamic>) {
        return payload;
      }

      final items = data['items'];
      if (items is List<dynamic>) {
        return items;
      }
    }

    throw const FormatException('Response payload is not a list.');
  }

  /// Normalize a dynamic value into a map, or throw if invalid.
  Map<String, dynamic> _normalizeMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const FormatException('List item is not an object.');
  }

  /// Map Dio exceptions into app-level exceptions.
  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const NetworkException('Please check your internet connection.');
      case DioExceptionType.cancel:
        return const NetworkException('Request was cancelled.');
      case DioExceptionType.badResponse:
        return ServerException(
          message: _extractMessage(error.response?.data),
          statusCode: error.response?.statusCode,
        );
    }
  }

  /// Extract a server error message from a JSON payload.
  String _extractMessage(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      final message = payload['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }

    return 'Server request failed.';
  }

  /// Build request options to skip auth in the interceptor.
  ///
  /// Uses [NetworkRequestFlags.skipAuth] to signal the auth interceptor.
  Options? _options({required bool skipAuth}) {
    if (!skipAuth) {
      return null;
    }

    return Options(extra: const {NetworkRequestFlags.skipAuth: true});
  }
}
