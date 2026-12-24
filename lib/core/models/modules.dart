import 'contracts.dart';

// Implement inside the responsible feature. Never use the fixture as an API fallback.
abstract interface class ParkingCreator {
  Future<ParkingSession> createSession(ParkingDraft draft);
}

abstract interface class ParkingDetail {
  Future<ParkingSession> getSession(String id);
  Future<ParkingSession> completeSession(String id);
}

abstract interface class ReminderScheduler {
  Future<bool> scheduleReminder(ParkingSession session);
  Future<bool> cancelReminder(String id);
  Future<void> cancelForLogout();
}

abstract interface class ParkingOverview {
  Future<void> refreshActive();
  Future<void> loadHistory(HistoryFilters filters);
  Future<void> loadStatistics(HistoryFilters filters);
}

typedef CalculateCost = int Function(Tariff tariff, Duration elapsed);
