import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contracts.dart';
import '../../../core/models/modules.dart';
import '../../../core/providers.dart';

class ParkingTariffFields extends StatelessWidget {
  const ParkingTariffFields({super.key});

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<ParkingDraftProvider>().draft;
    if (draft == null) {
      return const Text('Draft parkir tidak tersedia. Mulai ulang form.');
    }
    return _TariffEditor(key: ObjectKey(draft), draft: draft);
  }
}

class _TariffEditor extends StatefulWidget {
  const _TariffEditor({super.key, required this.draft});

  final ParkingDraft draft;

  @override
  State<_TariffEditor> createState() => _TariffEditorState();
}

class _TariffEditorState extends State<_TariffEditor> {
  late final TextEditingController _flat;
  late final TextEditingController _first;
  late final TextEditingController _next;
  late final TextEditingController _cap;
  late String _type;

  @override
  void initState() {
    super.initState();
    final tariff = widget.draft.tariff;
    _type = tariff.type;
    _flat = TextEditingController(text: tariff.flatFee?.toString() ?? '');
    _first = TextEditingController(text: tariff.firstHour?.toString() ?? '');
    _next = TextEditingController(text: tariff.nextHour?.toString() ?? '');
    _cap = TextEditingController(text: tariff.maxPerSession?.toString() ?? '');
  }

  @override
  void dispose() {
    _flat.dispose();
    _first.dispose();
    _next.dispose();
    _cap.dispose();
    super.dispose();
  }

  int? _amount(String value) {
    final text = value.trim();
    if (!RegExp(r'^[0-9]+$').hasMatch(text)) return null;
    final amount = int.tryParse(text);
    return amount != null && amount <= 2147483647 ? amount : null;
  }

  Tariff? _enteredTariff() {
    if (_type == 'free') return const Tariff.free();
    if (_type == 'flat') {
      final fee = _amount(_flat.text);
      return fee == null ? null : Tariff.flat(fee);
    }
    if (_type == 'hourly') {
      final first = _amount(_first.text);
      final next = _amount(_next.text);
      final cap = _amount(_cap.text);
      if (first == null ||
          next == null ||
          (_cap.text.trim().isNotEmpty && cap == null)) {
        return null;
      }
      return Tariff.hourly(first, next, maxPerSession: cap);
    }
    return null;
  }

  void _updateTariff() {
    final tariff = _enteredTariff();
    if (tariff != null) {
      context.read<ParkingDraftProvider>().edit(
        (draft) => draft.tariff = tariff,
      );
    }
  }

  Widget _amountField(
    String label,
    TextEditingController controller, {
    bool optional = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(labelText: label, prefixText: 'Rp '),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (optional && text.isEmpty) return null;
        if (_amount(text) == null) {
          return 'Isi nominal bulat antara 0 dan 2147483647.';
        }
        return null;
      },
      onChanged: (_) {
        setState(() {});
        _updateTariff();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tariff = _enteredTariff();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey((widget.draft, 'tariff-type')),
          initialValue: _type,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Jenis tarif'),
          items: const [
            DropdownMenuItem(value: 'free', child: Text('Gratis')),
            DropdownMenuItem(value: 'flat', child: Text('Tetap')),
            DropdownMenuItem(value: 'hourly', child: Text('Progresif per jam')),
          ],
          onChanged: (value) {
            if (value == null || value == _type) return;
            setState(() {
              _type = value;
              _flat.clear();
              _first.clear();
              _next.clear();
              _cap.clear();
            });
            _updateTariff();
          },
        ),
        if (_type == 'flat') ...[
          const SizedBox(height: 16),
          _amountField('Tarif tetap', _flat),
        ],
        if (_type == 'hourly') ...[
          const SizedBox(height: 16),
          _amountField('Tarif jam pertama', _first),
          const SizedBox(height: 16),
          _amountField('Tarif jam berikutnya', _next),
          const SizedBox(height: 16),
          _amountField('Batas per sesi (opsional)', _cap, optional: true),
        ],
        if (tariff != null) ...[
          const SizedBox(height: 16),
          Text(
            'Estimasi awal: Rp${context.read<CalculateCost>()(tariff, Duration.zero)}',
          ),
        ],
      ],
    );
  }
}
