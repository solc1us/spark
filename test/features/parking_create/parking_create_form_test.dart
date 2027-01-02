import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/network/api_client.dart';
import 'package:spark/features/parking_create/data/parking_create_form.dart';

void main() {
  const jpeg = [0xff, 0xd8, 0xff, 1, 2, 3];
  const png = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 1];
  const webp = [0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50];
  late Directory directory;
  late File vehicle;
  late File landmark;
  late ParkingDraft draft;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('spark-parking-test-');
    vehicle = File('${directory.path}${Platform.pathSeparator}car.jpg');
    landmark = File('${directory.path}${Platform.pathSeparator}landmark.png');
    await vehicle.writeAsBytes(jpeg);
    await landmark.writeAsBytes(png);
    draft = ParkingDraft()
      ..vehicleId = 'v2'
      ..cityId = 'c1'
      ..mode = 'structured'
      ..category = 'mall'
      ..placeId = 'm1'
      ..environment = 'indoor'
      ..latitude = -6.914744
      ..longitude = 107.60981
      ..locationSource = 'manual'
      ..tariff = const Tariff.hourly(5000, 4000, maxPerSession: 30000)
      ..reminderMinutes = 45
      ..vehiclePhotoPath = vehicle.path;
  });

  tearDown(() async => directory.delete(recursive: true));

  Matcher errorCode(String code) =>
      isA<ApiError>().having((error) => error.code, 'code', code);

  Future<List<int>> bytes(MultipartFile file) async =>
      file.finalize().fold<List<int>>([], (all, part) => all..addAll(part));

  test(
    'builds JSON and both photo files with the correct multipart names',
    () async {
      draft.landmarkPhotoPath = landmark.path;
      final form = await buildParkingCreateForm(draft);
      expect(form.fields.map((entry) => entry.key), ['payload']);
      final payload =
          jsonDecode(form.fields.single.value) as Map<String, dynamic>;
      expect(payload['vehicleId'], 'v2');
      expect(payload['placeId'], 'm1');
      expect(payload['tariff'], {
        'type': 'hourly',
        'firstHour': 5000,
        'nextHour': 4000,
        'maxPerSession': 30000,
      });
      expect(payload['reminderMinutes'], 45);
      expect(payload.containsKey('vehiclePhotoPath'), isFalse);
      expect(payload.containsKey('landmarkPhotoPath'), isFalse);
      expect(form.files.map((entry) => entry.key), [
        'vehiclePhoto',
        'landmarkPhoto',
      ]);
      expect(form.files[0].value.contentType.toString(), 'image/jpeg');
      expect(form.files[1].value.contentType.toString(), 'image/png');
      expect(await bytes(form.files[0].value), jpeg);
      expect(await bytes(form.files[1].value), png);
    },
  );

  test(
    'supports optional landmark and identifies WebP from contents',
    () async {
      await vehicle.writeAsBytes(webp);
      final form = await buildParkingCreateForm(draft);
      expect(form.files, hasLength(1));
      expect(form.files.single.value.contentType.toString(), 'image/webp');
      expect(await bytes(form.files.single.value), webp);
    },
  );

  test('accepts files and payload at the server size limits', () async {
    final largePhoto = Uint8List(10 * 1024 * 1024)
      ..setRange(0, jpeg.length, jpeg);
    await vehicle.writeAsBytes(largePhoto);
    draft.notes = '';
    final remaining =
        128 * 1024 - utf8.encode(jsonEncode(draft.toPayload())).length;
    draft.notes = 'x' * remaining;
    final form = await buildParkingCreateForm(draft);
    expect(utf8.encode(form.fields.single.value), hasLength(128 * 1024));
    expect(form.files.single.value.length, 10 * 1024 * 1024);
  });

  test('captures payload and paths before reading photos', () async {
    final future = buildParkingCreateForm(draft);
    draft.vehicleId = 'changed';
    draft.vehiclePhotoPath = 'missing';
    final form = await future;
    expect(jsonDecode(form.fields.single.value)['vehicleId'], 'v2');
    expect(await bytes(form.files.single.value), jpeg);
  });

  test(
    'rejects missing data, invalid place, coordinates, tariff, and reminder',
    () async {
      final cases = <void Function()>[
        () => draft.vehicleId = '',
        () => draft.placeId = null,
        () => draft.latitude = double.nan,
        () => draft.longitude = 180.1,
        () => draft.tariff = const Tariff.flat(-1),
        () => draft.reminderMinutes = 0,
        () => draft.reminderMinutes = 9007199254740991,
        () => draft.vehiclePhotoPath = null,
      ];
      for (final change in cases) {
        final previous = ParkingDraft()
          ..vehicleId = draft.vehicleId
          ..cityId = draft.cityId
          ..mode = draft.mode
          ..category = draft.category
          ..placeId = draft.placeId
          ..environment = draft.environment
          ..latitude = draft.latitude
          ..longitude = draft.longitude
          ..locationSource = draft.locationSource
          ..tariff = draft.tariff
          ..reminderMinutes = draft.reminderMinutes
          ..vehiclePhotoPath = draft.vehiclePhotoPath;
        change();
        await expectLater(
          buildParkingCreateForm(draft),
          throwsA(errorCode('INVALID_INPUT')),
        );
        draft = previous;
      }
    },
  );

  test('rejects missing, invalid and oversized photos', () async {
    draft.vehiclePhotoPath =
        '${directory.path}${Platform.pathSeparator}missing';
    await expectLater(
      buildParkingCreateForm(draft),
      throwsA(errorCode('PHOTO_UNREADABLE')),
    );
    draft.vehiclePhotoPath = vehicle.path;
    await vehicle.writeAsBytes([1, 2, 3]);
    await expectLater(
      buildParkingCreateForm(draft),
      throwsA(errorCode('INVALID_PHOTO')),
    );
    await vehicle.writeAsBytes(Uint8List(10 * 1024 * 1024 + 1));
    await expectLater(
      buildParkingCreateForm(draft),
      throwsA(errorCode('PHOTO_TOO_LARGE')),
    );
  });

  test('rejects oversized payload and unreadable optional photo', () async {
    draft.notes = 'x' * (128 * 1024);
    await expectLater(
      buildParkingCreateForm(draft),
      throwsA(errorCode('INVALID_INPUT')),
    );
    draft.notes = null;
    draft.landmarkPhotoPath =
        '${directory.path}${Platform.pathSeparator}missing';
    await expectLater(
      buildParkingCreateForm(draft),
      throwsA(errorCode('PHOTO_UNREADABLE')),
    );
  });
}
