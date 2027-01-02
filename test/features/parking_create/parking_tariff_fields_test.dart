import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/parking_create/presentation/parking_tariff_fields.dart';
import 'package:spark/features/parking_create/providers.dart';

void main() {
  Widget form(ParkingDraftProvider draft, GlobalKey<FormState> key) =>
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: draft),
          ...tariffProviders,
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Form(
              key: key,
              child: const SingleChildScrollView(child: ParkingTariffFields()),
            ),
          ),
        ),
      );

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String label, String value) async {
    final field = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pump();
  }

  testWidgets('sets free and flat tariffs and shows the initial estimate', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    expect(find.text('Estimasi awal: Rp0'), findsOneWidget);
    expect(key.currentState!.validate(), isTrue);

    await choose(tester, 'Tetap');
    expect(key.currentState!.validate(), isFalse);
    await enter(tester, 'Tarif tetap', '7000');
    expect(key.currentState!.validate(), isTrue);
    expect(draft.draft!.tariff.toJson(), {'type': 'flat', 'flatFee': 7000});
    expect(find.text('Estimasi awal: Rp7000'), findsOneWidget);

    await choose(tester, 'Gratis');
    expect(draft.draft!.tariff.toJson(), {'type': 'free'});
    expect(find.text('Estimasi awal: Rp0'), findsOneWidget);
  });

  testWidgets('sets hourly rates with an optional cap', (tester) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    await choose(tester, 'Progresif per jam');
    await enter(tester, 'Tarif jam pertama', '5000');
    expect(key.currentState!.validate(), isFalse);
    await enter(tester, 'Tarif jam berikutnya', '4000');
    expect(key.currentState!.validate(), isTrue);
    expect(draft.draft!.tariff.toJson(), {
      'type': 'hourly',
      'firstHour': 5000,
      'nextHour': 4000,
    });

    await enter(tester, 'Batas per sesi (opsional)', '3000');
    expect(draft.draft!.tariff.maxPerSession, 3000);
    expect(find.text('Estimasi awal: Rp3000'), findsOneWidget);
    await enter(tester, 'Batas per sesi (opsional)', '-1');
    expect(key.currentState!.validate(), isFalse);
    expect(draft.draft!.tariff.maxPerSession, 3000);
    expect(find.text('Estimasi awal: Rp3000'), findsNothing);
    await enter(tester, 'Batas per sesi (opsional)', '');
    expect(draft.draft!.tariff.maxPerSession, isNull);
    expect(find.text('Estimasi awal: Rp5000'), findsOneWidget);
  });

  testWidgets('rejects invalid amounts without updating the saved tariff', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    await choose(tester, 'Tetap');
    await enter(tester, 'Tarif tetap', '0');
    expect(key.currentState!.validate(), isTrue);
    expect(draft.draft!.tariff.flatFee, 0);

    for (final value in ['-1', '1.5', 'abc', '2147483648']) {
      await enter(tester, 'Tarif tetap', value);
      expect(key.currentState!.validate(), isFalse, reason: value);
      expect(draft.draft!.tariff.flatFee, 0);
      expect(find.text('Estimasi awal: Rp0'), findsNothing);
    }
    await enter(tester, 'Tarif tetap', '2147483647');
    expect(key.currentState!.validate(), isTrue);
    expect(draft.draft!.tariff.flatFee, 2147483647);
  });

  testWidgets('restores a saved tariff and resets on a new draft', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    draft.edit(
      (draft) =>
          draft.tariff = const Tariff.hourly(5000, 4000, maxPerSession: 30000),
    );
    await tester.pumpWidget(form(draft, key));
    expect(find.text('5000'), findsOneWidget);
    expect(find.text('4000'), findsOneWidget);
    expect(find.text('30000'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(form(draft, key));
    expect(find.text('5000'), findsOneWidget);
    expect(draft.draft!.tariff.maxPerSession, 30000);

    draft.clear();
    await tester.pump();
    expect(
      find.text('Draft parkir tidak tersedia. Mulai ulang form.'),
      findsOneWidget,
    );
    draft.start();
    await tester.pump();
    expect(find.text('Estimasi awal: Rp0'), findsOneWidget);
    expect(draft.draft!.tariff.type, 'free');
  });
}
