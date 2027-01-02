import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/parking_create/presentation/parking_mode_category_fields.dart';

void main() {
  Widget form(ParkingDraftProvider draft) => ChangeNotifierProvider.value(
    value: draft,
    child: const MaterialApp(home: Scaffold(body: ParkingModeCategoryFields())),
  );

  Future<void> choose(WidgetTester tester, int dropdown, String label) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>).at(dropdown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('category changes clear only the old place selection', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    addTearDown(draft.dispose);
    draft.edit((value) {
      value.cityId = 'c1';
      value.vehicleId = 'v1';
    });
    await tester.pumpWidget(form(draft));

    await choose(tester, 0, 'Terstruktur');
    await choose(tester, 1, 'Mall');
    expect(draft.draft!.mode, 'structured');
    expect(draft.draft!.category, 'mall');
    draft.edit((value) {
      value.placeId = 'm1';
      value.placeName = 'Nama lama';
    });
    await tester.pump();

    await choose(tester, 1, 'Mall');
    expect(draft.draft!.placeId, 'm1');
    await choose(tester, 1, 'Event');
    expect(draft.draft!.category, 'event');
    expect(draft.draft!.placeId, isNull);
    expect(draft.draft!.placeName, isNull);
    expect(draft.draft!.cityId, 'c1');
    expect(draft.draft!.vehicleId, 'v1');
  });

  testWidgets('switching to free mode clears structured fields', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    addTearDown(draft.dispose);
    draft.edit((value) {
      value.mode = 'structured';
      value.category = 'mall';
      value.placeId = 'm1';
      value.placeName = 'Nama lama';
      value.notes = 'Dekat pintu';
    });
    await tester.pumpWidget(form(draft));
    expect(find.text('Kategori tempat'), findsOneWidget);

    await choose(tester, 0, 'Bebas');
    expect(draft.draft!.mode, 'free');
    expect(draft.draft!.category, isNull);
    expect(draft.draft!.placeId, isNull);
    expect(draft.draft!.placeName, isNull);
    expect(draft.draft!.notes, 'Dekat pintu');
    expect(find.text('Kategori tempat'), findsNothing);

    await choose(tester, 0, 'Terstruktur');
    expect(draft.draft!.category, isNull);
    expect(find.text('Kategori tempat'), findsOneWidget);
  });

  testWidgets('shows an error for an invalid draft or selection', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    addTearDown(draft.dispose);
    draft.edit((value) => value.mode = 'invalid');
    await tester.pumpWidget(form(draft));
    expect(
      find.text('Metode tidak tersedia. Pilih metode lain.'),
      findsOneWidget,
    );

    draft.edit((value) {
      value.mode = 'structured';
      value.category = 'invalid';
    });
    await tester.pump();
    expect(
      find.text('Kategori tidak tersedia. Pilih kategori lain.'),
      findsOneWidget,
    );

    draft.clear();
    await tester.pump();
    expect(
      find.text('Draft parkir tidak tersedia. Mulai ulang form.'),
      findsOneWidget,
    );
  });
}
