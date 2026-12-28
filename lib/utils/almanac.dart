import 'package:do_x/utils/lunar_calendar.dart';

/// Things a folk almanac advises for or against. Names are l10n select keys of
/// `lunarActivityName`.
enum AlmanacActivity {
  wedding,
  opening,
  construction,
  travel,
  contract,
  moving,
  newJob,
  study,
  wealth,
  worship,
  medical,
  demolition,
  harvest,
  storing,
  planting,
  reconcile,
  cleaning,
  filling,
  burial,
  lawsuit,
  risky,
}

/// The twelve day officers (12 trực), in cycle order. Names are l10n select
/// keys of `lunarOfficerName`.
///
/// Almanacs differ in the details. Where the ones consulted (xemngay.com,
/// chogia.vn) contradict each other on an activity, it is left out.
enum DayOfficer {
  kien(
    good: [
      AlmanacActivity.travel,
      AlmanacActivity.wedding,
      AlmanacActivity.opening,
      AlmanacActivity.newJob,
    ],
    avoid: [AlmanacActivity.construction, AlmanacActivity.burial],
  ),
  tru(
    good: [
      AlmanacActivity.cleaning,
      AlmanacActivity.medical,
      AlmanacActivity.worship,
    ],
    avoid: [
      AlmanacActivity.wedding,
      AlmanacActivity.opening,
      AlmanacActivity.newJob,
    ],
  ),
  man(
    good: [
      AlmanacActivity.worship,
      AlmanacActivity.wealth,
      AlmanacActivity.storing,
    ],
    avoid: [
      AlmanacActivity.burial,
      AlmanacActivity.lawsuit,
      AlmanacActivity.medical,
    ],
  ),
  binh(
    good: [
      AlmanacActivity.reconcile,
      AlmanacActivity.study,
      AlmanacActivity.planting,
    ],
    avoid: [AlmanacActivity.lawsuit, AlmanacActivity.risky],
  ),
  dinh(
    good: [
      AlmanacActivity.contract,
      AlmanacActivity.wedding,
      AlmanacActivity.moving,
      AlmanacActivity.wealth,
    ],
    avoid: [
      AlmanacActivity.lawsuit,
      AlmanacActivity.travel,
      AlmanacActivity.medical,
    ],
  ),
  chap(
    good: [AlmanacActivity.storing],
    avoid: [
      AlmanacActivity.travel,
      AlmanacActivity.moving,
      AlmanacActivity.opening,
    ],
  ),
  pha(
    good: [AlmanacActivity.demolition, AlmanacActivity.medical],
    avoid: [
      AlmanacActivity.wedding,
      AlmanacActivity.opening,
      AlmanacActivity.construction,
      AlmanacActivity.contract,
      AlmanacActivity.moving,
    ],
  ),
  nguy(
    good: [AlmanacActivity.worship],
    avoid: [
      AlmanacActivity.travel,
      AlmanacActivity.construction,
      AlmanacActivity.wedding,
      AlmanacActivity.risky,
    ],
  ),
  thanh(
    good: [
      AlmanacActivity.wedding,
      AlmanacActivity.opening,
      AlmanacActivity.travel,
      AlmanacActivity.contract,
      AlmanacActivity.moving,
      AlmanacActivity.study,
    ],
    avoid: [AlmanacActivity.lawsuit],
  ),
  thu(
    good: [
      AlmanacActivity.harvest,
      AlmanacActivity.wealth,
      AlmanacActivity.storing,
    ],
    avoid: [
      AlmanacActivity.construction,
      AlmanacActivity.travel,
      AlmanacActivity.burial,
    ],
  ),
  khai(
    good: [
      AlmanacActivity.opening,
      AlmanacActivity.travel,
      AlmanacActivity.study,
      AlmanacActivity.newJob,
      AlmanacActivity.wealth,
    ],
    avoid: [AlmanacActivity.burial],
  ),
  be(
    good: [AlmanacActivity.filling, AlmanacActivity.storing],
    avoid: [
      AlmanacActivity.opening,
      AlmanacActivity.travel,
      AlmanacActivity.wedding,
      AlmanacActivity.construction,
    ],
  );

  const DayOfficer({required this.good, required this.avoid});

  final List<AlmanacActivity> good;
  final List<AlmanacActivity> avoid;

  /// Kiến falls on the day whose chi matches the solar-term month's chi; the
  /// rest follow in order. The day a new month starts repeats the officer of
  /// the day before.
  static DayOfficer of(DateTime date) {
    final (d, m, y) = (date.day, date.month, date.year);
    final offset =
        LunarCalendar.chiOfDay(d, m, y) -
        LunarCalendar.chiOfSolarTermMonth(d, m, y);
    return values[offset % 12];
  }
}

/// Day-level almanac facts that need only a chi or a lunar day.
class Almanac {
  Almanac._();

  /// The branch opposite [chi], whose people the day is said to clash with.
  static int conflictingChi(int chi) => (chi + 6) % 12;

  /// The branches said to get along with [chi]: the two that complete its
  /// trio (tam hợp), then its partner (lục hợp).
  static List<int> harmoniousChis(int chi) => [
    (chi + 4) % 12,
    (chi + 8) % 12,
    (13 - chi) % 12,
  ];

  static bool isTamNuong(int lunarDay) =>
      const {3, 7, 13, 18, 22, 27}.contains(lunarDay);

  static bool isNguyetKy(int lunarDay) => const {5, 14, 23}.contains(lunarDay);

  /// ISO 8601 week number: weeks start on Monday and belong to the year that
  /// holds their Thursday.
  static int isoWeek(DateTime date) {
    final thursday = DateTime.utc(
      date.year,
      date.month,
      date.day + DateTime.thursday - date.weekday,
    );
    final yearStart = DateTime.utc(thursday.year);
    return thursday.difference(yearStart).inDays ~/ 7 + 1;
  }
}
