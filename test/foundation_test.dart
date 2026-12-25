import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/network/session_lifecycle.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/core/widgets/common.dart';
import 'package:spark/dev/fixtures.dart';
import 'package:spark/main.dart';
import 'package:spark/main_phase1.dart';
import 'package:spark/pages/login_page.dart';
import 'package:spark/routes/app_routes.dart';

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

  test('Statistik memakai filter yang sama tanpa urutan', () {
    const filters = HistoryFilters(vehicleId: 'v1');
    expect(filters.toQuery(statistics: true), {'vehicleId': 'v1'});
    expect(filters.toQuery()['status'], 'completed');
  });

  test(
    'shared tariff cases round-trip through Flutter using whole seconds',
    () {
      final rows = jsonDecode(
        File('docs/contracts/tariff-cases.json').readAsStringSync(),
      ) as List;
      expect(rows.map((row) => row['elapsedSeconds']), [
        10800,
        10800,
        0,
        3600,
        3601,
        7200,
        9300,
        36000,
      ]);
      for (final row in rows) {
        expect(Tariff.fromJson(row['tariff']).toJson(), row['tariff']);
        expect(
          Duration(seconds: row['elapsedSeconds']).inSeconds,
          row['elapsedSeconds'],
        );
        expect(row['expectedRupiah'], isA<int>());
      }
    },
  );

  testWidgets(
    'shared providers start with the UTS login and an empty UAS draft',
    (tester) async {
      await tester.pumpWidget(const SparkProviders(child: SparkApp()));
      final context = tester.element(find.byType(LoginPage));
      expect(context.read<SessionLifecycle>().lastEndReason, isNull);
      expect(context.read<ParkingDraftProvider>().draft, isNull);
    },
  );

  testWidgets(
    'development preview shows both examples and links all four routes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const SparkProviders(child: FoundationApp()));
      expect(find.text('Cek koneksi'), findsOneWidget);
      for (final (label, path) in [
        ('Kendaraan', AppRoutes.vehicles),
        ('Form kendaraan', AppRoutes.vehicleForm),
        ('Temukan kendaraan', AppRoutes.findVehicle),
        ('Statistik', AppRoutes.statistics),
      ]) {
        final tile = find.widgetWithText(ListTile, label);
        await tester.scrollUntilVisible(
          tile,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(tile);
        await tester.pumpAndSettle();
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(
          ModalRoute.of(tester.element(find.byType(Scaffold).last))!
              .settings
              .name,
          path,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(
        tester
            .widgetList<ParkingCard>(find.byType(ParkingCard))
            .map((card) => card.session.status),
        ['active', 'completed'],
      );
    },
  );
}
