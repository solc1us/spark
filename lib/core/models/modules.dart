import 'package:flutter/foundation.dart';

import 'contracts.dart';

// Implement inside the responsible feature. Async failures are reported by
// throwing (normally ApiError), not by silently substituting fixture data.

/// Petra: the current user is null before restoration or after session end.
abstract interface class Authentication implements Listenable {
  User? get currentUser;
  Future<void> restore();
  Future<void> login(String email, String password);
  Future<void> register(String name, String email, String password);
  Future<void> logout();
}

typedef VehicleInput = ({
  String name,
  String type,
  String plate,
  String color,
  bool isPrimary,
});

/// Petra: expose an immutable collection and the non-archived primary, if any.
abstract interface class VehicleAccess implements Listenable {
  List<Vehicle> get vehicles;
  Vehicle? get primaryVehicle;
  Future<void> loadVehicles({bool includeArchived = false});
  Future<Vehicle> addVehicle(VehicleInput input);
  Future<Vehicle> updateVehicle(String id, VehicleInput input);
  Future<void> archiveVehicle(String id);
}

/// Meizar: returns the confirmed server session; local reminder errors must
/// not turn an already-saved session into a failed creation.
abstract interface class ParkingCreator {
  Future<ParkingSession> createSession(ParkingDraft draft);
}

/// Dhaifullah: missing or inaccessible sessions fail rather than returning null.
abstract interface class ParkingDetail {
  Future<ParkingSession> getSession(String id);
  Future<ParkingSession> completeSession(String id);
}

/// Dhaifullah: false means the requested local action was not applied.
abstract interface class ReminderScheduler {
  Future<bool> scheduleReminder(ParkingSession session);
  Future<bool> cancelReminder(String id);
  Future<void> cancelForLogout();
}

/// Ariz: read-only snapshots; summary is null until loaded or after session end.
abstract interface class ParkingOverview implements Listenable {
  List<ParkingSession> get activeSessions;
  List<ParkingSession> get parkingHistory;
  ParkingSummary? get statistics;
  Future<void> refreshActive();
  Future<void> loadHistory(HistoryFilters filters);
  Future<void> loadStatistics(HistoryFilters filters);
}

/// Meizar: truncate nonnegative elapsed duration to whole seconds; return rupiah.
typedef CalculateCost = int Function(Tariff tariff, Duration elapsed);
