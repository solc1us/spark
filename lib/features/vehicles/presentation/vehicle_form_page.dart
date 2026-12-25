import '../../../core/widgets/module_placeholder.dart';

class VehicleFormPage extends ModulePlaceholder {
  const VehicleFormPage({super.key, this.vehicleId})
    : super(
        title: 'Form kendaraan',
        owner: 'Petra',
        argumentSummary: vehicleId == null
            ? 'Tambah kendaraan'
            : 'Edit: $vehicleId',
      );

  final String? vehicleId;
}
