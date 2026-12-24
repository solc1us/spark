import 'package:flutter/material.dart';

import 'common.dart';

class ModulePlaceholder extends StatelessWidget {
  const ModulePlaceholder({
    super.key,
    required this.title,
    required this.owner,
  });
  final String title, owner;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: StatusPanel(
        message: 'Modul $title belum terhubung.\nPenanggung jawab • $owner',
      ),
    ),
  );
}
