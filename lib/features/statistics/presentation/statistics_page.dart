import 'package:flutter/material.dart';

import '../../../core/models/contracts.dart';
import '../../../core/widgets/module_placeholder.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key, required this.filters});
  final HistoryFilters filters;

  @override
  Widget build(BuildContext context) => ModulePlaceholder(
    title: 'Statistik',
    owner: 'Ariz',
    argumentSummary: 'Filter: ${filters.toQuery(statistics: true)}',
  );
}
