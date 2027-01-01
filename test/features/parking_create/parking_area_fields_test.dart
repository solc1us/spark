import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/parking_create/presentation/parking_area_fields.dart';

void main() {
  Widget form(ParkingDraftProvider draft, GlobalKey<FormState> key) =>
      ChangeNotifierProvider.value(
        value: draft,
        child: MaterialApp(
          home: Scaffold(
            body: Form(
              key: key,
              child: const SingleChildScrollView(child: ParkingAreaFields()),
            ),
          ),
        ),
      );

  Future<void> choose(WidgetTester tester, int index, String label) async {
    final dropdown = find.byType(DropdownButtonFormField<String>).at(index);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('requires indoor or outdoor but area is optional', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Pilih indoor atau outdoor.'), findsOneWidget);

    await choose(tester, 0, 'Indoor');
    expect(draft.draft!.environment, 'indoor');
    expect(draft.draft!.floor, isNull);
    expect(key.currentState!.validate(), isTrue);
    await choose(tester, 0, 'Outdoor');
    expect(draft.draft!.environment, 'outdoor');
  });

  testWidgets('saves preset floor, zone and pillar independently', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    await choose(tester, 0, 'Indoor');
    await choose(tester, 1, 'B2');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Zona (opsional)'),
      'C',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pilar (opsional)'),
      '12',
    );
    await tester.pump();
    expect(draft.draft!.toPayload(), containsPair('floor', 'B2'));
    expect(draft.draft!.zone, 'C');
    expect(draft.draft!.pillar, '12');

    await choose(tester, 0, 'Outdoor');
    expect(draft.draft!.floor, 'B2');
    expect(draft.draft!.zone, 'C');
    expect(draft.draft!.pillar, '12');
    await choose(tester, 1, 'Tanpa area');
    expect(draft.draft!.floor, isNull);
    expect(draft.draft!.zone, 'C');
  });

  testWidgets('requires a custom code and restores it when reopening', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    await choose(tester, 0, 'Indoor');
    await choose(tester, 1, 'Lainnya');
    expect(draft.draft!.floor, isNull);
    final code = find.widgetWithText(TextFormField, 'Kode area');
    await tester.enterText(code, '   ');
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Isi kode area parkir.'), findsOneWidget);
    await tester.enterText(code, 'Lainnya');
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Masukkan kode area parkir.'), findsOneWidget);
    await tester.enterText(code, 'P3');
    await tester.pump();
    expect(draft.draft!.floor, 'P3');
    expect(key.currentState!.validate(), isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(form(draft, key));
    expect(find.text('P3'), findsOneWidget);
    expect(draft.draft!.floor, 'P3');
    await choose(tester, 1, 'R1');
    expect(draft.draft!.floor, 'R1');
    expect(find.widgetWithText(TextFormField, 'Kode area'), findsNothing);
  });

  testWidgets('new or cleared draft does not reuse old fields', (tester) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    draft.edit((value) {
      value.environment = 'indoor';
      value.floor = 'P3';
      value.zone = 'C';
    });
    await tester.pumpWidget(form(draft, key));
    expect(find.text('P3'), findsOneWidget);
    draft.clear();
    await tester.pump();
    expect(
      find.text('Draft parkir tidak tersedia. Mulai ulang form.'),
      findsOneWidget,
    );
    draft.start();
    await tester.pump();
    expect(find.text('P3'), findsNothing);
    expect(draft.draft!.floor, isNull);
    expect(draft.draft!.zone, isNull);
    expect(key.currentState!.validate(), isFalse);
  });
}
