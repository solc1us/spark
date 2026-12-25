import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session_lifecycle.dart';

export 'session_lifecycle.dart' show TokenStore;

class SecureTokenStore implements TokenStore {
  final _storage = const FlutterSecureStorage();
  static const _key = 'spark.accessToken';

  @override
  Future<String?> read() => _storage.read(key: _key);
  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);
  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class ApiError implements Exception {
  const ApiError(this.code, this.message, [this.status]);
  final String code;
  final String message;
  final int? status;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient(
    TokenStore tokens, {
    SessionLifecycle? session,
    String baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:3000/api',
    ),
  }) : _session = session ?? SessionLifecycle(tokens),
       _ownsSession = session == null,
       dio = Dio(
         BaseOptions(
           baseUrl: baseUrl.replaceFirst(RegExp(r'/+$'), ''),
           connectTimeout: const Duration(seconds: 5),
           receiveTimeout: const Duration(seconds: 15),
           sendTimeout: const Duration(seconds: 30),
           followRedirects: false,
         ),
       );

  final SessionLifecycle _session;
  final bool _ownsSession;
  final Dio dio;

  void close() {
    dio.close(force: true);
    if (_ownsSession) _session.dispose();
  }

  Future<T> request<T>(
    String path, {
    String method = 'GET',
    Object? body,
    Map<String, dynamic>? query,
    bool authenticated = true,
    bool bytes = false,
  }) async {
    if (!path.startsWith('/') || path.startsWith('//')) {
      throw ArgumentError('Gunakan path API relatif berawalan /.');
    }
    final session = authenticated ? await _session.snapshot() : null;
    final token = session?.token;
    if (authenticated && (token == null || token.isEmpty)) {
      throw const ApiError('UNAUTHORIZED', 'Silakan masuk kembali.', 401);
    }
    try {
      final result = await dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          responseType: bytes ? ResponseType.bytes : ResponseType.json,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      final raw = result.data;
      final data = bytes ? raw : (raw is Map ? raw['data'] : null);
      if (data is! T) {
        throw const ApiError(
          'INVALID_RESPONSE',
          'Format respons API tidak sesuai.',
        );
      }
      return data;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 && session != null) {
        await _session.expire(session);
      }
      final body = e.response?.data;
      final error = body is Map ? body['error'] : null;
      if (error is Map &&
          error['message'] is String &&
          error['code'] is String) {
        throw ApiError(
          error['code'] as String,
          error['message'] as String,
          status,
        );
      }
      throw ApiError(
        status == null ? 'NETWORK_ERROR' : 'HTTP_ERROR',
        status == null
            ? 'Server tidak terjangkau. Periksa jaringan dan alamat API.'
            : 'Permintaan gagal (HTTP $status).',
        status,
      );
    }
  }

  Future<void> health() async {
    final data = await request<Map<String, dynamic>>(
      '/health',
      authenticated: false,
    );
    if (data['database'] != 'ok') {
      throw const ApiError('DATABASE_UNAVAILABLE', 'Database belum siap.');
    }
  }
}
