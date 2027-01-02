import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contracts.dart';
import '../../../core/models/modules.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/common.dart';
import '../../../routes/app_routes.dart';
import '../../overview/presentation/session_item.dart';

class UasHistoryPage extends StatefulWidget {
  const UasHistoryPage({
    super.key,
    this.initialFilters = const HistoryFilters(),
    this.calculateCost,
    this.onAddParking,
    this.clock,
  });

  final HistoryFilters initialFilters;
  final CalculateCost? calculateCost;
  final Future<void> Function()? onAddParking;
  final DateTime Function()? clock;

  @override
  State<UasHistoryPage> createState() => _UasHistoryPageState();
}

class _UasHistoryPageState extends State<UasHistoryPage> {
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
      await context.read<ParkingOverview>().loadHistory(widget.initialFilters);
    } on ApiError catch (e) {
      if (mounted && id == _loadId) setState(() => _error = e.message);
    } catch (_) {
      if (mounted && id == _loadId) {
        setState(
          () => _error = 'Gagal memuat riwayat parkir. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted && id == _loadId) setState(() => _loading = false);
    }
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
    final history = context.watch<ParkingOverview>().parkingHistory;
    final now = widget.clock?.call();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Parkir',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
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
              _banner(),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Riwayat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${history.length} Sesi',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading && history.isEmpty)
                const StatusPanel(
                  message: 'Memuat riwayat parkir…',
                  loading: true,
                )
              else if (_error != null) ...[
                StatusPanel(message: _error!, onRetry: _load),
                if (history.isNotEmpty) const SizedBox(height: 8),
              ] else if (_loading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: LinearProgressIndicator(),
                ),
              if (history.isNotEmpty)
                for (final session in history)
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
    );
  }

  Widget _banner() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _orange,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Row(
      children: [
        Icon(Icons.history_rounded, size: 36, color: Colors.white),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Catatan Riwayat Parkir',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Daftar seluruh sesi parkir yang telah selesai beserta detail lokasinya.',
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
        const Icon(Icons.history_toggle_off, size: 56, color: Colors.grey),
        const SizedBox(height: 12),
        const Text(
          'Belum Ada Riwayat Parkir',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Riwayat sesi parkirmu masih kosong. Mulai catat lokasi parkir dari halaman utama.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        if (widget.onAddParking != null) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _addParking,
              style: FilledButton.styleFrom(backgroundColor: Colors.black),
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Tambah Parkir Baru'),
            ),
          ),
        ],
      ],
    ),
  );
}
