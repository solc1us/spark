import '../../../core/models/contracts.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/session_lifecycle.dart';

class CatalogClient {
  const CatalogClient(this._api, this._session);

  final ApiClient _api;
  final SessionLifecycle _session;

  Future<List<City>> getCities() async {
    final before = await _session.snapshot();
    final rows = await _api.request<List<dynamic>>('/cities');
    final after = await _session.snapshot();
    if (before != after) {
      throw const ApiError('SESSION_CHANGED', 'Sesi telah berubah. Coba lagi.');
    }

    final cities = <City>[];
    final ids = <String>{};
    for (final row in rows) {
      if (row is! Map<String, dynamic> ||
          row['id'] is! String ||
          (row['id'] as String).trim().isEmpty ||
          row['name'] is! String ||
          (row['name'] as String).trim().isEmpty ||
          row['latitude'] is! num ||
          row['longitude'] is! num ||
          !(row['latitude'] as num).isFinite ||
          !(row['longitude'] as num).isFinite ||
          !ids.add(row['id'] as String)) {
        throw const ApiError(
          'INVALID_RESPONSE',
          'Data kota dari server tidak valid.',
        );
      }
      cities.add(City.fromJson(row));
    }
    return List.unmodifiable(cities);
  }
}
