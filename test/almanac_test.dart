import 'package:do_x/utils/almanac.dart';
import 'package:do_x/utils/lunar_calendar.dart';
import 'package:do_x/utils/vietnam_holidays.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('solar term', () {
    test('a day belongs to the term that starts on it', () {
      // The 2026 winter solstice falls at 03:50 on 22 December, Vietnam time.
      expect(LunarCalendar.solarTerm(21, 12, 2026), 'Đại tuyết');
      expect(LunarCalendar.solarTerm(22, 12, 2026), 'Đông chí');
    });

    test('wraps around the equinox', () {
      expect(LunarCalendar.solarTerm(19, 3, 2026), 'Kinh trập');
      expect(LunarCalendar.solarTerm(21, 3, 2026), 'Xuân phân');
    });

    test('a term starting minutes after midnight keeps its own day', () {
      // Sương giáng 2019 began at 00:20 on 24 October, Vietnam time.
      expect(LunarCalendar.solarTerm(23, 10, 2019), 'Hàn lộ');
      expect(LunarCalendar.solarTerm(24, 10, 2019), 'Sương giáng');
    });

    test('the next term is the following one, across a new year', () {
      final before = LunarCalendar.nextSolarTerm(DateTime(2026, 12, 21));
      expect(before.name, 'Đông chí');
      expect(before.date, DateTime(2026, 12, 22));

      // On the day a term starts, "next" already means the one after it.
      final after = LunarCalendar.nextSolarTerm(DateTime(2026, 12, 22));
      expect(after.name, 'Tiểu hàn');
      expect(after.date, DateTime(2027, 1, 5));
    });
  });

  test('harmonious signs are the tam hợp pair, then the lục hợp partner', () {
    // Tý goes with Thìn and Thân, and pairs with Sửu.
    expect(Almanac.harmoniousChis(0), [4, 8, 1]);
    // Ngọ goes with Tuất and Dần, and pairs with Mùi.
    expect(Almanac.harmoniousChis(6), [10, 2, 7]);
    for (var chi = 0; chi < 12; chi++) {
      final signs = Almanac.harmoniousChis(chi);
      expect(signs.toSet(), hasLength(3));
      expect(signs, isNot(contains(chi)));
      expect(signs, isNot(contains(Almanac.conflictingChi(chi))));
      for (final other in signs) {
        expect(Almanac.harmoniousChis(other), contains(chi));
      }
    }
  });

  group('day officer', () {
    test('Kiến is the day whose chi is the month chi', () {
      var date = DateTime(2026, 2, 6);
      while (LunarCalendar.chiOfDay(date.day, date.month, date.year) != 2) {
        date = DateTime(date.year, date.month, date.day + 1);
      }
      // Between Lập xuân and Kinh trập the month is Dần.
      expect(DayOfficer.of(date), DayOfficer.kien);
    });

    test('advances daily and repeats once at each of the 12 month starts', () {
      var repeats = 0;
      for (var i = 0; i < 365; i++) {
        final today = DayOfficer.of(DateTime(2026, 1, 1 + i)).index;
        final next = DayOfficer.of(DateTime(2026, 1, 2 + i)).index;
        final step = (next - today) % 12;
        expect(step, anyOf(0, 1));
        if (step == 0) repeats++;
      }
      expect(repeats, 12);
    });

    test('agrees with the Hiệp kỷ biện phương thư', () {
      void check(
        DayOfficer officer, {
        List<AlmanacActivity> good = const [],
        List<AlmanacActivity> avoid = const [],
      }) {
        expect(officer.good, containsAll(good), reason: officer.name);
        expect(officer.avoid, containsAll(avoid), reason: officer.name);
      }

      check(DayOfficer.kien, avoid: [AlmanacActivity.construction]);
      check(
        DayOfficer.tru,
        good: [AlmanacActivity.medical, AlmanacActivity.cleaning],
      );
      check(
        DayOfficer.man,
        good: [AlmanacActivity.opening, AlmanacActivity.wealth],
        avoid: [AlmanacActivity.newJob, AlmanacActivity.medical],
      );
      check(DayOfficer.binh, good: [AlmanacActivity.repair]);
      check(DayOfficer.dinh, avoid: [AlmanacActivity.medical]);
      check(
        DayOfficer.chap,
        good: [AlmanacActivity.hunting],
        avoid: [AlmanacActivity.opening],
      );
      check(
        DayOfficer.pha,
        good: [AlmanacActivity.demolition, AlmanacActivity.medical],
      );
      check(DayOfficer.nguy, good: [AlmanacActivity.bed]);
      check(
        DayOfficer.thanh,
        good: [AlmanacActivity.wedding, AlmanacActivity.study],
      );
      check(
        DayOfficer.thu,
        good: [AlmanacActivity.wealth],
        avoid: [AlmanacActivity.newJob, AlmanacActivity.burial],
      );
      check(
        DayOfficer.khai,
        good: [AlmanacActivity.construction, AlmanacActivity.opening],
        avoid: [AlmanacActivity.burial],
      );
      check(DayOfficer.be, good: [AlmanacActivity.filling]);
    });

    test('every activity is used by some officer', () {
      expect({
        for (final o in DayOfficer.values) ...[...o.good, ...o.avoid],
      }, AlmanacActivity.values.toSet());
    });

    test('never advises for and against the same thing', () {
      for (final officer in DayOfficer.values) {
        expect(
          officer.good.toSet().intersection(officer.avoid.toSet()),
          <AlmanacActivity>{},
        );
      }
    });
  });

  test('ISO week number across year boundaries', () {
    expect(Almanac.isoWeek(DateTime(2026, 1, 1)), 1);
    expect(Almanac.isoWeek(DateTime(2026, 12, 28)), 53);
    expect(Almanac.isoWeek(DateTime(2027, 1, 3)), 53);
    expect(Almanac.isoWeek(DateTime(2027, 1, 4)), 1);
    expect(Almanac.isoWeek(DateTime(2024, 12, 30)), 1);
  });

  group('holidays', () {
    test('Tết 2026 and its eve, in a year whose last month has 29 days', () {
      expect(VietnamHoliday.of(DateTime(2026, 2, 16)), [VietnamHoliday.tetEve]);
      expect(VietnamHoliday.of(DateTime(2026, 2, 17)), [VietnamHoliday.tet1]);
    });

    test('lunar holidays land on their solar day', () {
      expect(VietnamHoliday.of(DateTime(2026, 4, 26)), [
        VietnamHoliday.hungKings,
      ]);
      expect(VietnamHoliday.of(DateTime(2026, 9, 25)), [
        VietnamHoliday.midAutumn,
      ]);
    });

    test('every year has exactly one Tết eve, right before Tết', () {
      for (var year = 2000; year <= 2100; year++) {
        final tet = LunarCalendar.lunarToSolar(1, 1, year);
        final eve = DateTime(tet.year, tet.month, tet.day - 1);
        expect(VietnamHoliday.of(eve), contains(VietnamHoliday.tetEve));
      }
    });

    test('a leap month does not repeat the festival', () {
      // 2028 has a leap fifth month.
      expect(LunarCalendar.leapMonthOfYear(2028), 5);
      final regular = LunarCalendar.lunarToSolar(5, 5, 2028);
      final leap = LunarCalendar.lunarToSolar(5, 5, 2028, isLeap: true);
      expect(VietnamHoliday.of(regular), contains(VietnamHoliday.doanNgo));
      expect(VietnamHoliday.of(leap), isNot(contains(VietnamHoliday.doanNgo)));
    });

    test('days off added by law only count from their first year', () {
      expect(VietnamHoliday.warInvalids.isDayOff(2026), isFalse);
      expect(VietnamHoliday.warInvalids.isDayOff(2027), isTrue);
      expect(VietnamHoliday.of(DateTime(2025, 11, 24)), isEmpty);
      expect(VietnamHoliday.cultureDay.isDayOff(2026), isTrue);
      expect(VietnamHoliday.teachersDay.isDayOff(2026), isFalse);
    });

    test('upcoming starts today, in order, and names Tết once', () {
      // Tết 2027 is 6 February.
      final next = VietnamHoliday.upcoming(DateTime(2027, 2, 5), count: 4);
      expect(next, [
        (date: DateTime(2027, 2, 5), holiday: VietnamHoliday.tetEve),
        (date: DateTime(2027, 2, 6), holiday: VietnamHoliday.tet1),
        (date: DateTime(2027, 2, 14), holiday: VietnamHoliday.valentine),
        (date: DateTime(2027, 2, 20), holiday: VietnamHoliday.nguyenTieu),
      ]);
      expect(
        VietnamHoliday.upcoming(DateTime(2027, 1, 1)).first.holiday,
        VietnamHoliday.newYear,
      );
    });
  });
}
