import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/auth/providers.dart';
import '../features/parking_create/providers.dart';
import '../features/capture/providers.dart';
import '../features/parking_detail/providers.dart';
import '../features/overview/providers.dart';
import '../state/app_state.dart';
import 'network/api_client.dart';
import 'network/session_lifecycle.dart';
import 'models/contracts.dart';
import 'models/modules.dart';

class ParkingDraftProvider extends ChangeNotifier {
  ParkingDraftProvider([this._session]) {
    _session?.addListener(clear);
  }

  final SessionLifecycle? _session;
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

  // Form/capture/confirmation keep this instance on Back; cancel the whole
  // flow explicitly with clear(). A failed request leaves the draft intact.
  Future<ParkingSession> submit(ParkingCreator creator) async {
    final submitted = _draft;
    if (submitted == null) throw StateError('Mulai draft terlebih dahulu.');
    final session = await creator.createSession(submitted);
    if (identical(_draft, submitted)) clear();
    return session;
  }

  void clear() {
    if (_draft == null) return;
    _draft = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _session?.removeListener(clear);
    _draft = null;
    super.dispose();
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
      ChangeNotifierProvider(
        create: (context) => SessionLifecycle(context.read<TokenStore>()),
      ),
      Provider<ApiClient>(
        create: (context) => ApiClient(
          context.read<TokenStore>(),
          session: context.read<SessionLifecycle>(),
        ),
        dispose: (_, client) => client.close(),
      ),
      ChangeNotifierProvider(
        create: (context) =>
            ParkingDraftProvider(context.read<SessionLifecycle>()),
      ),
      ...accountProviders,
      ...tariffProviders,
      ...detailProviders,
      ...overviewProviders,
      ...creationProviders,
      ...captureProviders,
    ],
    child: child,
  );
}
