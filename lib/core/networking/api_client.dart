import 'dart:io';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/session_storage.dart';
import 'api_exception.dart';

typedef UnauthorizedHandler =
    Future<void> Function(String? message, String? code);

class ApiClient {
  ApiClient({
    required SessionStorage sessionStorage,
    UnauthorizedHandler? onUnauthorized,
  }) : _sessionStorage = sessionStorage,
       _onUnauthorized = onUnauthorized,
       dio = Dio(
         BaseOptions(
           baseUrl: AppConfig.apiBaseUrl,
           connectTimeout: const Duration(seconds: 20),
           receiveTimeout: const Duration(seconds: 25),
           sendTimeout: const Duration(seconds: 25),
           headers: const {'Accept': 'application/json'},
         ),
       ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = _sessionStorage.token;
          if (token != null && token.isNotEmpty) {
            options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final response = error.response;
          final path = error.requestOptions.path;
          final isLoginRoute =
              path.endsWith('/auth/login') || path == '/auth/login';

          if (response?.statusCode == 401 && !isLoginRoute) {
            final data = response?.data;
            final message = data is Map<String, dynamic>
                ? data['message']?.toString()
                : null;
            final code = data is Map<String, dynamic>
                ? data['code']?.toString()
                : null;
            final unauthorizedHandler = _onUnauthorized;
            if (unauthorizedHandler != null) {
              await unauthorizedHandler(message, code);
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio dio;
  final SessionStorage _sessionStorage;
  UnauthorizedHandler? _onUnauthorized;

  void setUnauthorizedHandler(UnauthorizedHandler handler) {
    _onUnauthorized = handler;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dio.get(path, queryParameters: queryParameters);
      return response.data;
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    bool multipart = false,
  }) async {
    try {
      final response = await dio.post(path, data: multipart ? data : data);
      return response.data;
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<dynamic> put(String path, {dynamic data}) async {
    try {
      final response = await dio.put(path, data: data);
      return response.data;
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final response = await dio.delete(path);
      return response.data;
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  ApiException _mapError(DioException error) {
    final response = error.response;
    if (response?.data is Map<String, dynamic>) {
      final data = response!.data as Map<String, dynamic>;
      return ApiException(
        message:
            data['message']?.toString() ??
            error.message ??
            'Terjadi kesalahan jaringan.',
        statusCode: response.statusCode,
        code: data['code']?.toString(),
        errors: (data['errors'] as Map?)?.cast<String, dynamic>() ?? const {},
      );
    }

    return ApiException(
      message: error.message ?? 'Terjadi kesalahan jaringan.',
      statusCode: response?.statusCode,
    );
  }
}
