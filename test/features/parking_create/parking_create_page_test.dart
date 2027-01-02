import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/models/modules.dart';
import 'package:spark/core/network/api_client.dart';
import 'package:spark/core/network/session_lifecycle.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/capture/presentation/draft_step_page.dart';
import 'package:spark/features/parking_create/data/catalog_client.dart';
import 'package:spark/features/parking_create/presentation/parking_create_page.dart';
import 'package:spark/features/parking_create/providers.dart';
import 'package:spark/routes/uas_routes.dart';

import '../../support/fake_dependencies.dart';

void main() {
  late ParkingDraftProvider draft;
  late FakeVehicleAccess vehicles;
  late SessionLifecycle session;
  late ApiClient api;
  late _FakeCatalog catalog;

  void initialize() {
    final tokens = MemoryTokens();
    session = SessionLifecycle(tokens);
    api = ApiClient(tokens, session: session);
    draft = ParkingDraftProvider(session);
    vehicles = FakeVehicleAccess(rows: [activeExample.vehicle, secondVehicle]);
    catalog = _FakeCatalog(api, session);
  }

  tearDown(() {
    draft.dispose();
    vehicles.dispose();
    api.close();
    session.dispose();
  });

  Widget app() => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: draft),
      ListenableProvider<VehicleAccess>.value(value: vehicles),
      Provider<CatalogClient>.value(value: catalog),
      ...tariffProviders,
    ],
    child: MaterialApp(
      routes: uasRoutes,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const ParkingCreatePage(),
              ),
            ),
            child: const Text('Buka form'),
          ),
        ),
      ),
    ),
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String field, String option) async {
    await tapVisible(
      tester,
      find.widgetWithText(DropdownButtonFormField<String>, field),
    );
    await tapVisible(tester, find.text(option).last);
  }

  Future<void> enter(WidgetTester tester, String label, String value) async {
    final field = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pump();
  }

  testWidgets('form passes the same draft to photo and clears it on cancel', (
    tester,
  ) async {
    initialize();
    await tester.pumpWidget(app());
    await tapVisible(tester, find.text('Buka form'));
    final startedDraft = draft.draft;
    expect(startedDraft, isNotNull);

    await choose(tester, 'Kendaraan', 'Vario (D 2345 AB)');
    await choose(tester, 'Kota', 'Bandung');
    await choose(tester, 'Metode pencatatan', 'Terstruktur');
    await choose(tester, 'Kategori tempat', 'Event');
    await enter(tester, 'Nama tempat', 'Lapangan');
    await choose(tester, 'Lingkungan parkir', 'Indoor');
    await choose(tester, 'Lantai atau area parkir', 'B2');
    await enter(tester, 'Zona (opsional)', 'C');
    await enter(tester, 'Catatan (opsional)', 'Dekat pintu');
    await enter(tester, 'Pengingat (menit, opsional)', '45');
    await choose(tester, 'Jenis tarif', 'Tetap');
    await enter(tester, 'Tarif tetap', '7000');
    await tapVisible(tester, find.text('Lanjut ke foto'));

    final photo = tester.widget<DraftStepPage>(find.byType(DraftStepPage));
    expect(photo.provider, same(draft));
    expect(photo.provider.draft, same(startedDraft));
    expect(startedDraft!.vehicleId, 'v2');
    expect(startedDraft.cityId, 'c1');
    expect(startedDraft.placeName, 'Lapangan');
    expect(startedDraft.floor, 'B2');
    expect(startedDraft.zone, 'C');
    expect(startedDraft.notes, 'Dekat pintu');
    expect(startedDraft.reminderMinutes, 45);
    expect(startedDraft.tariff.flatFee, 7000);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(draft.draft, same(startedDraft));
    expect(find.text('Lapangan'), findsOneWidget);
    await tapVisible(tester, find.text('Batal'));
    expect(draft.draft, isNull);
    expect(find.text('Buka form'), findsOneWidget);
  });

  testWidgets('required fields and invalid inputs block navigation', (
    tester,
  ) async {
    initialize();
    await tester.pumpWidget(app());
    await tapVisible(tester, find.text('Buka form'));
    await tapVisible(tester, find.text('Lanjut ke foto'));
    expect(find.byType(DraftStepPage), findsNothing);
    expect(find.text('Pilih kendaraan.'), findsOneWidget);
    expect(find.text('Pilih kota.'), findsOneWidget);
    expect(find.text('Pilih metode pencatatan.'), findsOneWidget);
    expect(find.text('Pilih indoor atau outdoor.'), findsOneWidget);

    await choose(tester, 'Kendaraan', 'Vario (D 2345 AB)');
    await choose(tester, 'Kota', 'Bandung');
    await choose(tester, 'Metode pencatatan', 'Bebas');
    await choose(tester, 'Lingkungan parkir', 'Outdoor');
    await enter(tester, 'Pengingat (menit, opsional)', '0');
    await choose(tester, 'Jenis tarif', 'Tetap');
    await tapVisible(tester, find.text('Lanjut ke foto'));
    expect(find.byType(DraftStepPage), findsNothing);
    expect(
      find.text('Isi durasi pengingat dengan menit positif.'),
      findsOneWidget,
    );
    expect(
      find.text('Isi nominal bulat antara 0 dan 2147483647.'),
      findsOneWidget,
    );
  });

  testWidgets('unavailable vehicle and city catalogs block stale selections', (
    tester,
  ) async {
    initialize();
    vehicles.failure = fixtureFailure;
    catalog.failure = fixtureFailure;
    await tester.pumpWidget(app());
    await tapVisible(tester, find.text('Buka form'));
    draft.edit((value) {
      value.vehicleId = 'v1';
      value.cityId = 'c1';
      value.mode = 'free';
      value.environment = 'outdoor';
    });
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Lanjut ke foto'));
    expect(find.byType(DraftStepPage), findsNothing);
    expect(
      find.text('Muat ulang kendaraan sebelum melanjutkan.'),
      findsOneWidget,
    );
    expect(find.text('Muat ulang kota sebelum melanjutkan.'), findsOneWidget);
  });

  testWidgets('a pending mall catalog blocks even a stale mall selection', (
    tester,
  ) async {
    initialize();
    await tester.pumpWidget(app());
    await tapVisible(tester, find.text('Buka form'));
    final pending = Completer<List<Mall>>();
    catalog.pendingMalls = pending.future;
    draft.edit((value) {
      value.vehicleId = 'v1';
      value.cityId = 'c1';
      value.mode = 'structured';
      value.category = 'mall';
      value.placeId = 'm1';
      value.environment = 'indoor';
    });
    await tester.pump();
    final button = find.text('Lanjut ke foto');
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    expect(find.byType(DraftStepPage), findsNothing);
    expect(find.text('Tunggu daftar mall selesai dimuat.'), findsOneWidget);

    pending.complete([]);
    await tester.pumpAndSettle();
    await tapVisible(tester, button);
    expect(find.byType(DraftStepPage), findsNothing);
    expect(find.text('Mall wajib dipilih.'), findsOneWidget);
  });
}

class _FakeCatalog extends CatalogClient {
  _FakeCatalog(super.api, super.session);

  ApiError? failure;
  Future<List<Mall>>? pendingMalls;

  @override
  Future<List<City>> getCities() async {
    if (failure case final error?) throw error;
    return [
      City.fromJson({
        'id': 'c1',
        'name': 'Bandung',
        'latitude': -6.917,
        'longitude': 107.61,
      }),
    ];
  }

  @override
  Future<List<Mall>> getMalls(String cityId) async {
    if (failure case final error?) throw error;
    return pendingMalls ?? [];
  }
}
