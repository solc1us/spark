import '../../../core/widgets/module_placeholder.dart';

class UasParkingDetailPage extends ModulePlaceholder {
  const UasParkingDetailPage({super.key, required this.sessionId})
    : super(
        title: 'Detail parkir',
        owner: 'Dhaifullah',
        argumentSummary: 'Sesi: $sessionId',
      );

  final String sessionId;
}
