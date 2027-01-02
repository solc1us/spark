import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/models/modules.dart';
import '../../core/network/api_client.dart';
import '../../core/network/session_lifecycle.dart';
import 'data/catalog_client.dart';
import 'domain/calculate_cost.dart';

// Pure tariff calculator is upstream of detail and overview.
final tariffProviders = <SingleChildWidget>[
  Provider<CalculateCost>.value(value: calculateCost),
];

// Meizar: register catalog and creation providers here.
final creationProviders = <SingleChildWidget>[
  Provider<CatalogClient>(
    create: (context) => CatalogClient(
      context.read<ApiClient>(),
      context.read<SessionLifecycle>(),
    ),
  ),
];
