import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../auth/auth_service.dart';

part 'api_service.g.dart';

/// Core API Service using Dio.
///
/// This service handles all HTTP requests without BuildContext dependency.
/// Authentication errors are handled via AuthInterceptor.
class APIService with LoggerMixin {
  APIService({AppLogger? logger})
    : _logger = logger ?? AppLogger(enabled: false);

  late Dio _dio;
  final AppLogger _logger;

  @override
  LogContext get logContext => const LogContext('APIService');

  @override
  AppLogger get logger => _logger;

  /// Initialize the underlying Dio client.
  ///
  /// Must be called once at app startup before any request is made.
  /// Sets base URL, timeouts, and default JSON headers.
  void init({required String baseUrl}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    _dio.options.headers['Content-Type'] = 'application/json';
  }

  /// Add a Dio interceptor (auth, logging, retry).
  ///
  /// Call after [init]. Interceptor order matters.
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }

  /// Set or clear the default Authorization header.
  ///
  /// Passing null removes the header and effectively disables auth for
  /// subsequent requests unless overridden per request via [skipAuth].
  void setBearerToken(String? token) {
    if (token == null) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  /// Convert Dio errors into the shared [Error] model with user-facing messages.
  Error _handleDioError(DioException error) {
    const timeOutError = Error(
      statusCode: StatusCode.timeoutError,
      message: 'Failed to connect to server!',
    );
    const connectionError = Error(
      statusCode: StatusCode.serviceUnavailable,
      message: 'Please check your internet connection!',
    );

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return timeOutError;
      case DioExceptionType.badResponse:
        return Error.fromJson({
          'statusCode': error.response?.statusCode ?? 503,
          'message':
              ((error.response?.data as Map?) ?? {})['message'] ??
              'Failed to connect to server!',
        });
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
      case DioExceptionType.connectionError:
        return connectionError;
      case DioExceptionType.badCertificate:
        return const Error(
          statusCode: StatusCode.internalServerError,
          message: 'Internal Server Error',
        );
    }
  }

  /// Perform a GET request and return an [ApiResponse] or [Error].
  ///
  /// When [skipAuth] is true, the Authorization header is removed
  /// only for this request.
  Future<Either<Error, ApiResponse>> get({
    required String path,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );
      _logSuccess(path: path, data: res.data);
      return Right(_parseResponse(res.data));
    } on DioException catch (e) {
      final error = _handleDioError(e);
      _logError(path: path, error: e);
      return Left(error);
    }
  }

  /// Perform a POST request and return an [ApiResponse] or [Error].
  ///
  /// When [skipAuth] is true, the Authorization header is removed
  /// only for this request.
  Future<Either<Error, ApiResponse>> post({
    required String path,
    required Map<String, dynamic> data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );
      _logSuccess(path: path, data: res.data);
      return Right(_parseResponse(res.data));
    } on DioException catch (e) {
      final error = _handleDioError(e);
      _logError(path: path, error: e);
      return Left(error);
    }
  }

  /// Perform a PUT request and return an [ApiResponse] or [Error].
  ///
  /// When [skipAuth] is true, the Authorization header is removed
  /// only for this request.
  Future<Either<Error, ApiResponse>> put({
    required String path,
    required Map<String, dynamic> data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );
      _logSuccess(path: path, data: res.data);
      return Right(_parseResponse(res.data));
    } on DioException catch (e) {
      final error = _handleDioError(e);
      _logError(path: path, error: e);
      return Left(error);
    }
  }

  /// Perform a DELETE request and return an [ApiResponse] or [Error].
  ///
  /// When [skipAuth] is true, the Authorization header is removed
  /// only for this request.
  Future<Either<Error, ApiResponse>> delete({
    required String path,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );
      _logSuccess(path: path, data: res.data);
      return Right(_parseResponse(res.data));
    } on DioException catch (e) {
      final error = _handleDioError(e);
      _logError(path: path, error: e);
      return Left(error);
    }
  }

  /// Perform a PATCH request and return an [ApiResponse] or [Error].
  ///
  /// When [skipAuth] is true, the Authorization header is removed
  /// only for this request.
  Future<Either<Error, ApiResponse>> patch({
    required String path,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(skipAuth: skipAuth),
      );
      _logSuccess(path: path, data: res.data);
      return Right(_parseResponse(res.data));
    } on DioException catch (e) {
      final error = _handleDioError(e);
      _logError(path: path, error: e);
      return Left(error);
    }
  }

  /// Convenience wrapper for GET that expects a list payload.
  ///
  /// Returns a list of maps or throws an [AppException] on error.
  Future<List<Map<String, dynamic>>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    final result = await get(
      path: path,
      queryParameters: queryParameters,
      skipAuth: skipAuth,
    );

    return result.fold(
      (error) => throw _mapApiError(error),
      (response) => _extractListPayload(response),
    );
  }

  /// Convenience wrapper for POST that expects a map payload.
  ///
  /// Returns a map or throws an [AppException] on error.
  Future<Map<String, dynamic>> postMap(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    final result = await post(
      path: path,
      data: data ?? const <String, dynamic>{},
      queryParameters: queryParameters,
      skipAuth: skipAuth,
    );

    return result.fold(
      (error) => throw _mapApiError(error),
      (response) => _extractMapPayload(response),
    );
  }

  /// Convenience wrapper for POST when the caller only cares about success.
  ///
  /// Throws an [AppException] on error.
  Future<void> postVoid(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    final result = await post(
      path: path,
      data: data ?? const <String, dynamic>{},
      queryParameters: queryParameters,
      skipAuth: skipAuth,
    );

    result.fold((error) => throw _mapApiError(error), (_) => null);
  }

  /// Convenience wrapper for PATCH when the caller only cares about success.
  ///
  /// Throws an [AppException] on error.
  Future<void> patchVoid(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    final result = await patch(
      path: path,
      data: data,
      queryParameters: queryParameters,
      skipAuth: skipAuth,
    );

    result.fold((error) => throw _mapApiError(error), (_) => null);
  }

  void _logError({required String path, required DioException error}) {
    // debugPrint('\x1B[31mAPI Error [$path]: ${error.message}\x1B[0m');
    log.error('API Error [$path]: ${error.message}');
  }

  void _logSuccess({required String path, required dynamic data}) {
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    // debugPrint('\x1B[32mAPI Success [$path]\x1B[0m');
    // debugPrint('\x1B[32m$jsonString\x1B[0m');
    log.info('API Success [$path]: $jsonString');
  }

  /// Normalize backend responses into a consistent [ApiResponse] shape.
  ///
  /// Accepts payloads with or without `message`, and supports `data` or
  /// `result` as the actual payload container. Falls back to a generic
  /// "OK" message when the server does not provide one.
  ApiResponse _parseResponse(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data.containsKey('message')) {
        return ApiResponse.fromJson(data);
      }

      final message = data['message'];
      final title = data['title'];
      final payload = data['data'] ?? data['result'] ?? data;
      return ApiResponse(
        message: message is String && message.isNotEmpty ? message : 'OK',
        title: title is String ? title : null,
        data: payload,
      );
    }

    if (data is Map) {
      final normalized = Map<String, dynamic>.from(data);
      return _parseResponse(normalized);
    }

    return ApiResponse(message: 'OK', data: data);
  }

  /// Build request-specific options when [skipAuth] is enabled.
  ///
  /// This clones current headers and removes Authorization only for this call.
  Options? _options({required bool skipAuth}) {
    if (!skipAuth) {
      return null;
    }

    final headers = Map<String, dynamic>.from(_dio.options.headers);
    headers.remove('Authorization');
    return Options(headers: headers);
  }

  /// Map API error payloads to app-level exceptions used by FailureMapper.
  AppException _mapApiError(Error error) {
    switch (error.statusCode) {
      case StatusCode.timeoutError:
      case StatusCode.serviceUnavailable:
        return NetworkException(error.message);
      case StatusCode.badRequest:
      case StatusCode.unauthorized:
      case StatusCode.forbidden:
      case StatusCode.notFound:
      case StatusCode.conflict:
      case StatusCode.internalServerError:
      case StatusCode.sessionExpired:
        return ServerException(
          message: error.message,
          statusCode: _statusCodeToInt(error.statusCode),
        );
    }
  }

  /// Convert [StatusCode] enum to raw HTTP codes for [ServerException].
  int? _statusCodeToInt(StatusCode statusCode) {
    switch (statusCode) {
      case StatusCode.badRequest:
        return 400;
      case StatusCode.unauthorized:
        return 401;
      case StatusCode.forbidden:
        return 403;
      case StatusCode.notFound:
        return 404;
      case StatusCode.conflict:
        return 409;
      case StatusCode.internalServerError:
        return 500;
      case StatusCode.timeoutError:
        return 408;
      case StatusCode.sessionExpired:
        return 440;
      case StatusCode.serviceUnavailable:
        return 503;
    }
  }

  /// Extract a list payload from [ApiResponse] with common backend shapes.
  ///
  /// Supports:
  /// - raw `List`
  /// - `{ data: [...] }`
  /// - `{ items: [...] }`
  ///
  /// Throws [ParseException] if the payload is not a list.
  List<Map<String, dynamic>> _extractListPayload(ApiResponse response) {
    final data = response.data;

    if (data is List<dynamic>) {
      return data.map(_normalizeMap).toList(growable: false);
    }

    if (data is Map<String, dynamic>) {
      final payload = data['data'];
      if (payload is List<dynamic>) {
        return payload.map(_normalizeMap).toList(growable: false);
      }

      final items = data['items'];
      if (items is List<dynamic>) {
        return items.map(_normalizeMap).toList(growable: false);
      }
    }

    if (data is Map) {
      final normalized = Map<String, dynamic>.from(data);
      final payload = normalized['data'];
      if (payload is List<dynamic>) {
        return payload.map(_normalizeMap).toList(growable: false);
      }

      final items = normalized['items'];
      if (items is List<dynamic>) {
        return items.map(_normalizeMap).toList(growable: false);
      }
    }

    throw const ParseException('Response payload is not a list.');
  }

  /// Extract a map payload from [ApiResponse].
  ///
  /// Throws [ParseException] if the payload is not a map.
  Map<String, dynamic> _extractMapPayload(ApiResponse response) {
    final data = response.data;

    if (data is Map<String, dynamic>) {
      return data;
    }

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw const ParseException('Response payload is not an object.');
  }

  /// Coerce a dynamic value into a map, or throw when invalid.
  Map<String, dynamic> _normalizeMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const ParseException('List item is not an object.');
  }
}

