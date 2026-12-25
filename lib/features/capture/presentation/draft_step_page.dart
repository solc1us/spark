import 'package:flutter/material.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/module_placeholder.dart';

enum DraftStep { capture, confirmLocation }

class DraftStepPage extends StatelessWidget {
  const DraftStepPage({super.key, required this.provider, required this.step});
  final ParkingDraftProvider provider;
  final DraftStep step;

  @override
  Widget build(BuildContext context) => ModulePlaceholder(
    title: step == DraftStep.capture ? 'Ambil foto' : 'Konfirmasi lokasi',
    owner: 'Jeremy',
    argumentSummary: 'Kota draft: ${provider.draft?.cityId ?? "—"}',
  );
}
