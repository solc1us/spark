import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/models/modules.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/parking_create/presentation/parking_vehicle_field.dart';

import '../../support/fake_dependencies.dart';

void main() {
  Widget vehicleForm(ParkingDraftProvider draft, FakeVehicleAccess vehicles) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: draft),
        ListenableProvider<VehicleAccess>.value(value: vehicles),
      ],
      child: const MaterialApp(home: Scaffold(body: ParkingVehicleField())),
    );
  }

  testWidgets('selects a second vehicle and keeps it in the draft', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final vehicles = FakeVehicleAccess(
      rows: [activeExample.vehicle, secondVehicle],
    );
    addTearDown(draft.dispose);
    addTearDown(vehicles.dispose);
    await tester.pumpWidget(vehicleForm(draft, vehicles));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vario (D 2345 AB)').last);
    await tester.pumpAndSettle();
    expect(draft.draft!.vehicleId, 'v2');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(vehicleForm(draft, vehicles));
    await tester.pumpAndSettle();
    expect(find.text('Vario (D 2345 AB)'), findsOneWidget);
    expect(draft.draft!.vehicleId, 'v2');

    draft.clear();
    await tester.pump();
    expect(
      find.text('Draft parkir tidak tersedia. Mulai ulang form.'),
      findsOneWidget,
    );
  });

  testWidgets('shows an error and retries loading vehicles', (tester) async {
    final draft = ParkingDraftProvider()..start();
    final vehicles = FakeVehicleAccess(rows: [secondVehicle])
      ..failure = fixtureFailure;
    addTearDown(draft.dispose);
    addTearDown(vehicles.dispose);
    await tester.pumpWidget(vehicleForm(draft, vehicles));
    await tester.pumpAndSettle();
    expect(
      find.text('Gagal memuat kendaraan: Simulasi gagal.'),
      findsOneWidget,
    );
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);

    vehicles.failure = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
  });

  testWidgets('handles an empty list and an unavailable selected vehicle', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final empty = FakeVehicleAccess();
    final otherVehicle = FakeVehicleAccess(rows: [secondVehicle]);
    addTearDown(draft.dispose);
    addTearDown(empty.dispose);
    addTearDown(otherVehicle.dispose);

    await tester.pumpWidget(vehicleForm(draft, empty));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada kendaraan. Tambahkan kendaraan dahulu.'),
      findsOneWidget,
    );

    draft.edit((value) => value.vehicleId = 'v1');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(vehicleForm(draft, otherVehicle));
    await tester.pumpAndSettle();
    expect(
      find.text('Kendaraan tidak tersedia. Pilih kendaraan lain.'),
      findsOneWidget,
    );
    expect(draft.draft!.vehicleId, 'v1');
  });

  testWidgets('does not show archived vehicles', (tester) async {
    final archived = Vehicle.fromJson({
      'id': 'archived',
      'name': 'Lama',
      'type': 'car',
      'plate': 'D 1234 ZZ',
      'color': 'Putih',
      'isPrimary': false,
      'archivedAt': '2026-12-01T00:00:00Z',
    });
    final draft = ParkingDraftProvider()..start();
    final vehicles = _VehiclesIncludingArchived(
      rows: [secondVehicle, archived],
    );
    addTearDown(draft.dispose);
    addTearDown(vehicles.dispose);
    await tester.pumpWidget(vehicleForm(draft, vehicles));
    await tester.pumpAndSettle();
    expect(vehicles.vehicles, contains(archived));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Lama (D 1234 ZZ)'), findsNothing);
    expect(find.text('Vario (D 2345 AB)'), findsOneWidget);
  });
}

class _VehiclesIncludingArchived extends FakeVehicleAccess {
  _VehiclesIncludingArchived({required super.rows});

  @override
  Future<void> loadVehicles({bool includeArchived = false}) =>
      super.loadVehicles(includeArchived: true);
}
