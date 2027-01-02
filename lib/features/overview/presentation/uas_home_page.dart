import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/modules.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/common.dart';
import '../../../routes/app_routes.dart';
import '../../history/presentation/uas_history_page.dart';
import 'session_item.dart';

class UasHomePage extends StatefulWidget {
  const UasHomePage({
    super.key,
    this.userName,
    this.calculateCost,
    this.onAddParking,
    this.onLogout,
    this.clock,
  });

  final String? userName;
  final CalculateCost? calculateCost;
  final Future<void> Function()? onAddParking;
  final VoidCallback? onLogout;
  final DateTime Function()? clock;

  @override
  State<UasHomePage> createState() => _UasHomePageState();
}

class _UasHomePageState extends State<UasHomePage> {
  static const _orange = Color(0xFFEA580C);

  bool _loading = false;
  String? _error;
  int _loadId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final id = ++_loadId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<ParkingOverview>().refreshActive();
    } on ApiError catch (e) {
      if (mounted && id == _loadId) setState(() => _error = e.message);
    } catch (_) {
      if (mounted && id == _loadId) {
        setState(() => _error = 'Gagal memuat sesi aktif. Silakan coba lagi.');
      }
    } finally {
      if (mounted && id == _loadId) setState(() => _loading = false);
    }
  }

  Future<void> _openHistory() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => UasHistoryPage(
          calculateCost: widget.calculateCost,
          onAddParking: widget.onAddParking,
          clock: widget.clock,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _openDetail(String sessionId) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.uasParkingDetail,
      arguments: sessionId,
    );
    if (mounted) await _load();
  }

  Future<void> _addParking() async {
    final onAdd = widget.onAddParking;
    if (onAdd == null) return;
    await onAdd();
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<ParkingOverview>().activeSessions;
    final name = widget.userName?.trim();
    final greeting = (name == null || name.isEmpty) ? 'Pengguna Spark' : name;
    final now = widget.clock?.call();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SPARK',
          style: TextStyle(
            color: _orange,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _openHistory,
            tooltip: 'Riwayat Parkir',
            icon: const Icon(Icons.history),
          ),
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
          if (widget.onLogout != null)
            IconButton(
              onPressed: widget.onLogout,
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _banner(greeting),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Parkir Aktif',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${sessions.length} Sesi',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading && sessions.isEmpty)
                const StatusPanel(
                  message: 'Memuat sesi parkir aktif…',
                  loading: true,
                )
              else if (_error != null) ...[
                StatusPanel(message: _error!, onRetry: _load),
                if (sessions.isNotEmpty) const SizedBox(height: 8),
              ] else if (_loading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: LinearProgressIndicator(),
                ),
              if (sessions.isNotEmpty)
                for (final session in sessions)
                  SessionItem(
                    session: session,
                    calculateCost: widget.calculateCost,
                    now: now,
                    onTap: () => _openDetail(session.id),
                  )
              else if (!_loading && _error == null)
                _emptyState(),
            ],
          ),
        ),
      ),
      floatingActionButton: widget.onAddParking == null
          ? null
          : FloatingActionButton(
              onPressed: _addParking,
              backgroundColor: _orange,
              foregroundColor: Colors.white,
              tooltip: 'Tambah Parkir Baru',
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _banner(String name) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _orange,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.directions_car_filled, size: 36, color: Colors.white),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $name!',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Simpan foto, koordinat GPS, kota, dan kode area parkirmu dalam satu catatan.',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _emptyState() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.local_parking_rounded, size: 56, color: Colors.grey),
        const SizedBox(height: 12),
        const Text(
          'Belum Ada Parkir Aktif',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Kamu sedang tidak memiliki sesi parkir yang aktif. Tambahkan lokasi parkir baru atau lihat riwayat parkir sebelumnya.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (widget.onAddParking != null) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _addParking,
              style: FilledButton.styleFrom(backgroundColor: _orange),
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Tambah Parkir Baru'),
            ),
          ),
          const SizedBox(height: 8),
        ],
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _openHistory,
            icon: const Icon(Icons.history),
            label: const Text('Lihat Riwayat Parkir'),
          ),
        ),
      ],
    ),
  );
}
