import 'package:flutter/foundation.dart';

import '../../core/models/contracts.dart';
import '../../core/models/modules.dart';
import '../../core/network/api_client.dart';
import '../../core/network/session_lifecycle.dart';

class AuthProvider extends ChangeNotifier implements Authentication {
  AuthProvider(this._api, this._session) {
    _session.addListener(_sessionEnded);
  }

  final ApiClient _api;
  final SessionLifecycle _session;

  User? _user;
  bool _disposed = false;

  Future<void> _tail = Future<void>.value();
  Future<void> _cleanup = Future<void>.value();

  bool _cleanupFailed = false;

  Future<void> Function()? cancelReminders;

  @override
  User? get currentUser => _user;

  Future<void> _serialize(Future<void> Function() action) {
    final next = _tail.then((_) => action());

    _tail = next.then<void>((_) {}, onError: (Object _, StackTrace __) {});

    return next;
  }

  void _publish(User? value) {
    if (_disposed) return;

    _user = value;
    notifyListeners();
  }

  void _sessionEnded() {
    _publish(null);

    final cancel = cancelReminders;

    if (cancel != null) {
      _cleanup = _cleanup.then((_) async {
        try {
          await cancel();
          _cleanupFailed = false;
        } catch (_) {
          _cleanupFailed = true;
        }
      });
    }
  }

  Future<void> _finishCleanup() async {
    await _cleanup;

    if (_cleanupFailed) {
      final cancel = cancelReminders;

      if (cancel != null) {
        await cancel();
        _cleanupFailed = false;
      }
    }
  }

  @override
  Future<void> restore() => _serialize(() async {
    await _finishCleanup();

    final before = await _session.snapshot();

    if (before.token == null || before.token!.isEmpty) {
      _publish(null);
      return;
    }

    try {
      final data = await _api.request<Json>('/auth/me');

      final after = await _session.snapshot();

      if (after == before) {
        _publish(User.fromJson(data));
      }
    } on ApiError catch (e) {
      if (e.status != 401) rethrow;

      await _session.expire(before);
    }
  });

  Future<void> _authenticate(String path, Json body) => _serialize(() async {
    await _finishCleanup();

    if (_user != null) {
      throw const ApiError(
        'CONFLICT',
        'Keluar dari akun sebelum masuk kembali.',
      );
    }

    final before = await _session.snapshot();

    final data = await _api.request<Json>(
      path,
      method: 'POST',
      body: body,
      authenticated: false,
    );

    final user = User.fromJson(Map<String, dynamic>.from(data['user'] as Map));

    final token = data['token'];

    if (token is! String || token.isEmpty) {
      throw const ApiError('INVALID_RESPONSE', 'Token tidak tersedia.');
    }

    if (_disposed || await _session.snapshot() != before) {
      return;
    }

    await _session.establish(token);

    _publish(user);
  });

  @override
  Future<void> login(String email, String password) => _authenticate(
    '/auth/login',
    {'email': email.trim().toLowerCase(), 'password': password},
  );

  @override
  Future<void> register(String name, String email, String password) =>
      _authenticate('/auth/register', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      });

  @override
  Future<void> logout() => _serialize(() async {
    await _session.logout();

    if (_user != null) {
      _publish(null);
    }

    await _finishCleanup();
  });

  @override
  void dispose() {
    _disposed = true;
    _session.removeListener(_sessionEnded);
    super.dispose();
  }
}
