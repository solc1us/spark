import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contracts.dart';
import '../../../core/providers.dart';

class ParkingAreaFields extends StatefulWidget {
  const ParkingAreaFields({super.key});

  @override
  State<ParkingAreaFields> createState() => _ParkingAreaFieldsState();
}

class _ParkingAreaFieldsState extends State<ParkingAreaFields> {
  static const _presets = ['B1', 'B2', 'R1', 'R2'];
  static const _other = 'other';

  ParkingDraft? _draft;
  String? _observedFloor;
  String _area = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final draft = context.watch<ParkingDraftProvider>().draft;
    if (!identical(_draft, draft) || _observedFloor != draft?.floor) {
      _draft = draft;
      _observedFloor = draft?.floor;
      final floor = draft?.floor;
      _area = floor == null || floor.isEmpty
          ? ''
          : _presets.contains(floor)
          ? floor
          : _other;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParkingDraftProvider>();
    final draft = provider.draft;
    if (draft == null) {
      return const Text('Draft parkir tidak tersedia. Mulai ulang form.');
    }
    final environment = ['indoor', 'outdoor'].contains(draft.environment)
        ? draft.environment
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey((draft, 'environment', environment)),
          initialValue: environment,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Lingkungan parkir'),
          items: const [
            DropdownMenuItem(value: 'indoor', child: Text('Indoor')),
            DropdownMenuItem(value: 'outdoor', child: Text('Outdoor')),
          ],
          validator: (value) =>
              value == null ? 'Pilih indoor atau outdoor.' : null,
          onChanged: (value) {
            if (value != null && value != draft.environment) {
              provider.edit((draft) => draft.environment = value);
            }
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: ValueKey((draft, 'area', _area)),
          initialValue: _area,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Lantai atau area parkir',
            helperText: 'Opsional',
          ),
          items: const [
            DropdownMenuItem(value: '', child: Text('Tanpa area')),
            DropdownMenuItem(value: 'B1', child: Text('B1')),
            DropdownMenuItem(value: 'B2', child: Text('B2')),
            DropdownMenuItem(value: 'R1', child: Text('R1')),
            DropdownMenuItem(value: 'R2', child: Text('R2')),
            DropdownMenuItem(value: _other, child: Text('Lainnya')),
          ],
          onChanged: (value) {
            if (value == null || value == _area) return;
            final floor = value == '' || value == _other ? null : value;
            setState(() {
              _area = value;
              _observedFloor = floor;
            });
            provider.edit((draft) => draft.floor = floor);
          },
        ),
        if (_area == _other) ...[
          const SizedBox(height: 16),
          TextFormField(
            key: ValueKey((draft, 'custom-floor')),
            initialValue: draft.floor,
            decoration: const InputDecoration(labelText: 'Kode area'),
            validator: (value) {
              final code = value?.trim() ?? '';
              if (code.isEmpty) return 'Isi kode area parkir.';
              if (code.toLowerCase() == 'lainnya') {
                return 'Masukkan kode area parkir.';
              }
              return null;
            },
            onChanged: (value) {
              final floor = value.trim().isEmpty ? null : value;
              _observedFloor = floor;
              provider.edit((draft) => draft.floor = floor);
            },
          ),
        ],
        const SizedBox(height: 16),
        TextFormField(
          key: ValueKey((draft, 'zone')),
          initialValue: draft.zone,
          decoration: const InputDecoration(labelText: 'Zona (opsional)'),
          onChanged: (value) => provider.edit(
            (draft) => draft.zone = value.trim().isEmpty ? null : value,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: ValueKey((draft, 'pillar')),
          initialValue: draft.pillar,
          decoration: const InputDecoration(labelText: 'Pilar (opsional)'),
          onChanged: (value) => provider.edit(
            (draft) => draft.pillar = value.trim().isEmpty ? null : value,
          ),
        ),
      ],
    );
  }
}
