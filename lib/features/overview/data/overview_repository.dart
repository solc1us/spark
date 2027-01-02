import '../../../core/models/contracts.dart';
import '../../../core/network/api_client.dart';

class OverviewRepository {
  const OverviewRepository(this._api);

  final ApiClient _api;

  Future<List<ParkingSession>> fetchActiveSessions() =>
      _fetchSessions(const {'status': 'active'});

  Future<List<ParkingSession>> fetchHistory(HistoryFilters filters) =>
      _fetchSessions(filters.toQuery());

  Future<ParkingSummary> fetchStatistics(HistoryFilters filters) async {
    final data = await _api.request<Json>(
      '/statistics',
      query: filters.toQuery(statistics: true),
    );
    return ParkingSummary.fromJson(data);
  }

  Future<List<ParkingSession>> _fetchSessions(Json query) async {
    final rows = await _api.request<List<dynamic>>('/sessions', query: query);
    return List<ParkingSession>.unmodifiable(
      rows.map((row) {
        if (row is! Json) {
          throw const ApiError(
            'INVALID_RESPONSE',
            'Format respons API tidak sesuai.',
          );
        }
        return ParkingSession.fromJson(row);
      }),
    );
  }
}
