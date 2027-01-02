import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers.dart';

class ParkingModeCategoryFields extends StatelessWidget {
  const ParkingModeCategoryFields({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParkingDraftProvider>();
    final draft = provider.draft;
    if (draft == null) {
      return const Text('Draft parkir tidak tersedia. Mulai ulang form.');
    }

    const modes = ['structured', 'free'];
    const categories = ['mall', 'event', 'other'];
    final mode = modes.contains(draft.mode) ? draft.mode : null;
    final category = categories.contains(draft.category)
        ? draft.category
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('mode-$mode'),
          initialValue: mode,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Metode pencatatan',
            errorText: draft.mode != null && mode == null
                ? 'Metode tidak tersedia. Pilih metode lain.'
                : null,
          ),
          items: const [
            DropdownMenuItem(value: 'structured', child: Text('Terstruktur')),
            DropdownMenuItem(value: 'free', child: Text('Bebas')),
          ],
          validator: (value) =>
              value == null ? 'Pilih metode pencatatan.' : null,
          onChanged: (value) {
            if (value != null && value != draft.mode) {
              provider.edit((draft) {
                draft.mode = value;
                draft.category = null;
                draft.placeId = null;
                draft.placeName = null;
              });
            }
          },
        ),
        if (mode == 'structured') ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey('category-$category'),
            initialValue: category,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Kategori tempat',
              errorText: draft.category != null && category == null
                  ? 'Kategori tidak tersedia. Pilih kategori lain.'
                  : null,
            ),
            items: const [
              DropdownMenuItem(value: 'mall', child: Text('Mall')),
              DropdownMenuItem(value: 'event', child: Text('Event')),
              DropdownMenuItem(value: 'other', child: Text('Lainnya')),
            ],
            validator: (value) =>
                value == null ? 'Pilih kategori tempat.' : null,
            onChanged: (value) {
              if (value != null && value != draft.category) {
                provider.edit((draft) {
                  draft.category = value;
                  draft.placeId = null;
                  draft.placeName = null;
                });
              }
            },
          ),
        ],
      ],
    );
  }
}
