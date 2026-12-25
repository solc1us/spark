// Explicit development entrypoint. Production does not import preview data.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/models/contracts.dart';
import 'core/providers.dart';
import 'core/network/api_client.dart';
import 'core/widgets/common.dart';
import 'dev/fixtures.dart';
import 'routes/app_routes.dart';
import 'routes/uas_routes.dart';

void main() => runApp(const SparkProviders(child: FoundationApp()));

class FoundationApp extends StatelessWidget {
  const FoundationApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: sparkTheme,
    routes: uasRoutes,
    home: const FoundationPage(),
  );
}

class FoundationPage extends StatefulWidget {
  const FoundationPage({super.key});
  @override
  State<FoundationPage> createState() => _FoundationPageState();
}

class _FoundationPageState extends State<FoundationPage> {
  bool loading = false;
  String? message;
  Future<void> check() async {
    setState(() {
      loading = true;
      message = null;
    });
    String result;
    try {
      await context.read<ApiClient>().health();
      result = 'API dan PostgreSQL terhubung.';
    } on ApiError catch (e) {
      result = e.message;
    } finally {
      if (mounted) setState(() => loading = false);
    }
    if (mounted) setState(() => message = result);
  }

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Spark · Uji fondasi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text('Koneksi server lokal', style: title),
            SelectableText(context.read<ApiClient>().dio.options.baseUrl),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: loading ? null : check,
              child: const Text('Cek koneksi'),
            ),
            if (loading || message != null)
              StatusPanel(
                message: message ?? 'Menghubungi server…',
                loading: loading,
              ),
            const SizedBox(height: 22),
            Text('Contoh sesi sebelum dan sesudah selesai', style: title),
            const Text('Data contoh ini tidak berasal dari server.'),
            for (final row in previewSnapshots)
              ParkingCard(session: ParkingSession.fromJson(row)),
            const SizedBox(height: 16),
            Text('Rute pengembangan', style: title),
            for (final entry in const {
              AppRoutes.vehicles: 'Kendaraan',
              AppRoutes.vehicleForm: 'Form kendaraan',
              AppRoutes.findVehicle: 'Temukan kendaraan',
              AppRoutes.statistics: 'Statistik',
            }.entries)
              ListTile(
                title: Text(entry.value),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(
                  context,
                  entry.key,
                  arguments: switch (entry.key) {
                    AppRoutes.findVehicle => 's1',
                    AppRoutes.statistics => const HistoryFilters(
                      vehicleId: 'v1',
                    ),
                    _ => null,
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
