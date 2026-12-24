import 'package:flutter_test/flutter_test.dart';
import 'package:spark/core/network/api_client.dart';

// Run explicitly with the local API and PostgreSQL online. No plugin or login required.
void main() {
  test('Dio terhubung ke Spark API dan PostgreSQL lokal', () async {
    final api = ApiClient(
      SecureTokenStore(),
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://127.0.0.1:3000/api',
      ),
    );
    addTearDown(() => api.dio.close(force: true));
    await api.health();
  });
}
