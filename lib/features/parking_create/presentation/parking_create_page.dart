import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contracts.dart';
import '../../../core/providers.dart';
import '../../../routes/app_routes.dart';
import 'parking_area_fields.dart';
import 'parking_city_field.dart';
import 'parking_mode_category_fields.dart';
import 'parking_notes_reminder_fields.dart';
import 'parking_place_field.dart';
import 'parking_tariff_fields.dart';
import 'parking_vehicle_field.dart';

class ParkingCreatePage extends StatefulWidget {
  const ParkingCreatePage({super.key});

  @override
  State<ParkingCreatePage> createState() => _ParkingCreatePageState();
}

class _ParkingCreatePageState extends State<ParkingCreatePage> {
  final _formKey = GlobalKey<FormState>();
  late final ParkingDraftProvider _provider;
  ParkingDraft? _draft;
  bool _starting = true;

  @override
  void initState() {
    super.initState();
    _provider = context.read<ParkingDraftProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.start();
      setState(() {
        _draft = _provider.draft;
        _starting = false;
      });
    });
  }

  void _continue() {
    if (_draft == null || !identical(_provider.draft, _draft)) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Periksa kembali data parkir.')),
      );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.uasCapturePhoto,
      arguments: _provider,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ParkingDraftProvider>().draft;
    final active = _draft != null && identical(current, _draft);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && _draft != null && identical(_provider.draft, _draft)) {
          _provider.clear();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Tambah Parkir')),
        body: _starting
            ? const Center(child: CircularProgressIndicator())
            : !active
            ? const Center(
                child: Text('Draft parkir tidak tersedia. Mulai ulang form.'),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ParkingVehicleField(),
                      const SizedBox(height: 16),
                      const ParkingCityField(),
                      const SizedBox(height: 16),
                      const ParkingModeCategoryFields(),
                      const SizedBox(height: 16),
                      const ParkingPlaceField(),
                      const SizedBox(height: 16),
                      const ParkingAreaFields(),
                      const SizedBox(height: 16),
                      const ParkingNotesReminderFields(),
                      const SizedBox(height: 16),
                      const ParkingTariffFields(),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _continue,
                        child: const Text('Lanjut ke foto'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
