import 'package:flutter_test/flutter_test.dart';
import 'package:spark/core/models/contracts.dart';
import 'package:spark/core/network/api_client.dart';

import '../support/fake_dependencies.dart';

void main() {
  test('Find Vehicle can read the saved pin and photos without detail implementation', () async {
    final detail = FakeParkingDetail();
    final session = await detail.getSession('s1');
    expect(session.latitude, -6.914744);
    expect(session.longitude, 107.60981);
    expect(session.photos.map((photo) => photo.kind), ['vehicle', 'landmark']);
    await expectLater(
      detail.getSession('absent'),
      throwsA(isA<ApiError>().having((e) => e.status, 'status', 404)),
    );
  });

  test(
    'detail can consume a scripted tariff and exercise reminder failure',
    () async {
      final detail = FakeParkingDetail();
      final reminders = FakeReminderScheduler(applied: false);
      final calculate = fakeCalculateCost(amount: 9000);
      final session = await detail.getSession('s1');
      expect(calculate(session.tariff, const Duration(hours: 1)), 9000);
      expect(await reminders.scheduleReminder(session), isFalse);
      expect(reminders.scheduled, ['s1']);
      expect((await detail.completeSession('s1')).status, 'completed');
      expect(await reminders.cancelReminder('s1'), isFalse);
      expect(reminders.cancelled, ['s1']);
    },
  );

  test(
    'Home and History can exercise populated, empty and failed reads',
    () async {
      final overview = FakeParkingOverview(
        active: [activeExample],
        history: [completedExample],
        summary: ParkingSummary.fromJson({
          'count': 1,
          'totalDurationSeconds': 9300,
          'averageDurationSeconds': 9300,
          'totalEstimatedCost': 13000,
          'favoritePlace': 'Mall Contoh',
        }),
      );
      final empty = FakeParkingOverview();
      addTearDown(overview.dispose);
      addTearDown(empty.dispose);
      const filters = HistoryFilters(vehicleId: 'v1');
      await overview.refreshActive();
      await overview.loadHistory(filters);
      await overview.loadStatistics(filters);
      expect(overview.activeSessions.single, same(activeExample));
      expect(overview.parkingHistory.single, same(completedExample));
      expect(overview.statistics?.totalEstimatedCost, 13000);
      expect(overview.historyFilters, same(overview.statisticsFilters));
      await empty.loadHistory(filters);
      expect(empty.parkingHistory, isEmpty);
      overview.failure = fixtureFailure;
      await expectLater(
        overview.refreshActive(),
        throwsA(same(fixtureFailure)),
      );
    },
  );
}
