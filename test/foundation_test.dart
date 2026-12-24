import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/network/api_client.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/dev/fixtures.dart';
import 'package:spark/main.dart';
import 'package:spark/main_phase1.dart';

class MemoryTokens implements TokenStore {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async {
    token = value;
  }

  @override
  Future<void> clear() async {
    token = null;
  }
}

void main() {
  test('Model UAS membaca contoh Phase 0', () {
    final operations = jsonDecode(
      File('docs/contracts/examples.json').readAsStringSync(),
    )['operations'];
    dynamic response(String name) => operations[name]['response']['data'];
    expect(previewSnapshots, [
      response('GET /sessions/:id'),
      response('PATCH /sessions/:id/complete'),
    ]);
    final active = ParkingSession.fromJson(previewSnapshots.first);
    final history = ParkingSession.fromJson(previewSnapshots.last);
    expect(active.photos.length, 2);
    expect(history.completedAt!.difference(history.startedAt).inMinutes, 155);
    expect(history.finalEstimatedCost, 13000);
    expect(
      ParkingSummary.fromJson(response('GET /statistics')).totalEstimatedCost,
      13000,
    );
    expect(User.fromJson(response('GET /auth/me')).id, 'u1');
    expect(City.fromJson(response('GET /cities')[0]).id, active.cityId);
    expect(Mall.fromJson(response('GET /places')[0]).id, active.placeId);
  });
  test('Path foto tetap di perangkat dan batal membersihkan draft', () {
    final provider = ParkingDraftProvider()..start();
    provider.edit((draft) => draft.vehiclePhotoPath = '/private/image.jpg');
    expect(
      jsonEncode(provider.draft!.toPayload()),
      isNot(contains('/private')),
    );
    provider.clear();
    expect(provider.draft, isNull);
    provider.dispose();
  });
  test('Statistik memakai filter yang sama tanpa urutan', () {
    const filters = HistoryFilters(vehicleId: 'v1');
    expect(filters.toQuery(statistics: true), {'vehicleId': 'v1'});
    expect(filters.toQuery()['status'], 'completed');
  });
  test('Health memanggil /api/health tanpa token', () async {
    final tokens = MemoryTokens()..token = 'example';
    final api = ApiClient(tokens, baseUrl: 'http://localhost:3000/api/');
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.uri.path, '/api/health');
          expect(request.headers.containsKey('Authorization'), false);
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {
                'data': {'database': 'ok'},
              },
            ),
          );
        },
      ),
    );
    await api.health();
    api.dio.close();
  });
  test(
    'API privat menolak token kosong dan menghapus token yang ditolak',
    () async {
      final tokens = MemoryTokens();
      final api = ApiClient(tokens);
      final denied = isA<ApiError>().having((e) => e.status, 'status', 401);
      await expectLater(api.request<Json>('/auth/me'), throwsA(denied));
      await tokens.write('old');
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            expect(request.headers['Authorization'], 'Bearer old');
            handler.reject(
              DioException(
                requestOptions: request,
                response: Response(
                  requestOptions: request,
                  statusCode: 401,
                  data: {
                    'error': {
                      'code': 'UNAUTHORIZED',
                      'message': 'Masuk kembali.',
                    },
                  },
                ),
              ),
            );
          },
        ),
      );
      await expectLater(api.request<Json>('/auth/me'), throwsA(denied));
      expect(tokens.token, isNull);
      api.dio.close();
    },
  );
  testWidgets('Rute UTS tetap membuka Login', (tester) async {
    await tester.pumpWidget(const SparkProviders(child: SparkApp()));
    expect(find.text('SPARK'), findsOneWidget);
  });
  testWidgets('Preview memisahkan contoh dan membuka empat rute tambahan', (
    tester,
  ) async {
    await tester.pumpWidget(const SparkProviders(child: FoundationApp()));
    expect(find.text('Cek koneksi'), findsOneWidget);
    for (final name in [
      'Kendaraan',
      'Form kendaraan',
      'Temukan kendaraan',
      'Statistik',
    ]) {
      final tile = find.text(name);
      await tester.scrollUntilVisible(
        tile,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.textContaining('Penanggung jawab'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
