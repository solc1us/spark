import 'package:flutter/foundation.dart';

import '../../core/models/contracts.dart';
import '../../core/models/modules.dart';
import '../../core/network/session_lifecycle.dart';
import 'data/overview_repository.dart';

class ParkingOverviewProvider extends ChangeNotifier
    implements ParkingOverview {
  ParkingOverviewProvider(this._repository, this._session) {
    _session.addListener(_handleSessionEnd);
  }

  final OverviewRepository _repository;
  final SessionLifecycle _session;

  List<ParkingSession> _activeSessions = const [];
  List<ParkingSession> _parkingHistory = const [];
  ParkingSummary? _statistics;
  HistoryFilters _historyFilters = const HistoryFilters();

  int _epoch = 0;
  int _activeRequestId = 0;
  int _historyRequestId = 0;
  int _statisticsRequestId = 0;
  bool _disposed = false;

  @override
  List<ParkingSession> get activeSessions => _activeSessions;

  @override
  List<ParkingSession> get parkingHistory => _parkingHistory;

  @override
  ParkingSummary? get statistics => _statistics;

  HistoryFilters get historyFilters => _historyFilters;

  @override
  Future<void> refreshActive() async {
    final requestId = ++_activeRequestId;
    final epoch = _epoch;
    final start = await _session.snapshot();
    if (_disposed || epoch != _epoch || requestId != _activeRequestId) {
      return;
    }
    final sessions = await _repository.fetchActiveSessions();
    if (!await _isCurrent(start, epoch) || requestId != _activeRequestId) {
      return;
    }
    _activeSessions = sessions;
    notifyListeners();
  }

  @override
  Future<void> loadHistory(HistoryFilters filters) async {
    final requestId = ++_historyRequestId;
    final epoch = _epoch;
    final start = await _session.snapshot();
    if (_disposed || epoch != _epoch || requestId != _historyRequestId) {
      return;
    }
    _historyFilters = filters;
    final sessions = await _repository.fetchHistory(filters);
    if (!await _isCurrent(start, epoch) || requestId != _historyRequestId) {
      return;
    }
    _parkingHistory = sessions;
    notifyListeners();
  }

  @override
  Future<void> loadStatistics(HistoryFilters filters) async {
    final requestId = ++_statisticsRequestId;
    final epoch = _epoch;
    final start = await _session.snapshot();
    if (_disposed || epoch != _epoch || requestId != _statisticsRequestId) {
      return;
    }
    final summary = await _repository.fetchStatistics(filters);
    if (!await _isCurrent(start, epoch) || requestId != _statisticsRequestId) {
      return;
    }
    _statistics = summary;
    notifyListeners();
  }

  Future<bool> _isCurrent(
    ({String? token, int revision}) start,
    int epoch,
  ) async {
    if (_disposed || epoch != _epoch) return false;
    final current = await _session.snapshot();
    return !_disposed &&
        epoch == _epoch &&
        current.revision == start.revision &&
        current.token == start.token;
  }

  void _handleSessionEnd() {
    if (_disposed) return;
    _epoch++;
    _activeRequestId++;
    _historyRequestId++;
    _statisticsRequestId++;
    _activeSessions = const [];
    _parkingHistory = const [];
    _statistics = null;
    _historyFilters = const HistoryFilters();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _session.removeListener(_handleSessionEnd);
    _activeSessions = const [];
    _parkingHistory = const [];
    _statistics = null;
    _historyFilters = const HistoryFilters();
    super.dispose();
  }
}
