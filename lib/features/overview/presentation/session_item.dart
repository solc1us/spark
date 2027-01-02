import 'package:flutter/material.dart';

import '../../../core/models/contracts.dart';
import '../../../core/models/modules.dart';
import '../../../core/widgets/common.dart';

String formatRupiah(int amount) {
  final digits = (amount < 0 ? 0 : amount).toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return 'Rp$buf';
}

String formatDuration(Duration duration) {
  if (duration.inSeconds <= 0) return '0 mnt';
  final totalMinutes = duration.inMinutes;
  if (totalMinutes == 0) return '< 1 mnt';
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return '$minutes mnt';
  if (minutes == 0) return '$hours jam';
  return '$hours jam $minutes mnt';
}

class SessionItem extends StatelessWidget {
  const SessionItem({
    super.key,
    required this.session,
    this.onTap,
    this.calculateCost,
    this.now,
  });

  final ParkingSession session;
  final VoidCallback? onTap;
  final CalculateCost? calculateCost;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final endTime = session.completedAt ?? (now ?? DateTime.now()).toUtc();
    final rawElapsed = endTime.difference(session.startedAt);
    final elapsed = rawElapsed.isNegative ? Duration.zero : rawElapsed;
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: Colors.black54);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParkingCard(session: session, onTap: onTap),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _metaItem(Icons.schedule, formatDuration(elapsed), style),
              _metaItem(Icons.payments_outlined, _costLabel(elapsed), style),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metaItem(IconData icon, String label, TextStyle? style) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.black54),
        const SizedBox(width: 4),
        Text(label, style: style),
      ],
    );
  }

  String _costLabel(Duration elapsed) {
    final finalCost = session.finalEstimatedCost;
    if (finalCost != null) return formatRupiah(finalCost);
    final calc = calculateCost;
    if (calc != null) {
      return 'Est. ${formatRupiah(calc(session.tariff, elapsed))}';
    }
    return switch (session.tariff.type) {
      'free' => 'Gratis',
      'flat' => 'Est. ${formatRupiah(session.tariff.flatFee ?? 0)}',
      _ => 'Tarif per jam',
    };
  }
}
