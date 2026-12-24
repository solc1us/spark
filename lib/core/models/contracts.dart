// Kontrak UAS. Model lama di lib/models tetap dipakai oleh halaman UTS.
typedef Json = Map<String, dynamic>;

class User {
  const User(this.id, this.name, this.email);
  final String id, name, email;
  factory User.fromJson(Json j) => User(j['id'], j['name'], j['email']);
}

class Vehicle {
  Vehicle.fromJson(Json j)
    : id = j['id'],
      name = j['name'],
      type = j['type'],
      plate = j['plate'],
      color = j['color'],
      isPrimary = j['isPrimary'],
      archivedAt = _time(j['archivedAt']);
  final String id, name, type, plate, color;
  final bool isPrimary;
  final DateTime? archivedAt;
}

class City {
  City.fromJson(Json j)
    : id = j['id'],
      name = j['name'],
      latitude = (j['latitude'] as num).toDouble(),
      longitude = (j['longitude'] as num).toDouble();
  final String id, name;
  final double latitude, longitude;
}

class Mall extends City {
  Mall.fromJson(super.j)
    : cityId = j['cityId'],
      category = j['category'],
      super.fromJson();
  final String cityId, category;
}

DateTime? _time(String? value) =>
    value == null ? null : DateTime.parse(value).toUtc();

class Tariff {
  const Tariff.free()
    : type = 'free',
      flatFee = null,
      firstHour = null,
      nextHour = null,
      maxPerSession = null;
  const Tariff.flat(int fee)
    : type = 'flat',
      flatFee = fee,
      firstHour = null,
      nextHour = null,
      maxPerSession = null;
  const Tariff.hourly(int first, int next, {this.maxPerSession})
    : type = 'hourly',
      firstHour = first,
      nextHour = next,
      flatFee = null;
  final String type;
  final int? flatFee, firstHour, nextHour, maxPerSession;
  factory Tariff.fromJson(Json j) => switch (j['type']) {
    'free' => const Tariff.free(),
    'flat' => Tariff.flat(j['flatFee']),
    'hourly' => Tariff.hourly(
      j['firstHour'],
      j['nextHour'],
      maxPerSession: j['maxPerSession'],
    ),
    _ => throw const FormatException('Tarif tidak dikenali.'),
  };
  Json toJson() => {
    'type': type,
    if (flatFee != null) 'flatFee': flatFee,
    if (firstHour != null) 'firstHour': firstHour,
    if (nextHour != null) 'nextHour': nextHour,
    if (maxPerSession != null) 'maxPerSession': maxPerSession,
  };
}

class ParkingPhoto {
  ParkingPhoto.fromJson(Json j) : id = j['id'], kind = j['kind'];
  final String id, kind;
}

class ParkingSession {
  ParkingSession.fromJson(Json j)
    : id = j['id'],
      vehicleId = j['vehicleId'],
      vehicle = Vehicle.fromJson(j['vehicle']),
      cityId = j['cityId'],
      cityName = j['cityName'],
      mode = j['mode'],
      category = j['category'],
      placeId = j['placeId'],
      placeName = j['placeName'],
      environment = j['environment'],
      floor = j['floor'],
      zone = j['zone'],
      pillar = j['pillar'],
      notes = j['notes'],
      latitude = (j['latitude'] as num).toDouble(),
      longitude = (j['longitude'] as num).toDouble(),
      locationSource = j['locationSource'],
      photos = List.unmodifiable(
        (j['photos'] as List).cast<Json>().map(ParkingPhoto.fromJson),
      ),
      tariff = Tariff.fromJson(j['tariff']),
      status = j['status'],
      startedAt = DateTime.parse(j['startedAt']).toUtc(),
      completedAt = _time(j['completedAt']),
      reminderAt = _time(j['reminderAt']),
      finalEstimatedCost = j['finalEstimatedCost'];
  final String id,
      vehicleId,
      cityId,
      cityName,
      mode,
      environment,
      locationSource,
      status;
  final String? category, placeId, placeName, floor, zone, pillar, notes;
  final double latitude, longitude;
  final Vehicle vehicle;
  final Tariff tariff;
  final List<ParkingPhoto> photos;
  final DateTime startedAt;
  final DateTime? completedAt, reminderAt;
  final int? finalEstimatedCost;
}

class ParkingDraft {
  String? vehicleId,
      cityId,
      mode,
      category,
      placeId,
      placeName,
      environment,
      floor,
      zone,
      pillar,
      notes,
      locationSource,
      vehiclePhotoPath,
      landmarkPhotoPath;
  double? latitude, longitude;
  Tariff tariff = const Tariff.free();
  int? reminderMinutes;
  // Paths stay on the device. Submit actual files alongside this JSON.
  Json toPayload() => {
    'vehicleId': vehicleId,
    'cityId': cityId,
    'mode': mode,
    'category': category,
    'placeId': placeId,
    'placeName': placeName,
    'environment': environment,
    'floor': floor,
    'zone': zone,
    'pillar': pillar,
    'notes': notes,
    'latitude': latitude,
    'longitude': longitude,
    'locationSource': locationSource,
    'tariff': tariff.toJson(),
    'reminderMinutes': reminderMinutes,
  };
}

class HistoryFilters {
  const HistoryFilters({
    this.q,
    this.vehicleId,
    this.from,
    this.to,
    this.sort = 'date',
    this.order = 'desc',
  });
  final String? q, vehicleId;
  final String sort, order;
  final DateTime? from, to;
  // 'to' is exclusive. Use the next local midnight for an inclusive calendar day.
  Json toQuery({bool statistics = false}) => {
    if (q != null) 'q': q,
    if (vehicleId != null) 'vehicleId': vehicleId,
    if (from != null) 'from': from!.toUtc().toIso8601String(),
    if (to != null) 'to': to!.toUtc().toIso8601String(),
    if (!statistics) ...{'sort': sort, 'order': order, 'status': 'completed'},
  };
}

class ParkingSummary {
  ParkingSummary.fromJson(Json j)
    : count = j['count'],
      totalDurationSeconds = j['totalDurationSeconds'],
      averageDurationSeconds = j['averageDurationSeconds'],
      totalEstimatedCost = j['totalEstimatedCost'],
      favoritePlace = j['favoritePlace'];
  final int count,
      totalDurationSeconds,
      averageDurationSeconds,
      totalEstimatedCost;
  final String? favoritePlace;
}
