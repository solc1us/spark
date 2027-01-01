import 'package:provider/single_child_widget.dart';
import 'package:provider/provider.dart';

import '../../core/models/modules.dart';
import 'data/local_reminder_scheduler.dart';

// Dhaifullah: register the module's providers here so other branches can work independently.
final detailProviders = <SingleChildWidget>[
  Provider<ReminderScheduler>(create: (_) => LocalReminderScheduler()),
];
