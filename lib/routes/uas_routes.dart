import 'package:flutter/material.dart';

import '../core/models/contracts.dart';
import '../core/providers.dart';
import '../features/capture/presentation/draft_step_page.dart';
import '../features/find_vehicle/presentation/find_vehicle_page.dart';
import '../features/parking_detail/presentation/uas_parking_detail_page.dart';
import '../features/statistics/presentation/statistics_page.dart';
import '../features/vehicles/presentation/vehicle_form_page.dart';
import '../features/vehicles/presentation/vehicles_page.dart';
import 'app_routes.dart';

Object? routeArgument(BuildContext context) =>
    ModalRoute.of(context)?.settings.arguments;

String? routeId(Object? argument) =>
    argument is String && argument.trim().isNotEmpty ? argument : null;

final uasRoutes = <String, WidgetBuilder>{
  AppRoutes.vehicles: (_) => const VehiclesPage(),
  AppRoutes.vehicleForm: (context) {
    final argument = routeArgument(context);
    final id = routeId(argument);
    return argument == null || id != null
        ? VehicleFormPage(vehicleId: id)
        : const InvalidRouteArguments();
  },
  AppRoutes.findVehicle: (context) {
    final id = routeId(routeArgument(context));
    return id == null
        ? const InvalidRouteArguments()
        : FindVehiclePage(sessionId: id);
  },
  AppRoutes.uasParkingDetail: (context) {
    final id = routeId(routeArgument(context));
    return id == null
        ? const InvalidRouteArguments()
        : UasParkingDetailPage(sessionId: id);
  },
  AppRoutes.statistics: (context) {
    final argument = routeArgument(context);
    if (argument != null && argument is! HistoryFilters) {
      return const InvalidRouteArguments();
    }
    return StatisticsPage(
      filters: argument as HistoryFilters? ?? const HistoryFilters(),
    );
  },
  AppRoutes.uasCapturePhoto: (context) =>
      _draftStep(context, DraftStep.capture),
  AppRoutes.uasConfirmLocation: (context) =>
      _draftStep(context, DraftStep.confirmLocation),
};

Widget _draftStep(BuildContext context, DraftStep step) {
  final draft = routeArgument(context);
  if (draft is! ParkingDraftProvider || draft.draft == null) {
    return const InvalidRouteArguments();
  }
  return ListenableBuilder(
    listenable: draft,
    builder: (_, _) => draft.draft == null
        ? const InvalidRouteArguments()
        : DraftStepPage(provider: draft, step: step),
  );
}

class InvalidRouteArguments extends StatelessWidget {
  const InvalidRouteArguments({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Halaman tidak tersedia')),
    body: const Center(
      child: Text('Data navigasi tidak lengkap atau tidak valid.'),
    ),
  );
}
