import '../../../core/widgets/module_placeholder.dart';

class FindVehiclePage extends ModulePlaceholder {
  const FindVehiclePage({super.key, required this.sessionId})
    : super(
        title: 'Temukan kendaraan',
        owner: 'Jeremy',
        argumentSummary: 'Sesi: $sessionId',
      );

  final String sessionId;
}
