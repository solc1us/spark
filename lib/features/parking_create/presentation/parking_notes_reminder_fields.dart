import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers.dart';

class ParkingNotesReminderFields extends StatelessWidget {
  const ParkingNotesReminderFields({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParkingDraftProvider>();
    final draft = provider.draft;
    if (draft == null) {
      return const Text('Draft parkir tidak tersedia. Mulai ulang form.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          key: ValueKey((draft, 'notes')),
          initialValue: draft.notes,
          decoration: const InputDecoration(
            labelText: 'Catatan (opsional)',
            hintText: 'Contoh: dekat pintu masuk',
          ),
          maxLines: 3,
          onChanged: (value) => provider.edit(
            (draft) => draft.notes = value.trim().isEmpty ? null : value,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: ValueKey((draft, 'reminder')),
          initialValue: draft.reminderMinutes?.toString(),
          keyboardType: TextInputType.number,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: const InputDecoration(
            labelText: 'Pengingat (menit, opsional)',
            hintText: 'Contoh: 60',
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty || _positiveMinutes(text) != null) return null;
            return 'Isi durasi pengingat dengan menit positif.';
          },
          onChanged: (value) {
            final text = value.trim();
            if (text.isEmpty) {
              provider.edit((draft) => draft.reminderMinutes = null);
            } else {
              final minutes = _positiveMinutes(text);
              if (minutes != null) {
                provider.edit((draft) => draft.reminderMinutes = minutes);
              }
            }
          },
        ),
      ],
    );
  }
}

int? _positiveMinutes(String value) {
  if (!RegExp(r'^[0-9]+$').hasMatch(value)) return null;
  final minutes = int.tryParse(value);
  return minutes != null && minutes > 0 ? minutes : null;
}
