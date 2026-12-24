import 'package:flutter/material.dart';

import 'app_routes.dart';
import '../features/vehicles/presentation/vehicles_page.dart';
import '../features/vehicles/presentation/vehicle_form_page.dart';
import '../features/find_vehicle/presentation/find_vehicle_page.dart';
import '../features/statistics/presentation/statistics_page.dart';

final uasRoutes = <String, WidgetBuilder>{
  AppRoutes.vehicles: (_) => const VehiclesPage(),
  AppRoutes.vehicleForm: (_) => const VehicleFormPage(),
  AppRoutes.findVehicle: (_) => const FindVehiclePage(),
  AppRoutes.statistics: (_) => const StatisticsPage(),
};
