import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/modules.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/common.dart';
import '../../../routes/app_routes.dart';
import '../../../routes/uas_routes.dart';
import '../auth_provider.dart';
import 'auth_page.dart';

class AccountApp extends StatefulWidget {
  const AccountApp({super.key, this.homeBuilder});

  final WidgetBuilder? homeBuilder;

  @override
  State<AccountApp> createState() => _AccountAppState();
}

class _AccountAppState extends State<AccountApp> {
  bool _restoring = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _restore();
    });
  }

  Future<void> _restore() async {
    final auth = context.read<Authentication>();
    final scheduler = context.read<ReminderScheduler?>();

    if (auth is AuthProvider) {
      auth.cancelReminders = scheduler?.cancelForLogout;
    }

    setState(() {
      _restoring = true;
      _error = null;
    });

    try {
      await auth.restore();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is ApiError ? e.message : 'Pemulihan sesi gagal.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _restoring = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<Authentication>().currentUser;

    if (_restoring || _error != null) {
      return MaterialApp(
        theme: sparkTheme,
        home: Scaffold(
          body: Center(
            child: StatusPanel(
              message: _error ?? 'Memulihkan sesi…',
              loading: _restoring,
              onRetry: _restore,
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      key: ValueKey(user?.id),
      theme: sparkTheme,
      title: 'Spark – Spot My Park',
      debugShowCheckedModeBanner: false,
      home: user == null
          ? const AuthPage()
          : (widget.homeBuilder?.call(context) ?? const AccountHome()),
      routes: user == null
          ? const {}
          : {
              ...uasRoutes,
              AppRoutes.home: (context) =>
                  widget.homeBuilder?.call(context) ?? const AccountHome(),
            },
    );
  }
}

class AccountHome extends StatelessWidget {
  const AccountHome({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<Authentication>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SPARK · Akun'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                await auth.logout();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Halo, ${user?.name ?? ''}!',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(user?.email ?? ''),
          const SizedBox(height: 20),
          const Text(
            'Modul akun siap diuji. '
            'Home parkir diintegrasikan oleh tim.',
          ),
        ],
      ),
    );
  }
}
