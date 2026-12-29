import 'package:do_x/utils/lunar_calendar.dart';

/// Vietnamese public holidays, commemorative days and traditional festivals.
///
/// Names are looked up by [name] in the `lunarHolidayName` l10n message, so a
/// new value here needs a matching case there.
///
/// Compensatory days off, and the second day of the National Day break, are
/// set by the government year by year and are deliberately not listed.
enum VietnamHoliday {
  newYear.solar(1, 1, dayOffSince: 0),
  studentsDay.solar(9, 1),
  partyFounding.solar(3, 2),
  valentine.solar(14, 2),
  doctorsDay.solar(27, 2),
  womensDay.solar(8, 3),
  happinessDay.solar(20, 3, since: 2013),
  youthUnion.solar(26, 3),
  bookDay.solar(21, 4, since: 2014),
  reunification.solar(30, 4, dayOffSince: 0),
  labourDay.solar(1, 5, dayOffSince: 0),
  dienBienPhu.solar(7, 5),
  pioneers.solar(15, 5),
  hoChiMinhBirthday.solar(19, 5),
  childrensDay.solar(1, 6),
  pressDay.solar(21, 6),
  familyDay.solar(28, 6, since: 2001),
  warInvalids.solar(27, 7, dayOffSince: 2027),
  tradeUnion.solar(28, 7),
  augustRevolution.solar(19, 8),
  nationalDay.solar(2, 9, dayOffSince: 0),
  capitalLiberation.solar(10, 10),
  entrepreneursDay.solar(13, 10, since: 2004),
  vietnameseWomensDay.solar(20, 10),
  halloween.solar(31, 10),
  lawDay.solar(9, 11, since: 2013),
  teachersDay.solar(20, 11),
  cultureDay.solar(24, 11, since: 2026, dayOffSince: 2026),
  nationalResistance.solar(19, 12),
  armyDay.solar(22, 12),
  christmasEve.solar(24, 12),
  christmas.solar(25, 12),

  /// The last day of the lunar year, which is the 29th or the 30th.
  tetEve.lunar(0, 1, dayOffSince: 0),
  tet1.lunar(1, 1, dayOffSince: 0),
  tet2.lunar(2, 1, dayOffSince: 0),
  tet3.lunar(3, 1, dayOffSince: 0),
  nguyenTieu.lunar(15, 1),
  hanThuc.lunar(3, 3),
  hungKings.lunar(10, 3, dayOffSince: 2007),
  buddhaBirthday.lunar(15, 4),
  doanNgo.lunar(5, 5),
  thatTich.lunar(7, 7),
  vuLan.lunar(15, 7),
  midAutumn.lunar(15, 8),
  kitchenGods.lunar(23, 12);

  const VietnamHoliday.solar(
    this.day,
    this.month, {
    this.since = 0,
    this.dayOffSince,
  }) : isLunar = false;

  const VietnamHoliday.lunar(this.day, this.month, {this.dayOffSince})
    : isLunar = true,
      since = 0;

  final int day;
  final int month;
  final bool isLunar;

  /// First solar year it is observed.
  final int since;

  /// First solar year it is a paid day off, null when it never is.
  final int? dayOffSince;

  bool isDayOff(int year) => dayOffSince != null && year >= dayOffSince!;

  /// Whether confetti suits it: not on a day of mourning or remembrance of war.
  bool get isFestive => this != warInvalids && this != nationalResistance;

  /// Holidays falling on a solar [date], days off first.
  static List<VietnamHoliday> of(DateTime date) {
    final lunar = LunarCalendar.solarToLunar(date.day, date.month, date.year);
    final next = DateTime(date.year, date.month, date.day + 1);
    // A lunar year has 29 or 30 days in its last month, so its last day is
    // only known from the day after it.
    final isTetEve =
        lunar.month == 12 &&
        lunar.day >= 29 &&
        LunarCalendar.solarToLunar(next.day, next.month, next.year).day == 1;

    final found = [
      for (final h in values)
        if (h == tetEve
            ? isTetEve
            : h.isLunar
            // A festival belongs to the regular month, not to its leap twin.
            ? !lunar.isLeap && h.day == lunar.day && h.month == lunar.month
            : h.day == date.day &&
                  h.month == date.month &&
                  date.year >= h.since)
          h,
    ];
    return [
      ...found.where((h) => h.isDayOff(date.year)),
      ...found.where((h) => !h.isDayOff(date.year)),
    ];
  }

  /// The next [count] holidays from [from] on, that day included. The second
  /// and third days of Tết are left out: the first already announces them.
  static List<({DateTime date, VietnamHoliday holiday})> upcoming(
    DateTime from, {
    int count = 4,
  }) {
    final result = <({DateTime date, VietnamHoliday holiday})>[];
    for (var i = 0; i < 366 && result.length < count; i++) {
      final date = DateTime(from.year, from.month, from.day + i);
      for (final holiday in of(date)) {
        if (holiday == tet2 || holiday == tet3) continue;
        result.add((date: date, holiday: holiday));
      }
    }
    return result.take(count).toList();
  }
}
