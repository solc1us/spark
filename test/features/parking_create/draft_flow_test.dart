import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/models/modules.dart';
import 'package:spark/core/providers.dart';
import 'package:spark/routes/app_routes.dart';
import 'package:spark/routes/uas_routes.dart';

import '../../support/fake_dependencies.dart';

void main() {
  testWidgets(
    'form, capture and location keep one draft across Back; cancel resets it',
    (tester) async {
      final draft = ParkingDraftProvider()..start();
      addTearDown(draft.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: draft,
          child: MaterialApp(
            routes: uasRoutes,
            home: const Scaffold(body: Text('form probe')),
          ),
        ),
      );
      final context = tester.element(find.text('form probe'));
      final form = context.read<ParkingDraftProvider>();
      final navigator = Navigator.of(context);
      final first = form.draft;
      form.edit((value) => value.cityId = 'c1');
      for (final (route, edit) in <(String, void Function(ParkingDraft))>[
        (
          AppRoutes.uasCapturePhoto,
          (d) => d.vehiclePhotoPath = '/private/photo.jpg',
        ),
        (AppRoutes.uasConfirmLocation, (d) => d.latitude = -6.91),
      ]) {
        navigator.pushNamed(route, arguments: form);
        await tester.pumpAndSettle();
        final routeListener = find.byWidgetPredicate(
          (widget) =>
              widget is ListenableBuilder && identical(widget.listenable, form),
        );
        expect(routeListener, findsOneWidget);
        form.edit(edit);
        await tester.pumpAndSettle();
      }
      navigator.pop();
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      expect(form.draft, same(first));
      expect(form.draft!.cityId, 'c1');
      expect(form.draft!.latitude, -6.91);
      expect(form.draft!.vehiclePhotoPath, '/private/photo.jpg');
      form.edit((d) => d.landmarkPhotoPath = '/private/landmark.jpg');
      expect(jsonEncode(form.draft!.toPayload()), isNot(contains('/private')));
      expect(
        form.draft!.toPayload().keys,
        isNot(contains(anyOf('vehiclePhotoPath', 'landmarkPhotoPath'))),
      );
      form.clear();
      expect(form.draft, isNull);
      navigator.pushNamed(AppRoutes.uasCapturePhoto, arguments: form);
      await tester.pumpAndSettle();
      expect(find.byType(InvalidRouteArguments), findsOneWidget);
      form.start();
      expect(form.draft, isNot(same(first)));
      expect(form.draft!.cityId, isNull);
    },
  );

  test(
    'successful submission clears the draft; failure keeps the same draft',
    () async {
      final provider = ParkingDraftProvider()..start();
      addTearDown(provider.dispose);
      final draft = provider.draft;
      final creator = FakeParkingCreator()..failure = fixtureFailure;
      await expectLater(
        provider.submit(creator),
        throwsA(same(fixtureFailure)),
      );
      expect(provider.draft, same(draft));
      expect(creator.submitted, same(draft));
      creator.failure = null;
      expect(await provider.submit(creator), same(activeExample));
      expect(provider.draft, isNull);
    },
  );

  test('a late success cannot erase a newly started flow', () async {
    final provider = ParkingDraftProvider()..start();
    addTearDown(provider.dispose);
    final result = Completer<ParkingSession>();
    final submission = provider.submit(_DelayedCreator(result.future));
    provider.start();
    final newDraft = provider.draft;
    result.complete(activeExample);
    await submission;
    expect(provider.draft, same(newDraft));
  });
}

class _DelayedCreator implements ParkingCreator {
  _DelayedCreator(this.result);
  final Future<ParkingSession> result;
  @override
  Future<ParkingSession> createSession(ParkingDraft draft) => result;
}
