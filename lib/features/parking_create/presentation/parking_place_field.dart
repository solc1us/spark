import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contracts.dart';
import '../../../core/providers.dart';
import '../data/catalog_client.dart';
import 'parking_form_status.dart';

class ParkingPlaceField extends StatefulWidget {
  const ParkingPlaceField({super.key});

  @override
  State<ParkingPlaceField> createState() => _ParkingPlaceFieldState();
}

class _ParkingPlaceFieldState extends State<ParkingPlaceField> {
  ParkingDraft? _requestedDraft;
  String? _requestedCity;
  Future<List<Mall>>? _malls;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final draft = context.watch<ParkingDraftProvider>().draft;
    final city = draft?.mode == 'structured' && draft?.category == 'mall'
        ? draft?.cityId
        : null;
    final validCity = city != null && city.trim().isNotEmpty ? city : null;
    if (!identical(draft, _requestedDraft) || validCity != _requestedCity) {
      _requestedDraft = draft;
      _requestedCity = validCity;
      _malls = validCity == null
          ? null
          : context.read<CatalogClient>().getMalls(validCity);
    }
  }

  void _retry() {
    final city = _requestedCity;
    if (city != null) {
      setState(() {
        _malls = context.read<CatalogClient>().getMalls(city);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParkingDraftProvider>();
    final draft = provider.draft;
    if (draft == null) {
      return const Text('Draft parkir tidak tersedia. Mulai ulang form.');
    }

    if (draft.mode == 'free' ||
        (draft.mode == 'structured' &&
            (draft.category == 'event' || draft.category == 'other'))) {
      final required = draft.mode == 'structured';
      return TextFormField(
        key: ValueKey((draft, draft.mode, draft.category)),
        initialValue: draft.placeName,
        decoration: InputDecoration(
          labelText: 'Nama tempat',
          helperText: required ? 'Wajib diisi' : 'Opsional',
        ),
        validator: (value) => required && (value?.trim().isEmpty ?? true)
            ? 'Isi nama tempat.'
            : null,
        onChanged: (value) => provider.edit((draft) => draft.placeName = value),
      );
    }

    if (draft.mode != 'structured' || draft.category != 'mall') {
      return const SizedBox.shrink();
    }
    if (_requestedCity == null) {
      return const ParkingFormStatus(
        message: 'Kota dan mall wajib dipilih.',
        child: Text('Pilih kota terlebih dahulu.'),
      );
    }

    return FutureBuilder<List<Mall>>(
      future: _malls,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const ParkingFormStatus(
            message: 'Tunggu daftar mall selesai dimuat.',
            child: CircularProgressIndicator(),
          );
        }
        if (snapshot.hasError) {
          return ParkingFormStatus(
            message: 'Muat ulang mall sebelum melanjutkan.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gagal memuat mall: ${snapshot.error}'),
                TextButton(onPressed: _retry, child: const Text('Coba lagi')),
              ],
            ),
          );
        }
        final malls = snapshot.requireData;
        if (malls.isEmpty) {
          return const ParkingFormStatus(
            message: 'Mall wajib dipilih.',
            child: Text('Tidak ada mall di kota ini.'),
          );
        }

        final selectedId = malls.any((mall) => mall.id == draft.placeId)
            ? draft.placeId
            : null;
        return DropdownButtonFormField<String>(
          key: ValueKey(('mall', _requestedCity, selectedId)),
          initialValue: selectedId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Mall',
            errorText: draft.placeId != null && selectedId == null
                ? 'Mall tidak tersedia. Pilih mall lain.'
                : null,
          ),
          validator: (value) => value == null ? 'Pilih mall.' : null,
          items: [
            for (final mall in malls)
              DropdownMenuItem(value: mall.id, child: Text(mall.name)),
          ],
          onChanged: (id) {
            if (id != null && id != draft.placeId) {
              provider.edit((draft) => draft.placeId = id);
            }
          },
        );
      },
    );
  }
}
