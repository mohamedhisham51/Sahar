import 'package:flutter_test/flutter_test.dart';
import 'package:sahar/night_calculator.dart';

void main() {
  final cairo = NightCalculator.cairoCoordinates;

  test('last third equals next fajr minus one third of the night', () {
    final evening = DateTime(2026, 12, 27);
    final night = NightCalculator.calculateNight(evening, cairo);

    final nightLengthMicros = night.fajr.difference(night.maghrib).inMicroseconds;
    final expectedStart = night.fajr.subtract(
      Duration(microseconds: nightLengthMicros ~/ 3),
    );

    expect(night.eveningDate, evening);
    expect(
      night.maghrib.year == evening.year &&
          night.maghrib.month == evening.month &&
          night.maghrib.day == evening.day,
      isTrue,
    );
    expect(
      night.fajr.year == 2026 &&
          night.fajr.month == 12 &&
          night.fajr.day == 28,
      isTrue,
    );
    expect(
      night.lastThirdStart.difference(expectedStart).inMicroseconds.abs(),
      lessThanOrEqualTo(1),
    );
    expect(night.lastThirdStart.isAfter(night.maghrib), isTrue);
    expect(night.lastThirdStart.isBefore(night.fajr), isTrue);
    expect(night.duration, night.fajr.difference(night.lastThirdStart));
  });

  test('after midnight before fajr resolves tonight to yesterday evening', () {
    final now = DateTime(2026, 12, 28, 2, 0);
    final tonight = NightCalculator.resolveTonightEveningDate(now, cairo);

    expect(tonight, DateTime(2026, 12, 27));
  });

  test('after fajr on same day resolves tonight to today evening', () {
    final now = DateTime(2026, 12, 28, 6, 30);
    final tonight = NightCalculator.resolveTonightEveningDate(now, cairo);

    expect(tonight, DateTime(2026, 12, 28));
  });

  test('after maghrib evening resolves tonight to today evening', () {
    final now = DateTime(2026, 12, 27, 21, 30);
    final tonight = NightCalculator.resolveTonightEveningDate(now, cairo);

    expect(tonight, DateTime(2026, 12, 27));
  });

  test('calculateNextNights returns 30 consecutive nights starting tonight', () {
    final now = DateTime(2026, 12, 28, 1, 15);
    final nights = NightCalculator.calculateNextNights(
      now: now,
      coordinates: cairo,
    );

    expect(nights.length, 30);
    expect(nights.first.eveningDate, DateTime(2026, 12, 27));
    expect(nights.last.eveningDate, DateTime(2027, 1, 25));

    for (var i = 1; i < nights.length; i++) {
      final prev = nights[i - 1].eveningDate;
      final expected = DateTime(prev.year, prev.month, prev.day + 1);
      expect(nights[i].eveningDate, expected);
    }
  });
}
