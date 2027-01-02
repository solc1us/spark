import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/models/contracts.dart';
import '../../../core/network/api_client.dart';

const _maxPhotoBytes = 10 * 1024 * 1024;
const _maxPayloadBytes = 128 * 1024;
const _maxAmount = 2147483647;

Future<FormData> buildParkingCreateForm(ParkingDraft draft) async {
  final payload = draft.toPayload();
  final vehiclePath = draft.vehiclePhotoPath;
  final landmarkPath = draft.landmarkPhotoPath;
  _validateDraft(draft);
  final json = jsonEncode(payload);
  if (utf8.encode(json).length > _maxPayloadBytes) {
    throw const ApiError('INVALID_INPUT', 'Data parkir terlalu besar.');
  }
  final vehiclePhoto = await _photo(vehiclePath!, 'kendaraan');
  final landmarkPhoto = landmarkPath == null
      ? null
      : await _photo(landmarkPath, 'patokan');
  final form = FormData.fromMap({
    'payload': json,
    'vehiclePhoto': vehiclePhoto,
  });
  if (landmarkPhoto != null) {
    form.files.add(MapEntry('landmarkPhoto', landmarkPhoto));
  }
  return form;
}

void _validateDraft(ParkingDraft draft) {
  bool filled(String? value) => value != null && value.trim().isNotEmpty;
  bool amount(int? value) => value != null && value >= 0 && value <= _maxAmount;
  bool coordinate(double? value, double limit) =>
      value != null && value.isFinite && value.abs() <= limit;

  final tariff = draft.tariff;
  final validTariff = switch (tariff.type) {
    'free' => true,
    'flat' => amount(tariff.flatFee),
    'hourly' =>
      amount(tariff.firstHour) &&
          amount(tariff.nextHour) &&
          (tariff.maxPerSession == null || amount(tariff.maxPerSession)),
    _ => false,
  };
  final validPlace = switch (draft.mode) {
    'free' => draft.category == null && draft.placeId == null,
    'structured' => switch (draft.category) {
      'mall' => filled(draft.placeId),
      'event' || 'other' => draft.placeId == null && filled(draft.placeName),
      _ => false,
    },
    _ => false,
  };
  if (!filled(draft.vehicleId) ||
      !filled(draft.cityId) ||
      !filled(draft.vehiclePhotoPath) ||
      (draft.landmarkPhotoPath != null && !filled(draft.landmarkPhotoPath)) ||
      !validPlace ||
      !['indoor', 'outdoor'].contains(draft.environment) ||
      !['gps', 'manual'].contains(draft.locationSource) ||
      !coordinate(draft.latitude, 90) ||
      !coordinate(draft.longitude, 180) ||
      !validTariff ||
      (draft.reminderMinutes != null &&
          (draft.reminderMinutes! <= 0 ||
              draft.reminderMinutes! >
                  (8640000000000000 -
                          DateTime.now().toUtc().millisecondsSinceEpoch) ~/
                      60000))) {
    throw const ApiError(
      'INVALID_INPUT',
      'Periksa kembali data parkir, lokasi, dan foto.',
    );
  }
}

Future<MultipartFile> _photo(String path, String label) async {
  final bytes = BytesBuilder(copy: false);
  try {
    await for (final chunk in File(path).openRead()) {
      if (bytes.length + chunk.length > _maxPhotoBytes) {
        throw ApiError('PHOTO_TOO_LARGE', 'Foto $label melebihi 10 MiB.');
      }
      bytes.add(chunk);
    }
  } on FileSystemException {
    throw ApiError('PHOTO_UNREADABLE', 'Foto $label tidak dapat dibaca.');
  }

  final data = bytes.takeBytes();
  final String type;
  if (data.length >= 3 &&
      data[0] == 0xff &&
      data[1] == 0xd8 &&
      data[2] == 0xff) {
    type = 'jpeg';
  } else if (data.length >= 8 &&
      const [
        0x89,
        0x50,
        0x4e,
        0x47,
        0x0d,
        0x0a,
        0x1a,
        0x0a,
      ].asMap().entries.every((entry) => data[entry.key] == entry.value)) {
    type = 'png';
  } else if (data.length >= 12 &&
      ascii.decode(data.sublist(0, 4), allowInvalid: true) == 'RIFF' &&
      ascii.decode(data.sublist(8, 12), allowInvalid: true) == 'WEBP') {
    type = 'webp';
  } else {
    throw ApiError('INVALID_PHOTO', 'Foto $label harus JPEG, PNG, atau WebP.');
  }
  return MultipartFile.fromBytes(
    data,
    filename: '$label.$type',
    contentType: DioMediaType('image', type),
  );
}
