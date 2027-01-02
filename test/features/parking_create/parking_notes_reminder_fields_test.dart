import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/features/parking_create/presentation/parking_notes_reminder_fields.dart';

void main() {
  Widget form(ParkingDraftProvider draft, GlobalKey<FormState> key) =>
      ChangeNotifierProvider.value(
        value: draft,
        child: MaterialApp(
          home: Scaffold(
            body: Form(key: key, child: const ParkingNotesReminderFields()),
          ),
        ),
      );

  final notes = find.widgetWithText(TextFormField, 'Catatan (opsional)');
  final reminder = find.widgetWithText(
    TextFormField,
    'Pengingat (menit, opsional)',
  );

  testWidgets('stores optional notes and positive reminder minutes', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    expect(key.currentState!.validate(), isTrue);
    expect(draft.draft!.reminderMinutes, isNull);

    await tester.enterText(notes, 'Dekat pintu');
    await tester.enterText(reminder, '60');
    expect(draft.draft!.notes, 'Dekat pintu');
    expect(draft.draft!.toPayload()['reminderMinutes'], 60);
    expect(key.currentState!.validate(), isTrue);

    await tester.enterText(notes, '   ');
    await tester.enterText(reminder, '');
    expect(draft.draft!.notes, isNull);
    expect(draft.draft!.reminderMinutes, isNull);
    expect(key.currentState!.validate(), isTrue);
  });

  testWidgets('rejects invalid reminders without overwriting the valid value', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    await tester.enterText(reminder, '45');
    for (final value in ['0', '-1', '1.5', 'abc', '999999999999999999999']) {
      await tester.enterText(reminder, value);
      await tester.pump();
      expect(key.currentState!.validate(), isFalse, reason: value);
      expect(
        find.text('Isi durasi pengingat dengan menit positif.'),
        findsOneWidget,
      );
      expect(draft.draft!.reminderMinutes, 45);
    }
    await tester.enterText(reminder, '90');
    await tester.pump();
    expect(key.currentState!.validate(), isTrue);
    expect(draft.draft!.reminderMinutes, 90);
  });

  testWidgets('restores a draft and clears fields for a new draft', (
    tester,
  ) async {
    final draft = ParkingDraftProvider()..start();
    final key = GlobalKey<FormState>();
    addTearDown(draft.dispose);
    await tester.pumpWidget(form(draft, key));
    await tester.enterText(notes, 'Dekat lift');
    await tester.enterText(reminder, '30');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(form(draft, key));
    expect(find.text('Dekat lift'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);

    draft.clear();
    await tester.pump();
    expect(
      find.text('Draft parkir tidak tersedia. Mulai ulang form.'),
      findsOneWidget,
    );
    draft.start();
    await tester.pump();
    expect(find.text('Dekat lift'), findsNothing);
    expect(find.text('30'), findsNothing);
    expect(draft.draft!.notes, isNull);
    expect(draft.draft!.reminderMinutes, isNull);
  });
}
