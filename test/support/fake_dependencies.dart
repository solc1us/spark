import 'package:flutter/foundation.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/models/modules.dart';
import 'package:spark/core/network/api_client.dart';
import 'package:spark/dev/fixtures.dart';

final activeExample = ParkingSession.fromJson(previewSnapshots.first);
final completedExample = ParkingSession.fromJson(previewSnapshots.last);
const demoUser = User('u1', 'Pengguna Demo', 'demo@example.test');
const emptyUser = User('u2', 'Pengguna Kosong', 'empty@example.test');
final secondVehicle = Vehicle.fromJson({
  'id': 'v2',
  'name': 'Vario',
  'type': 'motorcycle',
  'plate': 'D 2345 AB',
  'color': 'Hitam',
  'isPrimary': false,
  'archivedAt': null,
});
const fixtureFailure = ApiError('TEST_FAILURE', 'Simulasi gagal.');

class FakeAuthentication extends ChangeNotifier implements Authentication {
  FakeAuthentication({
    this.restoredUser,
    this.users = const [demoUser, emptyUser],
  });
  final User? restoredUser;
  final List<User> users;
  ApiError? failure;
  @override
  User? get currentUser => _user;
  User? _user;

  void _publish(User? user) {
    _user = user;
    notifyListeners();
  }

  @override
  Future<void> restore() async => _publish(_value(restoredUser, failure));
  @override
  Future<void> login(String email, String password) async {
    final matches = _value(users, failure).where((user) => user.email == email);
    if (matches.isEmpty) {
      throw const ApiError('UNAUTHORIZED', 'Akun uji tidak ditemukan.', 401);
    }
    _publish(matches.first);
  }

  @override
  Future<void> register(String name, String email, String password) async =>
      _publish(_value(User('registered', name, email), failure));
  @override
  Future<void> logout() async => _publish(_value(null, failure));
}

class FakeVehicleAccess extends ChangeNotifier implements VehicleAccess {
  FakeVehicleAccess({this.rows = const [], this.savedVehicle});
  final List<Vehicle> rows;
  final Vehicle? savedVehicle;
  ApiError? failure;
  List<Vehicle> _vehicles = const [];
  @override
  List<Vehicle> get vehicles => _vehicles;
  @override
  Vehicle? get primaryVehicle =>
      vehicles.where((v) => v.isPrimary && v.archivedAt == null).firstOrNull;

  @override
  Future<void> loadVehicles({bool includeArchived = false}) async {
    _vehicles = List.unmodifiable(
      _value(
        rows,
        failure,
      ).where((v) => includeArchived || v.archivedAt == null),
    );
    notifyListeners();
  }

  // Scripted mutation results; these fakes do not implement domain rules.
  @override
  Future<Vehicle> addVehicle(VehicleInput input) async =>
      _value(savedVehicle ?? activeExample.vehicle, failure);
  @override
  Future<Vehicle> updateVehicle(String id, VehicleInput input) async =>
      addVehicle(input);
  @override
  Future<void> archiveVehicle(String id) async => _value(null, failure);
}

class FakeParkingCreator implements ParkingCreator {
  FakeParkingCreator({this.result});
  final ParkingSession? result;
  ApiError? failure;
  ParkingDraft? submitted;
  @override
  Future<ParkingSession> createSession(ParkingDraft draft) async {
    submitted = draft;
    return _value(result ?? activeExample, failure);
  }
}

class FakeParkingDetail implements ParkingDetail {
  FakeParkingDetail({this.sessions, this.completed});
  final Map<String, ParkingSession>? sessions;
  final ParkingSession? completed;
  ApiError? failure;
  @override
  Future<ParkingSession> getSession(String id) async {
    final session = _value(
      sessions ?? {activeExample.id: activeExample},
      failure,
    )[id];
    return session ??
        (throw const ApiError('NOT_FOUND', 'Data tidak ditemukan.', 404));
  }

  @override
  Future<ParkingSession> completeSession(String id) async {
    await getSession(id);
    return completed ?? completedExample;
  }
}

class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.applied = true});
  final bool applied;
  ApiError? failure;
  final scheduled = <String>[];
  final cancelled = <String>[];
  int logoutCalls = 0;
  @override
  Future<bool> scheduleReminder(ParkingSession session) async {
    scheduled.add(session.id);
    return _value(applied, failure);
  }

  @override
  Future<bool> cancelReminder(String id) async {
    cancelled.add(id);
    return _value(applied, failure);
  }

  @override
  Future<void> cancelForLogout() async {
    logoutCalls++;
    _value(null, failure);
  }
}

class FakeParkingOverview extends ChangeNotifier implements ParkingOverview {
  FakeParkingOverview({
    this.active = const [],
    this.history = const [],
    this.summary,
  });
  final List<ParkingSession> active, history;
  final ParkingSummary? summary;
  ApiError? failure;
  HistoryFilters? historyFilters, statisticsFilters;
  List<ParkingSession> _active = const [], _history = const [];
  ParkingSummary? _statistics;
  @override
  List<ParkingSession> get activeSessions => _active;
  @override
  List<ParkingSession> get parkingHistory => _history;
  @override
  ParkingSummary? get statistics => _statistics;
  @override
  Future<void> refreshActive() async {
    _active = List.unmodifiable(_value(active, failure));
    notifyListeners();
  }

  @override
  Future<void> loadHistory(HistoryFilters filters) async {
    historyFilters = filters;
    _history = List.unmodifiable(_value(history, failure));
    notifyListeners();
  }

  @override
  Future<void> loadStatistics(HistoryFilters filters) async {
    statisticsFilters = filters;
    _statistics = _value(summary, failure);
    notifyListeners();
  }
}

CalculateCost fakeCalculateCost({int amount = 0, ApiError? failure}) =>
    (_, _) => _value(amount, failure);

T _value<T>(T result, ApiError? failure) {
  if (failure != null) throw failure;
  return result;
}

class MemoryTokens implements TokenStore {
  String? token;
  int clears = 0;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async {
    token = value;
  }

  @override
  Future<void> clear() async {
    clears++;
    token = null;
  }
}
