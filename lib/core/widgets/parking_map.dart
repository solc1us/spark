import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_dragmarker/flutter_map_dragmarker.dart';
import 'package:latlong2/latlong.dart';

class ParkingMap extends StatelessWidget {
  const ParkingMap({
    super.key,
    required this.parking,
    this.user,
    this.onChanged,
  });
  final LatLng parking;
  final LatLng? user;
  // A read-only view has no onChanged callback.
  final ValueChanged<LatLng>? onChanged;
  @override
  Widget build(BuildContext context) {
    const icon = Icon(
      Icons.location_on,
      color: Colors.red,
      size: 42,
      semanticLabel: 'Lokasi parkir',
    );
    return FlutterMap(
      options: MapOptions(
        initialCenter: parking,
        initialZoom: 17,
        maxZoom: 19,
        onTap: onChanged == null ? null : (_, point) => onChanged!(point),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.spark',
        ),
        MarkerLayer(
          markers: [
            if (onChanged == null)
              Marker(
                point: parking,
                width: 44,
                height: 44,
                alignment: Alignment.topCenter,
                child: icon,
              ),
            if (user != null)
              Marker(
                point: user!,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                  semanticLabel: 'Posisi pengguna',
                ),
              ),
          ],
        ),
        if (onChanged != null)
          DragMarkers(
            markers: [
              DragMarker(
                point: parking,
                size: const Size(44, 44),
                alignment: Alignment.topCenter,
                builder: (_, point, dragging) => icon,
                onDragEnd: (_, point) => onChanged!(point),
              ),
            ],
          ),
        const SimpleAttributionWidget(
          source: Text(
            'OpenStreetMap contributors\nopenstreetmap.org/copyright',
            style: TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }
}
