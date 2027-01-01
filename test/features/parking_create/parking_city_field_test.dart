import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/network/api_client.dart';
import 'package:spark/core/network/session_lifecycle.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/parking_create/data/catalog_client.dart';
import 'package:spark/features/parking_create/presentation/parking_city_field.dart';
import 'package:spark/features/parking_create/providers.dart';

import '../../support/fake_dependencies.dart';

void main() {
  const bandung = {
    'id': 'c1',
    'name': 'Bandung',
    'latitude': -6.917,
    'longitude': 107.61,
  };
  const jakarta = {
    'id': 'c2',
    'name': 'Jakarta',
    'latitude': -6.2,
    'longitude': 106.8,
  };
  late MemoryTokens tokens;
  late SessionLifecycle session;
  late ApiClient api;
  late _FakeApiClient widgetApi;
  late ParkingDraftProvider draft;

  void initialize() {
    tokens = MemoryTokens()..token = 'token';
    session = SessionLifecycle(tokens);
    api = ApiClient(tokens, session: session);
    widgetApi = _FakeApiClient(tokens, session);
    draft = ParkingDraftProvider(session)..start();
  }

  tearDown(() {
    draft.dispose();
    widgetApi.close();
    api.close();
    session.dispose();
  });

  Widget cityForm() => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: draft),
      ChangeNotifierProvider.value(value: session),
      Provider<ApiClient>.value(value: widgetApi),
      ...creationProviders,
    ],
    child: const MaterialApp(home: Scaffold(body: ParkingCityField())),
  );

  testWidgets('changing city clears the mall and keeps other draft fields', (
    tester,
  ) async {
    initialize();
    widgetApi.cities = [bandung, jakarta];
    draft.edit((value) {
      value.cityId = 'c1';
      value.placeId = 'm1';
      value.vehicleId = 'v2';
    });
    await tester.pumpWidget(cityForm());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bandung').last);
    await tester.pumpAndSettle();
    expect(draft.draft!.placeId, 'm1');

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jakarta').last);
    await tester.pumpAndSettle();
    expect(draft.draft!.cityId, 'c2');
    expect(draft.draft!.placeId, isNull);
    expect(draft.draft!.vehicleId, 'v2');
    expect(widgetApi.requests, 1);
  });

  testWidgets('shows a network error and can retry', (tester) async {
    initialize();
    widgetApi.cities = [bandung];
    widgetApi.failure = const ApiError(
      'NETWORK_ERROR',
      'Server tidak terjangkau.',
    );
    await tester.pumpWidget(cityForm());
    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal memuat kota:'), findsOneWidget);

    widgetApi.failure = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
  });

  testWidgets('shows empty and unavailable city states', (tester) async {
    initialize();
    widgetApi.cities = [];
    await tester.pumpWidget(cityForm());
    await tester.pumpAndSettle();
    expect(find.text('Belum ada kota tersedia.'), findsOneWidget);

    draft.clear();
    await tester.pump();
    widgetApi.cities = [jakarta];
    draft.start();
    draft.edit((value) => value.cityId = 'c1');
    await tester.pumpAndSettle();
    expect(find.text('Kota tidak tersedia. Pilih kota lain.'), findsOneWidget);
  });

  testWidgets('loads a fresh catalog after the draft is cleared on logout', (
    tester,
  ) async {
    initialize();
    widgetApi.cities = [bandung];
    await tester.pumpWidget(cityForm());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bandung').last);
    await tester.pumpAndSettle();

    await session.logout();
    await tester.pumpAndSettle();
    expect(
      find.text('Draft parkir tidak tersedia. Mulai ulang form.'),
      findsOneWidget,
    );

    widgetApi.cities = [jakarta];
    await session.establish('new-token');
    draft.start();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Jakarta'), findsOneWidget);
    expect(find.text('Bandung'), findsNothing);
    expect(widgetApi.requests, 2);
  });

  test('requests the city catalog with the current token', () async {
    initialize();
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.uri.path, '/api/cities');
          expect(request.headers['Authorization'], 'Bearer token');
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {
                'data': [bandung],
              },
            ),
          );
        },
      ),
    );
    final cities = await CatalogClient(api, session).getCities();
    expect(cities.single.id, 'c1');
    expect(cities.single.name, 'Bandung');
  });

  test(
    'rejects invalid or duplicate cities instead of returning a catalog',
    () async {
      initialize();
      var rows = <dynamic>[
        {'id': 'c1'},
      ];
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) => handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {'data': rows},
            ),
          ),
        ),
      );
      final catalog = CatalogClient(api, session);
      final invalid = isA<ApiError>().having(
        (error) => error.code,
        'code',
        'INVALID_RESPONSE',
      );
      await expectLater(catalog.getCities(), throwsA(invalid));
      rows = [bandung, bandung];
      await expectLater(catalog.getCities(), throwsA(invalid));
    },
  );

  test('rejects a response from a previous login session', () async {
    initialize();
    final sent = Completer<void>();
    final respond = Completer<void>();
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) async {
          sent.complete();
          await respond.future;
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {
                'data': [bandung],
              },
            ),
          );
        },
      ),
    );
    final result = CatalogClient(api, session).getCities();
    await sent.future;
    await session.establish('new-token');
    respond.complete();
    await expectLater(
      result,
      throwsA(
        isA<ApiError>().having(
          (error) => error.code,
          'code',
          'SESSION_CHANGED',
        ),
      ),
    );
  });
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient(super.tokens, SessionLifecycle session)
    : super(session: session);

  List<Map<String, Object>> cities = [];
  ApiError? failure;
  int requests = 0;

  @override
  Future<T> request<T>(
    String path, {
    String method = 'GET',
    Object? body,
    Map<String, dynamic>? query,
    bool authenticated = true,
    bool bytes = false,
  }) async {
    if (path != '/cities') throw StateError('Unexpected path: $path');
    requests++;
    final error = failure;
    if (error != null) throw error;
    final Object result = cities;
    if (result is! T) throw StateError('Unexpected response type.');
    return result as T;
  }
}
