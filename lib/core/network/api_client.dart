import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import '../../data/models/social_analyzer_models.dart';
import 'api_constants.dart';


class ApiException implements Exception {
  final String code;
  final String message;
  final int? statusCode;
  final dynamic details;

  ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details,
  });

  @override
  String toString() => 'ApiException [$code] (status: $statusCode): $message';
}

class ApiResponseEnvelope<T> {
  final T data;
  final Map<String, dynamic>? meta;

  ApiResponseEnvelope({required this.data, this.meta});
}

class ApiPaginatedEnvelope<T> {
  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
  final bool hasNext;
  final Map<String, dynamic>? meta;

  ApiPaginatedEnvelope({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.hasNext,
    this.meta,
  });
}

class LinkLensApiClient {
  final Dio dio;
  String? authToken;

  LinkLensApiClient({String? baseUrl, this.authToken})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? ApiConstants.defaultBaseUrl,
            connectTimeout: ApiConstants.connectTimeout,
            receiveTimeout: ApiConstants.receiveTimeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (authToken != null && authToken!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $authToken';
          }
          developer.log(
            '--> ${options.method} ${options.baseUrl}${options.path}',
            name: 'LINKLENS_API',
          );
          return handler.next(options);
        },
        onResponse: (response, handler) {
          developer.log(
            '<-- ${response.statusCode} ${response.requestOptions.path}',
            name: 'LINKLENS_API',
          );
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          developer.log(
            '<-- ERROR ${error.response?.statusCode} ${error.requestOptions.path}: ${error.message}',
            name: 'LINKLENS_API',
            error: error,
          );
          return handler.next(error);
        },
      ),
    );
  }

  void setAuthToken(String? token) {
    authToken = token;
  }

  void setBaseUrl(String url) {
    dio.options.baseUrl = url;
  }

  String get baseUrl => dio.options.baseUrl;

  /// Unpack API standard success envelope `{ data: ..., meta: ... }`
  dynamic _unpackData(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      if (responseData.containsKey('data')) {
        return responseData['data'];
      }
    }
    return responseData;
  }

  ApiException _handleDioError(DioException error) {
    final res = error.response;
    if (res?.data != null && res!.data is Map<String, dynamic>) {
      final map = res.data as Map<String, dynamic>;
      if (map.containsKey('error') && map['error'] is Map<String, dynamic>) {
        final err = map['error'] as Map<String, dynamic>;
        return ApiException(
          code: err['code']?.toString() ?? 'API_ERROR',
          message: err['message']?.toString() ?? 'An unexpected error occurred.',
          statusCode: res.statusCode,
          details: err['details'],
        );
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        code: 'TIMEOUT',
        message: 'Connection timed out. Please check backend server status.',
        statusCode: error.response?.statusCode,
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        code: 'CONNECTION_ERROR',
        message: 'Could not connect to backend at ${dio.options.baseUrl}.',
        statusCode: null,
      );
    }

    return ApiException(
      code: 'HTTP_${error.response?.statusCode ?? 'UNKNOWN'}',
      message: error.message ?? 'Network communication error.',
      statusCode: error.response?.statusCode,
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return _unpackData(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ApiPaginatedEnvelope<T>> getPaginated<T>(
    String path, {
    required T Function(Map<String, dynamic> json) fromJson,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      final raw = response.data as Map<String, dynamic>;
      final itemsList = (raw['items'] as List<dynamic>? ?? [])
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList();

      return ApiPaginatedEnvelope<T>(
        items: itemsList,
        page: raw['page'] as int? ?? 1,
        pageSize: raw['page_size'] as int? ?? itemsList.length,
        total: raw['total'] as int? ?? itemsList.length,
        hasNext: raw['has_next'] as bool? ?? false,
        meta: raw['meta'] as Map<String, dynamic>?,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _unpackData(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<dynamic> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _unpackData(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<dynamic> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _unpackData(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- Instagram API Methods ---
  
  Future<dynamic> loginInstagram(String username, String password) async {
    return await post(
      '/api/v1/instagram/login',
      data: {
        'username': username,
        'password': password,
      },
    );
  }

  Future<dynamic> searchInstagramUsers(String query, {int count = 10}) async {
    return await get(
      '/api/v1/instagram/search/users',
      queryParameters: {
        'query': query,
        'count': count,
      },
    );
  }

  Future<dynamic> searchInstagramHashtags(String query) async {
    return await get(
      '/api/v1/instagram/search/hashtags',
      queryParameters: {
        'query': query,
      },
    );
  }

  // --- Social Connection Analyzer Methods ---

  Future<NormalizedProfileModel> analyzePublicProfile(
    String urlOrHandle, {
    String? platform,
  }) async {
    final response = await post(
      ApiConstants.analyzeProfile,
      data: {
        'url_or_handle': urlOrHandle,
        'platform': ?platform,
      },
    );
    return NormalizedProfileModel.fromJson(response as Map<String, dynamic>);
  }

  Future<AnalysisJobResponseModel> analyzeSocialConnections(
    String profileA,
    String profileB, {
    String? platformA,
    String? platformB,
    bool sync = false,
  }) async {
    final response = await post(
      ApiConstants.analyzeConnections,
      queryParameters: {'sync': sync},
      data: {
        'profile_a': profileA,
        'profile_b': profileB,
        'platform_a': ?platformA,
        'platform_b': ?platformB,
      },
    );
    return AnalysisJobResponseModel.fromJson(response as Map<String, dynamic>);
  }


  Future<AnalysisJobResponseModel> getAnalysisJobStatus(String jobId) async {
    final response = await get(ApiConstants.analyzeJob(jobId));
    return AnalysisJobResponseModel.fromJson(response as Map<String, dynamic>);
  }
}

