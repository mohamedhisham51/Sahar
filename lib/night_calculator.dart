import 'package:adhan/adhan.dart';

class NightTimes {
  const NightTimes({
    required this.eveningDate,
    required this.maghrib,
    required this.lastThirdStart,
    required this.fajr,
  });

  final DateTime eveningDate;
  final DateTime maghrib;
  final DateTime lastThirdStart;
  final DateTime fajr;

  Duration get duration => fajr.difference(lastThirdStart);
}

class NightCalculator {
  static final Coordinates cairoCoordinates = Coordinates(30.0444, 31.2357);

  static DateTime resolveTonightEveningDate(
    DateTime now,
    Coordinates coordinates,
  ) {
    final params = CalculationMethod.egyptian.getParameters();
    final todayFajr = PrayerTimes(
      coordinates,
      DateComponents(now.year, now.month, now.day),
      params,
    ).fajr;

    if (now.isBefore(todayFajr)) {
      return DateTime(now.year, now.month, now.day - 1);
    }

    return DateTime(now.year, now.month, now.day);
  }

  static NightTimes calculateNight(
    DateTime eveningDate,
    Coordinates coordinates,
  ) {
    final params = CalculationMethod.egyptian.getParameters();
    final evening = DateTime(
      eveningDate.year,
      eveningDate.month,
      eveningDate.day,
    );
    final nextDay = DateTime(evening.year, evening.month, evening.day + 1);

    final maghrib = PrayerTimes(
      coordinates,
      DateComponents(evening.year, evening.month, evening.day),
      params,
    ).maghrib;
    final nextFajr = PrayerTimes(
      coordinates,
      DateComponents(nextDay.year, nextDay.month, nextDay.day),
      params,
    ).fajr;

    final thirdMicroseconds = nextFajr.difference(maghrib).inMicroseconds ~/ 3;
    final lastThirdStart = nextFajr.subtract(
      Duration(microseconds: thirdMicroseconds),
    );

    return NightTimes(
      eveningDate: evening,
      maghrib: maghrib,
      lastThirdStart: lastThirdStart,
      fajr: nextFajr,
    );
  }

  static List<NightTimes> calculateNextNights({
    required DateTime now,
    required Coordinates coordinates,
    int count = 30,
  }) {
    final firstEvening = resolveTonightEveningDate(now, coordinates);
    return List<NightTimes>.generate(
      count,
      (index) => calculateNight(
        DateTime(firstEvening.year, firstEvening.month, firstEvening.day + index),
        coordinates,
      ),
    );
  }
}
