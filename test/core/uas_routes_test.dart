import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/find_vehicle/presentation/find_vehicle_page.dart';
import 'package:spark/features/parking_detail/presentation/uas_parking_detail_page.dart';
import 'package:spark/features/statistics/presentation/statistics_page.dart';
import 'package:spark/features/vehicles/presentation/vehicle_form_page.dart';
import 'package:spark/main.dart';
import 'package:spark/routes/app_routes.dart';
import 'package:spark/routes/uas_routes.dart';

void main() {
  Future<NavigatorState> start(WidgetTester tester) async {
    await tester.pumpWidget(const SparkProviders(child: SparkApp()));
    return tester.state<NavigatorState>(find.byType(Navigator));
  }

  testWidgets('valid named routes deliver IDs and filters to their consumers', (
    tester,
  ) async {
    final navigator = await start(tester);
    navigator.pushNamed(AppRoutes.findVehicle, arguments: 's1');
    await tester.pumpAndSettle();
    expect(
      tester.widget<FindVehiclePage>(find.byType(FindVehiclePage)).sessionId,
      's1',
    );
    navigator.pop();
    await tester.pumpAndSettle();

    for (final id in [null, 'v1']) {
      navigator.pushNamed(AppRoutes.vehicleForm, arguments: id);
      await tester.pumpAndSettle();
      expect(
        tester.widget<VehicleFormPage>(find.byType(VehicleFormPage)).vehicleId,
        id,
      );
      navigator.pop();
      await tester.pumpAndSettle();
    }

    const filters = HistoryFilters(vehicleId: 'v2', sort: 'duration');
    for (final argument in [filters, null]) {
      navigator.pushNamed(AppRoutes.statistics, arguments: argument);
      await tester.pumpAndSettle();
      final page = tester.widget<StatisticsPage>(find.byType(StatisticsPage));
      expect(page.filters, same(argument ?? const HistoryFilters()));
      navigator.pop();
      await tester.pumpAndSettle();
    }

    navigator.pushNamed(AppRoutes.uasParkingDetail, arguments: 's2');
    await tester.pumpAndSettle();
    final detail = tester.widget<UasParkingDetailPage>(
      find.byType(UasParkingDetailPage),
    );
    expect(detail.sessionId, 's2');
    expect(find.byType(InvalidRouteArguments), findsNothing);
  });

  testWidgets(
    'invalid arguments show a recoverable route instead of starting a feature',
    (tester) async {
      final navigator = await start(tester);
      for (final (path, argument) in <(String, Object?)>[
        (AppRoutes.parkingDetail, null),
        (AppRoutes.uasParkingDetail, ' '),
        (AppRoutes.findVehicle, null),
        (AppRoutes.findVehicle, 1),
        (AppRoutes.vehicleForm, ''),
        (AppRoutes.statistics, 'v1'),
        (AppRoutes.uasCapturePhoto, null),
        (AppRoutes.uasConfirmLocation, 'draft'),
      ]) {
        navigator.pushNamed(path, arguments: argument);
        await tester.pumpAndSettle();
        expect(
          find.byType(InvalidRouteArguments),
          findsOneWidget,
          reason: path,
        );
        expect(navigator.canPop(), isTrue);
        navigator.pop();
        await tester.pumpAndSettle();
      }
    },
  );
}
