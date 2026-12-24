import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/auth/providers.dart';
import '../features/parking_create/providers.dart';
import '../features/capture/providers.dart';
import '../features/parking_detail/providers.dart';
import '../features/overview/providers.dart';
import '../state/app_state.dart';
import 'network/api_client.dart';
import 'models/contracts.dart';

class ParkingDraftProvider extends ChangeNotifier {
  ParkingDraft? _draft;
  ParkingDraft? get draft => _draft;
  void start() {
    _draft = ParkingDraft();
    notifyListeners();
  }

  void edit(void Function(ParkingDraft) change) {
    final current = _draft;
    if (current == null) throw StateError('Mulai draft terlebih dahulu.');
    change(current);
    notifyListeners();
  }

  void clear() {
    _draft = null;
    notifyListeners();
  }
}

// The existing AppState is retained for the eight UTS routes only.
class SparkProviders extends StatelessWidget {
  const SparkProviders({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AppState()),
      Provider<TokenStore>(create: (_) => SecureTokenStore()),
      Provider<ApiClient>(
        create: (context) => ApiClient(context.read<TokenStore>()),
        dispose: (_, client) => client.dio.close(force: true),
      ),
      ChangeNotifierProvider(create: (_) => ParkingDraftProvider()),
      ...accountProviders,
      ...detailProviders,
      ...overviewProviders,
      ...creationProviders,
      ...captureProviders,
    ],
    child: child,
  );
}
