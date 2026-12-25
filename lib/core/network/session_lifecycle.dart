import 'package:flutter/foundation.dart';

abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// A single writer for the token store. All authenticated requests capture a
/// revision, not just the token text (a login can return the same token).
class SessionLifecycle extends ChangeNotifier {
  SessionLifecycle(this._tokens);

  final TokenStore _tokens;
  Future<void> _tail = Future<void>.value();
  int _revision = 0;
  SessionEndReason? _lastEndReason;

  /// Changes only when the current session ends, before listeners are notified.
  SessionEndReason? get lastEndReason => _lastEndReason;

  Future<T> _serial<T>(Future<T> Function() work) {
    final next = _tail.then((_) => work());
    _tail = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  Future<({String? token, int revision})> snapshot() =>
      _serial(() async => (token: await _tokens.read(), revision: _revision));

  /// Auth calls this before publishing a successful login/registration.
  Future<void> establish(String token) => _serial(() async {
    await _tokens.write(token);
    _revision++;
    _lastEndReason = null;
  });

  Future<void> expire(({String? token, int revision}) rejected) =>
      _serial(() async {
        if (rejected.revision != _revision ||
            rejected.token == null ||
            rejected.token != await _tokens.read()) {
          return;
        }
        await _end(SessionEndReason.expired);
      });

  /// The future UAS auth provider calls this for explicit logout.
  Future<void> logout() => _serial(() async {
    if (_lastEndReason == SessionEndReason.logout ||
        _lastEndReason == SessionEndReason.expired) {
      return;
    }
    await _end(SessionEndReason.logout);
  });

  Future<void> _end(SessionEndReason reason) async {
    await _tokens.clear();
    _revision++;
    _lastEndReason = reason;
    notifyListeners();
  }
}

enum SessionEndReason { expired, logout }
