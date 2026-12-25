import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_dependencies.dart';

void main() {
  test(
    'account consumers can restore, switch and observe empty vehicles',
    () async {
      final auth = FakeAuthentication(restoredUser: demoUser);
      final vehicles = FakeVehicleAccess();
      addTearDown(auth.dispose);
      addTearDown(vehicles.dispose);
      await auth.restore();
      expect(auth.currentUser?.id, 'u1');
      await auth.logout();
      expect(auth.currentUser, isNull);
      await auth.login(emptyUser.email, 'unused');
      expect(auth.currentUser?.id, 'u2');
      await vehicles.loadVehicles();
      expect(vehicles.vehicles, isEmpty);
      expect(vehicles.primaryVehicle, isNull);
      auth.failure = fixtureFailure;
      await expectLater(auth.restore(), throwsA(same(fixtureFailure)));
    },
  );
}
