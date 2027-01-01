import '../../../core/models/contracts.dart';

int calculateCost(Tariff tariff, Duration elapsed) {
  if (elapsed.isNegative) {
    throw ArgumentError.value(
      elapsed,
      'elapsed',
      'Durasi tidak boleh negatif.',
    );
  }

  int amount(int? value, String name) {
    if (value == null || value < 0) {
      throw ArgumentError.value(
        value,
        name,
        'Tarif harus bernilai nonnegatif.',
      );
    }
    return value;
  }

  switch (tariff.type) {
    case 'free':
      return 0;
    case 'flat':
      return amount(tariff.flatFee, 'flatFee');
    case 'hourly':
      final firstHour = amount(tariff.firstHour, 'firstHour');
      final nextHour = amount(tariff.nextHour, 'nextHour');
      final cap = tariff.maxPerSession;
      if (cap != null) amount(cap, 'maxPerSession');

      final seconds = elapsed.inSeconds;
      final additionalHours = seconds <= 3600
          ? 0
          : (seconds - 3600 + 3599) ~/ 3600;
      final cost = firstHour + additionalHours * nextHour;
      return cap != null && cost > cap ? cap : cost;
    default:
      throw ArgumentError.value(tariff.type, 'type', 'Tarif tidak dikenali.');
  }
}
