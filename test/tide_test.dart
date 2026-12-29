import 'package:do_x/utils/tide.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matches the Hai Phong port tide table for Hòn Dấu', () {
    // haiphongport.com.vn, 29/12/2026: high 3.4 m at 8:00, low 0.6 m at 21:01.
    final [high, low] = TideStation.honDau.extremesOf(DateTime(2026, 12, 29));
    expect(high.isHigh, isTrue);
    expect(high.height, closeTo(3.4, 0.25));
    expect(_minutesFrom(high.time, 8, 0), lessThan(45));
    expect(low.isHigh, isFalse);
    expect(low.height, closeTo(0.6, 0.25));
    expect(_minutesFrom(low.time, 21, 1), lessThan(45));
  });

  test('matches the reference implementation the constants came from', () {
    void check(TideStation station, DateTime time, double height) =>
        expect(station.heightAt(time), closeTo(height, 0.005));

    check(TideStation.honDau, DateTime.utc(2026, 12, 29), 1.039);
    check(TideStation.honDau, DateTime.utc(2050, 3, 3, 13), 0.846);
    check(TideStation.daNang, DateTime.utc(2015, 6, 1, 7), 0.908);
    check(TideStation.vungTau, DateTime.utc(2050, 3, 3, 13), 3.426);
  });

  test('Vũng Tàu has two high waters a day', () {
    final day = TideStation.vungTau.extremesOf(DateTime(2026, 12, 29));
    // The second low comes just after midnight.
    expect(day.map((e) => e.isHigh), [true, false, true]);
    // Open-Meteo puts that day's lowest water at 11:00.
    expect(_minutesFrom(day[1].time, 11, 0), lessThan(45));
  });

  test('every station alternates highs and lows through a year', () {
    for (final station in TideStation.values) {
      final year = station.extremesBetween(
        DateTime.utc(2027),
        DateTime.utc(2028),
      );
      expect(year.length, greaterThan(500), reason: station.label);
      for (var i = 1; i < year.length; i++) {
        expect(year[i].isHigh, isNot(year[i - 1].isHigh));
        expect(year[i].time.isAfter(year[i - 1].time), isTrue);
      }
      // Never far below the zero that printed tables use.
      expect(year.every((e) => e.height > -0.1), isTrue);
    }
  });

  test('strength follows the range, not the lunar day', () {
    final station = TideStation.honDau;
    expect(station.strengthOf(DateTime(2026, 12, 25)), TideStrength.spring);
    expect(station.strengthOf(DateTime(2026, 12, 19)), TideStrength.neap);

    final peak = station.nextPeak(DateTime(2026, 12, 29));
    expect(peak.date.isAfter(DateTime.utc(2027)), isTrue);
    expect(peak.range, greaterThan(3));
  });

  test('finds the nearest station, and none abroad', () {
    // Ho Chi Minh City, Hanoi, Tokyo.
    expect(TideStation.nearest(10.78, 106.70)?.station, TideStation.vungTau);
    expect(TideStation.nearest(21.03, 105.85)?.station, TideStation.honDau);
    expect(TideStation.nearest(35.68, 139.77), isNull);
  });
}

int _minutesFrom(DateTime time, int hour, int minute) =>
    (time.hour * 60 + time.minute - hour * 60 - minute).abs();
