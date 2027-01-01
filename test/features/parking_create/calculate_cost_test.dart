import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/models/modules.dart';
import 'package:spark/features/parking_create/domain/calculate_cost.dart';
import 'package:spark/features/parking_create/providers.dart';

void main() {
  final cases = jsonDecode(
    File('docs/contracts/tariff-cases.json').readAsStringSync(),
  ) as List<dynamic>;

  for (final row in cases) {
    test('shared tariff: ${row['name']}', () {
      expect(
        calculateCost(
          Tariff.fromJson(row['tariff']),
          Duration(seconds: row['elapsedSeconds']),
        ),
        row['expectedRupiah'],
      );
    });
  }

  test('truncates subsecond durations before billing', () {
    const tariff = Tariff.hourly(5000, 4000);
    expect(
      calculateCost(tariff, const Duration(hours: 1, milliseconds: 999)),
      5000,
    );
    expect(calculateCost(tariff, const Duration(hours: 1, seconds: 1)), 9000);
  });

  test('applies a cap even when it is below the first-hour fee', () {
    expect(
      calculateCost(
        const Tariff.hourly(5000, 4000, maxPerSession: 0),
        Duration.zero,
      ),
      0,
    );
  });

  test('rejects negative durations and tariff amounts', () {
    expect(
      () =>
          calculateCost(const Tariff.free(), const Duration(microseconds: -1)),
      throwsArgumentError,
    );
    expect(
      () => calculateCost(const Tariff.flat(-1), Duration.zero),
      throwsArgumentError,
    );
    expect(
      () => calculateCost(const Tariff.hourly(1, -1), Duration.zero),
      throwsArgumentError,
    );
    expect(
      () => calculateCost(
        const Tariff.hourly(1, 1, maxPerSession: -1),
        Duration.zero,
      ),
      throwsArgumentError,
    );
  });

  testWidgets('tariff provider exposes the real calculator', (tester) async {
    late CalculateCost calculator;
    await tester.pumpWidget(
      MultiProvider(
        providers: tariffProviders,
        child: Builder(
          builder: (context) {
            calculator = context.read<CalculateCost>();
            return const SizedBox();
          },
        ),
      ),
    );
    expect(
      calculator(
        const Tariff.hourly(5000, 4000),
        const Duration(seconds: 3601),
      ),
      9000,
    );
  });
}
