import '../../../core/models/contracts.dart';
import '../../../core/models/modules.dart';
import '../../../core/network/api_client.dart';

class ApiParkingDetail implements ParkingDetail {
  ApiParkingDetail(this._api);

  final ApiClient _api;

  @override
  Future<ParkingSession> getSession(String id) async {
    final data = await _api.request<Map<String, dynamic>>('/sessions/$id');
    return ParkingSession.fromJson(data);
  }

  @override
  Future<ParkingSession> completeSession(String id) async {
    final data = await _api.request<Map<String, dynamic>>(
      '/sessions/$id/complete',
      method: 'PATCH',
    );
    return ParkingSession.fromJson(data);
  }
}
