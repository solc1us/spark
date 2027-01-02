import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/network/api_client.dart';
import 'package:spark/core/network/session_lifecycle.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/parking_create/data/catalog_client.dart';
import 'package:spark/features/parking_create/presentation/parking_place_field.dart';

import '../../support/fake_dependencies.dart';

const mallJson = {
  'id': 'm1',
  'name': 'Mall Bandung',
  'cityId': 'c1',
  'category': 'mall',
  'latitude': -6.9147,
  'longitude': 107.6098,
};
const secondMallJson = {
  'id': 'm2',
  'name': 'Mall Jakarta',
  'cityId': 'c2',
  'category': 'mall',
  'latitude': -6.2,
  'longitude': 106.8,
};

void main() {
  late MemoryTokens tokens;
  late SessionLifecycle session;
  late ApiClient api;
  late ParkingDraftProvider draft;
  late _FakeCatalog catalog;

  void initialize() {
    tokens = MemoryTokens()..token = 'token';
    session = SessionLifecycle(tokens);
    api = ApiClient(tokens, session: session);
    draft = ParkingDraftProvider(session)..start();
    catalog = _FakeCatalog(api, session);
  }

  tearDown(() {
    draft.dispose();
    api.close();
    session.dispose();
  });

  Widget form(GlobalKey<FormState> formKey) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: draft),
      Provider<CatalogClient>.value(value: catalog),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: Form(key: formKey, child: const ParkingPlaceField()),
      ),
    ),
  );

  testWidgets('loads and saves a mall for the selected city', (tester) async {
    initialize();
    final key = GlobalKey<FormState>();
    draft.edit((value) {
      value.mode = 'structured';
      value.category = 'mall';
    });
    await tester.pumpWidget(form(key));
    expect(find.text('Pilih kota terlebih dahulu.'), findsOneWidget);
    expect(catalog.requests, isEmpty);

    draft.edit((value) => value.cityId = 'c1');
    await tester.pumpAndSettle();
    expect(catalog.requests, ['c1']);
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Pilih mall.'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mall Bandung').last);
    await tester.pumpAndSettle();
    expect(draft.draft!.placeId, 'm1');
    expect(key.currentState!.validate(), isTrue);
  });

  testWidgets('ignores a previous city response after the city changes', (
    tester,
  ) async {
    initialize();
    final previous = Completer<List<Mall>>();
    catalog.responses['c1'] = previous.future;
    draft.edit((value) {
      value.mode = 'structured';
      value.category = 'mall';
      value.cityId = 'c1';
    });
    await tester.pumpWidget(form(GlobalKey<FormState>()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    draft.edit((value) {
      value.cityId = 'c2';
      value.placeId = null;
    });
    await tester.pumpAndSettle();
    previous.complete([Mall.fromJson(mallJson)]);
    await tester.pumpAndSettle();
    expect(catalog.requests, ['c1', 'c2']);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Mall Jakarta'), findsOneWidget);
    expect(find.text('Mall Bandung'), findsNothing);
  });

  testWidgets('handles an empty list and retries a failed request', (
    tester,
  ) async {
    initialize();
    draft.edit((value) {
      value.mode = 'structured';
      value.category = 'mall';
      value.cityId = 'c1';
    });
    catalog.failure = const ApiError(
      'NETWORK_ERROR',
      'Server tidak terjangkau.',
    );
    await tester.pumpWidget(form(GlobalKey<FormState>()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal memuat mall:'), findsOneWidget);
    catalog.failure = null;
    catalog.responses['c1'] = Future.value([]);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada mall di kota ini.'), findsOneWidget);
    expect(catalog.requests, ['c1', 'c1']);
  });

  testWidgets('shows when a previously selected mall is unavailable', (
    tester,
  ) async {
    initialize();
    draft.edit((value) {
      value.mode = 'structured';
      value.category = 'mall';
      value.cityId = 'c1';
      value.placeId = 'missing';
    });
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(form(key));
    await tester.pumpAndSettle();
    expect(find.text('Mall tidak tersedia. Pilih mall lain.'), findsOneWidget);
    expect(key.currentState!.validate(), isFalse);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mall Bandung').last);
    await tester.pumpAndSettle();
    expect(draft.draft!.placeId, 'm1');
    expect(key.currentState!.validate(), isTrue);
  });

  testWidgets('validates manual names and preserves free-mode optionality', (
    tester,
  ) async {
    initialize();
    final key = GlobalKey<FormState>();
    draft.edit((value) {
      value.mode = 'structured';
      value.category = 'event';
    });
    await tester.pumpWidget(form(key));
    expect(find.text('Wajib diisi'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '   ');
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Isi nama tempat.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Lapangan');
    expect(draft.draft!.placeName, 'Lapangan');
    expect(key.currentState!.validate(), isTrue);

    draft.edit((value) {
      value.mode = 'free';
      value.category = null;
      value.placeName = null;
    });
    await tester.pump();
    expect(find.text('Opsional'), findsOneWidget);
    expect(key.currentState!.validate(), isTrue);
    expect(catalog.requests, isEmpty);
  });

  test(
    'requests malls with city and token and rejects invalid responses',
    () async {
      initialize();
      var rows = <dynamic>[mallJson];
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            expect(request.uri.path, '/api/places');
            expect(request.queryParameters['cityId'], 'c1');
            expect(request.headers['Authorization'], 'Bearer token');
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {'data': rows},
              ),
            );
          },
        ),
      );
      final client = CatalogClient(api, session);
      final malls = await client.getMalls('c1');
      expect(malls.single.name, 'Mall Bandung');
      expect(() => malls.clear(), throwsUnsupportedError);
      final invalid = isA<ApiError>().having(
        (error) => error.code,
        'code',
        'INVALID_RESPONSE',
      );
      for (final invalidRows in [
        [secondMallJson],
        [
          {...mallJson, 'category': 'event'},
        ],
        [mallJson, mallJson],
      ]) {
        rows = invalidRows;
        await expectLater(client.getMalls('c1'), throwsA(invalid));
      }
      await expectLater(client.getMalls(' '), throwsArgumentError);
    },
  );

  test('rejects malls returned after the session changes', () async {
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
                'data': [mallJson],
              },
            ),
          );
        },
      ),
    );
    final result = CatalogClient(api, session).getMalls('c1');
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

class _FakeCatalog extends CatalogClient {
  _FakeCatalog(super.api, super.session);

  final requests = <String>[];
  final responses = <String, Future<List<Mall>>>{};
  ApiError? failure;

  @override
  Future<List<Mall>> getMalls(String cityId) {
    requests.add(cityId);
    if (failure case final error?) return Future.error(error);
    return responses[cityId] ??
        Future.value([
          Mall.fromJson(cityId == 'c1' ? mallJson : secondMallJson),
        ]);
  }
}
