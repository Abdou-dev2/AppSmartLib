import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Client HTTP centralisé utilisant Dio
/// Gère automatiquement les headers JWT et le refresh token
class ApiClient {
  ApiClient._();
  static final ApiClient _instance = ApiClient._();
  static ApiClient get instance => _instance;

  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl:        AppConstants.baseUrl,
      connectTimeout: Duration(milliseconds: AppConstants.connectTimeout),
      receiveTimeout: Duration(milliseconds: AppConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept':       'application/json',
      },
    ));

    // ── Intercepteur JWT ──
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: AppConstants.tokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // Ne jamais rafraîchir sur les endpoints d'authentification
          final requestPath = error.requestOptions.path;
          final isAuthEndpoint = requestPath.contains('/auth/connexion/') ||
              requestPath.contains('/auth/inscription/') ||
              requestPath.contains('/auth/token/refresh/') ||
              requestPath.contains('/auth/deconnexion/');

          // Auto-refresh seulement si 401 ET ce n'est PAS un endpoint d'auth
          if (error.response?.statusCode == 401 && !isAuthEndpoint) {
            final refreshed = await _refreshToken();
            if (refreshed) {
              final token = await _storage.read(key: AppConstants.tokenKey);
              error.requestOptions.headers['Authorization'] = 'Bearer $token';
              final retryResp = await _dio.fetch(error.requestOptions);
              return handler.resolve(retryResp);
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refreshToken() async {
    try {
      final refresh = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refresh == null) return false;
      final resp = await Dio().post(
        '${AppConstants.baseUrl}${AppConstants.refreshEndpoint}',
        data: {'refresh': refresh},
      );
      final newToken = resp.data['access'] as String?;
      if (newToken != null) {
        await _storage.write(key: AppConstants.tokenKey, value: newToken);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // ── Méthodes HTTP ──
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) =>
      _dio.get(path, queryParameters: queryParams);

  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);

  Future<Response> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);

  Future<Response> delete(String path) => _dio.delete(path);
}