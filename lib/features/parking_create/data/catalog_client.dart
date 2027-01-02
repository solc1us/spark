import '../../../core/models/contracts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/session_lifecycle.dart';

class CatalogClient {
  const CatalogClient(this._api, this._session);

  final ApiClient _api;
  final SessionLifecycle _session;

  Future<List<dynamic>> _load(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final before = await _session.snapshot();
    final rows = await _api.request<List<dynamic>>(path, query: query);
    final after = await _session.snapshot();
    if (before != after) {
      throw const ApiError('SESSION_CHANGED', 'Sesi telah berubah. Coba lagi.');
    }
    return rows;
  }

  bool _isLocation(Map<String, dynamic> row, Set<String> ids) {
    return row['id'] is String &&
        (row['id'] as String).trim().isNotEmpty &&
        row['name'] is String &&
        (row['name'] as String).trim().isNotEmpty &&
        row['latitude'] is num &&
        row['longitude'] is num &&
        (row['latitude'] as num).isFinite &&
        (row['longitude'] as num).isFinite &&
        ids.add(row['id'] as String);
  }

  Future<List<City>> getCities() async {
    final rows = await _load('/cities');
    final cities = <City>[];
    final ids = <String>{};
    for (final row in rows) {
      if (row is! Map<String, dynamic> || !_isLocation(row, ids)) {
        throw const ApiError(
          'INVALID_RESPONSE',
          'Data kota dari server tidak valid.',
        );
      }
      cities.add(City.fromJson(row));
    }
    return List.unmodifiable(cities);
  }

  Future<List<Mall>> getMalls(String cityId) async {
    if (cityId.trim().isEmpty) {
      throw ArgumentError.value(cityId, 'cityId', 'Kota wajib dipilih.');
    }
    final rows = await _load('/places', query: {'cityId': cityId});
    final malls = <Mall>[];
    final ids = <String>{};
    for (final row in rows) {
      if (row is! Map<String, dynamic> ||
          row['cityId'] != cityId ||
          row['category'] != 'mall' ||
          !_isLocation(row, ids)) {
        throw const ApiError(
          'INVALID_RESPONSE',
          'Data mall dari server tidak valid.',
        );
      }
      malls.add(Mall.fromJson(row));
    }
    return List.unmodifiable(malls);
  }
}
