import 'package:flutter/material.dart';

import '../models/contracts.dart';

final sparkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffea580c)),
  scaffoldBackgroundColor: const Color(0xfff8fafc),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
    filled: true,
    fillColor: Colors.white,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
  ),
);

class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.message,
    this.onRetry,
    this.loading = false,
  });
  final String message;
  final VoidCallback? onRetry;
  final bool loading;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (loading) const LinearProgressIndicator(),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Text(message, textAlign: TextAlign.center),
      ),
      if (onRetry != null && !loading)
        OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
    ],
  );
}

class ParkingCard extends StatelessWidget {
  const ParkingCard({super.key, required this.session, this.onTap});
  final ParkingSession session;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final active = session.status == 'active';
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(active ? Icons.local_parking : Icons.task_alt),
        title: Text(
          '${session.vehicle.name} · ${session.placeName ?? session.cityName}',
        ),
        subtitle: Text(
          [
            active ? 'Aktif' : 'Selesai',
            session.floor,
            session.zone,
            session.pillar,
          ].nonNulls.join(' · '),
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      ),
    );
  }
}
