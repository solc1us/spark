import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/models/modules.dart';
import '../../core/network/api_client.dart';
import '../../core/network/session_lifecycle.dart';
import 'auth_provider.dart';

final accountProviders = <SingleChildWidget>[
  ListenableProvider<Authentication>(
    create: (context) => AuthProvider(
      context.read<ApiClient>(),
      context.read<SessionLifecycle>(),
    ),
    dispose: (_, auth) => (auth as AuthProvider).dispose(),
  ),
];
