import 'package:flutter/material.dart';

import 'core/providers.dart';
import 'features/auth/presentation/account_app.dart';
import 'core/widgets/common.dart';
import 'routes/uas_routes.dart';

import 'pages/add_parking_page.dart';
import 'pages/capture_photo_page.dart';
import 'pages/confirm_location_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/parking_detail_page.dart';
import 'pages/parking_history_page.dart';
import 'pages/register_page.dart';

import 'routes/app_routes.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.initialize();

  runApp(const SparkProviders(child: AccountApp()));
}

class SparkApp extends StatelessWidget {
  const SparkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spark – Spot My Park',
      debugShowCheckedModeBanner: false,
      theme: sparkTheme,
      initialRoute: AppRoutes.login,
      routes: {
        ...uasRoutes,
        AppRoutes.login: (_) => const LoginPage(),
        AppRoutes.register: (_) => const RegisterPage(),
        AppRoutes.home: (_) => const HomePage(),
        AppRoutes.addParking: (_) => const AddParkingPage(),
        AppRoutes.capturePhoto: (_) => const CapturePhotoPage(),
        AppRoutes.confirmLocation: (_) => const ConfirmLocationPage(),
        AppRoutes.parkingHistory: (_) => const ParkingHistoryPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name != AppRoutes.parkingDetail) {
          return null;
        }

        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) {
            final id = routeId(settings.arguments);

            return id == null
                ? const InvalidRouteArguments()
                : ParkingDetailPage(parkingSessionId: id);
          },
        );
      },
    );
  }
}
