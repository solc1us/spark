import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contracts.dart';
import '../../../core/providers.dart';
import '../data/catalog_client.dart';
import 'parking_form_status.dart';

class ParkingCityField extends StatefulWidget {
  const ParkingCityField({super.key});

  @override
  State<ParkingCityField> createState() => _ParkingCityFieldState();
}

class _ParkingCityFieldState extends State<ParkingCityField> {
  ParkingDraft? _requestedDraft;
  Future<List<City>>? _cities;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final draft = context.watch<ParkingDraftProvider>().draft;
    if (!identical(draft, _requestedDraft)) {
      _requestedDraft = draft;
      _cities = draft == null
          ? null
          : context.read<CatalogClient>().getCities();
    }
  }

  void _retry() {
    setState(() {
      _cities = context.read<CatalogClient>().getCities();
    });
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<ParkingDraftProvider>().draft;
    if (draft == null) {
      return const Text('Draft parkir tidak tersedia. Mulai ulang form.');
    }

    return FutureBuilder<List<City>>(
      future: _cities,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const ParkingFormStatus(
            message: 'Tunggu daftar kota selesai dimuat.',
            child: CircularProgressIndicator(),
          );
        }
        if (snapshot.hasError) {
          return ParkingFormStatus(
            message: 'Muat ulang kota sebelum melanjutkan.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gagal memuat kota: ${snapshot.error}'),
                TextButton(onPressed: _retry, child: const Text('Coba lagi')),
              ],
            ),
          );
        }
        final cities = snapshot.requireData;
        if (cities.isEmpty) {
          return const ParkingFormStatus(
            message: 'Kota wajib dipilih.',
            child: Text('Belum ada kota tersedia.'),
          );
        }

        final selectedId = cities.any((city) => city.id == draft.cityId)
            ? draft.cityId
            : null;
        return DropdownButtonFormField<String>(
          key: ValueKey('city-$selectedId'),
          initialValue: selectedId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Kota',
            errorText: draft.cityId != null && selectedId == null
                ? 'Kota tidak tersedia. Pilih kota lain.'
                : null,
          ),
          validator: (value) => value == null ? 'Pilih kota.' : null,
          items: [
            for (final city in cities)
              DropdownMenuItem(value: city.id, child: Text(city.name)),
          ],
          onChanged: (id) {
            if (id != null && id != draft.cityId) {
              context.read<ParkingDraftProvider>().edit((draft) {
                draft.cityId = id;
                draft.placeId = null;
              });
            }
          },
        );
      },
    );
  }
}
