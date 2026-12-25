import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/models/modules.dart';

import '../../support/fake_dependencies.dart';

void main() {
  testWidgets(
    'a form can select vehicles and submit without Petra or a server',
    (tester) async {
      final vehicles = FakeVehicleAccess(
        rows: [activeExample.vehicle, secondVehicle],
      );
      addTearDown(vehicles.dispose);
      await vehicles.loadVehicles();
      final creator = FakeParkingCreator();
      final draft = ParkingDraft()..vehicleId = vehicles.primaryVehicle!.id;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ListenableProvider<VehicleAccess>.value(value: vehicles),
            Provider<ParkingCreator>.value(value: creator),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                final choices = context.watch<VehicleAccess>().vehicles;
                return Scaffold(
                  body: Column(
                    children: [
                      for (final vehicle in choices) Text(vehicle.name),
                      TextButton(
                        onPressed: () =>
                            context.read<ParkingCreator>().createSession(draft),
                        child: const Text('Submit probe'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      expect(find.text('Brio'), findsOneWidget);
      expect(find.text('Vario'), findsOneWidget);
      await tester.tap(find.text('Submit probe'));
      expect(creator.submitted?.vehicleId, 'v1');
      expect(() => vehicles.vehicles.clear(), throwsUnsupportedError);
    },
  );
}
