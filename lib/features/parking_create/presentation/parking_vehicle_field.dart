import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/modules.dart';
import '../../../core/network/api_client.dart';
import '../../../core/providers.dart';
import 'parking_form_status.dart';

class ParkingVehicleField extends StatefulWidget {
  const ParkingVehicleField({super.key});

  @override
  State<ParkingVehicleField> createState() => _ParkingVehicleFieldState();
}

class _ParkingVehicleFieldState extends State<ParkingVehicleField> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadVehicles();
    });
  }

  Future<void> _loadVehicles() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<VehicleAccess>().loadVehicles();
    } on ApiError catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
      return;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<ParkingDraftProvider>().draft;
    final vehicles = context
        .watch<VehicleAccess>()
        .vehicles
        .where((vehicle) => vehicle.archivedAt == null)
        .toList();

    if (draft == null) {
      return const Text('Draft parkir tidak tersedia. Mulai ulang form.');
    }
    if (_loading) {
      return const ParkingFormStatus(
        message: 'Tunggu daftar kendaraan selesai dimuat.',
        child: CircularProgressIndicator(),
      );
    }
    if (_error != null) {
      return ParkingFormStatus(
        message: 'Muat ulang kendaraan sebelum melanjutkan.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gagal memuat kendaraan: $_error'),
            TextButton(
              onPressed: _loadVehicles,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    if (vehicles.isEmpty) {
      return const ParkingFormStatus(
        message: 'Kendaraan wajib dipilih.',
        child: Text('Belum ada kendaraan. Tambahkan kendaraan dahulu.'),
      );
    }

    final selectedId = vehicles.any((vehicle) => vehicle.id == draft.vehicleId)
        ? draft.vehicleId
        : null;
    return DropdownButtonFormField<String>(
      key: ValueKey(selectedId),
      initialValue: selectedId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Kendaraan',
        errorText: draft.vehicleId != null && selectedId == null
            ? 'Kendaraan tidak tersedia. Pilih kendaraan lain.'
            : null,
      ),
      validator: (value) => value == null ? 'Pilih kendaraan.' : null,
      items: [
        for (final vehicle in vehicles)
          DropdownMenuItem(
            value: vehicle.id,
            child: Text('${vehicle.name} (${vehicle.plate})'),
          ),
      ],
      onChanged: (id) {
        if (id != null) {
          context.read<ParkingDraftProvider>().edit(
            (draft) => draft.vehicleId = id,
          );
        }
      },
    );
  }
}
