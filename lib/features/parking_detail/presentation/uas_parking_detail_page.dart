import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contracts.dart';
import '../../../core/models/modules.dart';
import '../../../core/network/api_client.dart';

class UasParkingDetailPage extends StatefulWidget {
  const UasParkingDetailPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<UasParkingDetailPage> createState() => _UasParkingDetailPageState();
}

class _UasParkingDetailPageState extends State<UasParkingDetailPage> {
  late Future<ParkingSession> _session;

  @override
  void initState() {
    super.initState();
    _session = context.read<ParkingDetail>().getSession(widget.sessionId);
  }

  void _reload() {
    setState(() {
      _session = context.read<ParkingDetail>().getSession(widget.sessionId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Parkir')),
      body: FutureBuilder<ParkingSession>(
        future: _session,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Detail parkir gagal dimuat.'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final session = snapshot.data;
          if (session == null) {
            return const Center(
              child: Text('Sesi parkir tidak ditemukan.'),
            );
          }

          return _buildDetails(context, session);
        },
      ),
    );
  }

  Widget _buildDetails(BuildContext context, ParkingSession session) {
    final placeName = session.placeName ?? session.cityName;
    final endTime = session.completedAt ?? DateTime.now();
    final duration = endTime.difference(session.startedAt);
    final int? cost = session.status == 'active'
        ? context.read<CalculateCost>()(session.tariff, duration)
        : session.finalEstimatedCost;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _photo(context, session),
        const SizedBox(height: 16),
        Text(
          placeName,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        _row('Kendaraan', session.vehicle.name),
        _row('Kota', session.cityName),
        if (session.category != null) _row('Kategori', session.category!),
        if (session.environment.isNotEmpty)
          _row('Area', session.environment),
        if (session.floor != null) _row('Lantai', session.floor!),
        if (session.zone != null) _row('Zona', session.zone!),
        if (session.pillar != null) _row('Pilar', session.pillar!),
        if (session.notes != null) _row('Catatan', session.notes!),
        _row('Waktu parkir', _formatDate(session.startedAt)),
        _row('Durasi', _formatDuration(duration)),
        if (session.completedAt != null)
          _row('Waktu selesai', _formatDate(session.completedAt!)),
        _row(
          'Koordinat',
          '${session.latitude}, ${session.longitude}',
        ),
        _row('Tarif', _formatTariff(session.tariff)),
        if (cost != null)
          _row(
            session.status == 'active' ? 'Estimasi biaya' : 'Biaya akhir',
            _formatMoney(cost),
          ),
        _row(
          'Pengingat',
          session.reminderAt == null
              ? 'Tidak ada'
              : _formatDate(session.reminderAt!),
        ),
        _row('Status', session.status),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(session.latitude, session.longitude),
              initialZoom: 16,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.spark',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(session.latitude, session.longitude),
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (session.status == 'active') ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _completeSession(session),
              child: const Text('Selesai Parkir'),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _completeSession(ParkingSession session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selesaikan parkir?'),
        content: const Text('Apakah kendaraan sudah ditemukan dan diambil?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final completed = await context
          .read<ParkingDetail>()
          .completeSession(session.id);

      if (!mounted) return;

      final reminderCancelled = await context
          .read<ReminderScheduler>()
          .cancelReminder(session.id);

      if (!mounted) return;

      setState(() => _session = Future.value(completed));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            reminderCancelled
                ? 'Parkir selesai.'
                : 'Parkir selesai, tetapi pengingat belum berhasil dibatalkan.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi parkir gagal diselesaikan.')),
      );
    }
  }

  Widget _photo(BuildContext context, ParkingSession session) {
    if (session.photos.isEmpty) return _photoPlaceholder();

    final api = context.read<ApiClient>();
    final photo = session.photos.first;
    return FutureBuilder<Uint8List>(
      future: api.request<Uint8List>('/photos/${photo.id}', bytes: true),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.memory(
              snapshot.data!,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return _photoPlaceholder();
      },
    );
  }

  Widget _photoPlaceholder() {
    return Container(
      height: 200,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text('Foto tidak tersedia.'),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    return '${duration.inHours} jam ${duration.inMinutes % 60} menit';
  }

  String _formatTariff(Tariff tariff) {
    if (tariff.type == 'free') return 'Gratis';
    if (tariff.type == 'flat') {
      return 'Tetap ${_formatMoney(tariff.flatFee ?? 0)}';
    }
    return '${_formatMoney(tariff.firstHour ?? 0)} jam pertama, '
        '${_formatMoney(tariff.nextHour ?? 0)} per jam berikutnya';
  }

  String _formatMoney(int amount) => 'Rp$amount';
}
