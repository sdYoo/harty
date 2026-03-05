import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/api_constants.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

class ApiClient {
  late final Dio _dio;
  bool _isRefreshing = false;

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 && !_isRefreshing) {
          _isRefreshing = true;
          try {
            final prefs = await SharedPreferences.getInstance();
            final refreshToken = prefs.getString('refresh_token');
            if (refreshToken == null) {
              _isRefreshing = false;
              return handler.next(error);
            }

            final refreshDio = Dio(BaseOptions(
              baseUrl: ApiConstants.baseUrl,
              headers: {'Content-Type': 'application/json'},
            ));
            final response = await refreshDio.post(
              ApiConstants.refresh,
              data: {'refreshToken': refreshToken},
            );

            final newAccessToken =
                response.data['data']['accessToken'] as String;
            final newRefreshToken =
                response.data['data']['refreshToken'] as String;
            await prefs.setString('access_token', newAccessToken);
            await prefs.setString('refresh_token', newRefreshToken);

            // 원래 요청 재시도
            final opts = error.requestOptions;
            opts.headers['Authorization'] = 'Bearer $newAccessToken';
            final retryResponse = await _dio.fetch(opts);
            _isRefreshing = false;
            return handler.resolve(retryResponse);
          } catch (_) {
            _isRefreshing = false;
            // refresh 실패 시 토큰 제거
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('access_token');
            await prefs.remove('refresh_token');
            await prefs.remove('user');
          }
        }
        handler.next(error);
      },
    ));
  }

  Dio get dio => _dio;

  Future<Response> get(String path,
      {Map<String, dynamic>? queryParameters}) {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> delete(String path) {
    return _dio.delete(path);
  }
}