/// RestAPI wrapper for legacy singleton access to [APIService].
///
/// Prefer DI and injected [APIService] for new code.
class RestAPI {
  RestAPI._();
  static final I = RestAPI._();

  final APIService api = APIService();

  void init({required String baseUrl}) {
    api.init(baseUrl: baseUrl);
  }
}

/// Auth interceptor that refreshes tokens on 401 and retries the request.
///
/// A single refresh attempt is in-flight at a time. When refresh fails, the
/// user is logged out and the original error is forwarded.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required AuthService authService,
    required APIService apiService,
  }) : _authService = authService,
       _apiService = apiService;

  final AuthService _authService;
  final APIService _apiService;
  bool _isRefreshing = false;

  /// Intercept 401s to refresh tokens and retry the original request.
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;
      try {
        final refreshed = await _authService.refreshAccessToken();
        if (refreshed) {
          final token = await _authService.getToken();
          _apiService.setBearerToken(token);

          final opts = err.requestOptions;
          if (token != null && token.isNotEmpty) {
            opts.headers['Authorization'] = 'Bearer $token';
          } else {
            opts.headers.remove('Authorization');
          }

          // Replay the original request with updated headers.
          final response = await Dio().fetch<dynamic>(opts);
          _isRefreshing = false;
          return handler.resolve(response);
        }
      } catch (_) {
        // Refresh attempt itself failed.
      }
      _isRefreshing = false;
      await _authService.logout(sessionExpired: true);
    }
    handler.next(err);
  }
}

/// Standard API response model.
@JsonSerializable()
class ApiResponse {
  const ApiResponse({required this.message, this.data, this.title});

  factory ApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ApiResponseToJson(this);

  final String? title;
  final String message;
  final dynamic data;
}

/// Error model for API failures.
@JsonSerializable()
class Error {
  const Error({required this.statusCode, required this.message});

  factory Error.fromJson(Map<String, dynamic> json) => _$ErrorFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorToJson(this);

  final StatusCode statusCode;
  final String message;
}

/// HTTP status codes.
enum StatusCode {
  @JsonValue(400)
  badRequest,
  @JsonValue(401)
  unauthorized,
  @JsonValue(403)
  forbidden,
  @JsonValue(404)
  notFound,
  @JsonValue(409)
  conflict,
  @JsonValue(500)
  internalServerError,
  @JsonValue(408)
  timeoutError,
  @JsonValue(440)
  sessionExpired,
  @JsonValue(503)
  serviceUnavailable,
}
