import 'package:dio/dio.dart';

import '../../models/base_response.dart';
import '../local/local_storage_service.dart';

abstract class ApiService {
  Future<BaseResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(dynamic json) fromJson,
  });
  Future<BaseResponse<T>> post<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Object? body,
    required T Function(dynamic json) fromJson,
  });
  Future<BaseResponse<T>> put<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Object? body,
    required T Function(dynamic json) fromJson,
  });
  Future<BaseResponse<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Object? body,
    required T Function(dynamic json) fromJson,
  });
}

class ApiServiceImpl implements ApiService {
  final Dio _dio;
  final String logUrl;
  ApiServiceImpl(
    String baseUrl, {
    required this.logUrl,
    Duration connectTimeout = const Duration(seconds: 5),
    Duration receiveTimeout = const Duration(seconds: 3),
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: connectTimeout,
            receiveTimeout: receiveTimeout,
          ),
        ) {
    _initializeHeaders();
  }

  void _initializeHeaders() {
    _dio.options.headers.addAll({
      'accept': 'application/json; charset=utf-8',
      'content-type': 'application/json',
      'accept-type': 'application/json',
    });
  }

  @override
  Future<BaseResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(dynamic json) fromJson,
  }) async {
    return _safeApiCall(
      () => _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(headers: _buildHeaders(headers)),
      ),
      fromJson,
      path,
    );
  }

  @override
  Future<BaseResponse<T>> post<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Object? body,
    required T Function(dynamic json) fromJson,
  }) async {
    return _safeApiCall(
      () => _dio.post(
        path,
        data: body,
        queryParameters: queryParameters,
        options: Options(headers: _buildHeaders(headers)),
      ),
      fromJson,
      path,
    );
  }

  @override
  Future<BaseResponse<T>> put<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Object? body,
    required T Function(dynamic json) fromJson,
  }) async {
    return _safeApiCall(
      () => _dio.put(
        path,
        data: body,
        queryParameters: queryParameters,
        options: Options(headers: _buildHeaders(headers)),
      ),
      fromJson,
      path,
    );
  }

  @override
  Future<BaseResponse<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Object? body,
    required T Function(dynamic json) fromJson,
  }) async {
    return _safeApiCall(
      () => _dio.delete(
        path,
        data: body,
        queryParameters: queryParameters,
        options: Options(headers: _buildHeaders(headers)),
      ),
      fromJson,
      path,
    );
  }

  Map<String, dynamic> _buildHeaders(Map<String, dynamic>? headers) {
    final token = LocalStorageServices.getData(LocalStorageKey.token);
    return {
      ...?headers,
      if (token.isNotEmpty) 'authorization': 'Bearer $token',
    };
  }

  Future<BaseResponse<T>> _safeApiCall<T>(
    Future<Response> Function() request,
    T Function(dynamic json) fromJson,
    String path,
  ) async {
    try {
      final response = await request();

      try {
        return BaseResponse.fromJson(
          _handleResponse(response),
          fromJson,
        );
      } catch (e, stack) {
        print('Deserialization error in $path: $e\nData: $stack ');
        await _sendErrorLogToServer(
          path: path,
          errorType: 'DeserializationError',
          error: e.toString(),
          responseData: response.data.toString(),
        );

        return BaseResponse(
          success: false,
          msg: 'Deserialization error in $path: $e\nData: $stack ',
          data: null,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        await _sendErrorLogToServer(
          path: path,
          errorType: 'ServerError',
          error: e.toString(),
          responseData: e.response?.data.toString(),
        );
      }
      return BaseResponse(
        success: false,
        msg: _handleDioError(e, path).toString(),
        data: null,
      );
    } catch (e) {
      return BaseResponse(
        success: false,
        msg: 'An unexpected error occurred: $e',
        data: null,
      );
    }
  }

  // Response handling
  _handleResponse(Response response) {
    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      return response.data;
    } else {
      throw ApiException(
        message: 'Request failed with status: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
  }

  // Error handling
  Exception _handleDioError(DioException error, String path) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Connection timed out',
          statusCode: 408,
          path: path,
        );

      case DioExceptionType.badResponse:
        return ApiException(
          message: 'Server returned an error: ${error.response?.statusCode}',
          statusCode: error.response?.statusCode,
          path: path,
        );

      case DioExceptionType.connectionError:
        return ApiException(
          message: 'No internet connection',
          statusCode: null,
          path: path,
        );

      default:
        return ApiException(
          message: 'An error occurred: ${error.message}',
          statusCode: null,
          path: path,
        );
    }
  }

  Future<void> _sendErrorLogToServer({
    required String path,
    required String errorType,
    required String error,
    required String? responseData,
  }) async {
    try {
      await _dio.post(
        logUrl, // Change to your log endpoint
        data: {
          'path': path,
          'errorType': errorType,
          'error': error,
          'responseData': responseData,
          'timestamp': DateTime.now().toIso8601String(),
        },
        options: Options(
          headers: {'content-type': 'application/json'},
        ),
      );
    } catch (e) {
      // Optionally print or handle logging failure
      print('Failed to send error log: $e');
    }
  }

  // Cleanup
  void dispose() {
    _dio.close();
  }
}

// Custom exception class

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? path; // Add this

  ApiException({required this.message, this.statusCode, this.path});

  @override
  String toString() =>
      'ApiException: $message (Status: $statusCode, Path: $path)';
}
