import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/models/modules.dart';
import '../../core/network/api_client.dart';
import '../../core/network/session_lifecycle.dart';
import 'data/overview_repository.dart';
import 'overview_provider.dart';

final overviewProviders = <SingleChildWidget>[
  ListenableProvider<ParkingOverview>(
    create: (context) => ParkingOverviewProvider(
      OverviewRepository(context.read<ApiClient>()),
      context.read<SessionLifecycle>(),
    ),
    dispose: (_, overview) {
      if (overview is ParkingOverviewProvider) overview.dispose();
    },
  ),
];
