import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/screen/lunar_screen.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:do_x/utils/almanac.dart';
import 'package:do_x/utils/lunar_calendar.dart';
import 'package:do_x/utils/vietnam_holidays.dart';
import 'package:do_x/widgets/lunar_calendar_grid.dart';
import 'package:do_x/widgets/lunar_day_details.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/zodiac_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String locale = 'vi',
    Size size = const Size(360, 1400),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: Locale(locale),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a holiday names itself, its week and its advice', (
    tester,
  ) async {
    await pump(tester, LunarDayDetails(date: DateTime(2026, 9, 2)));

    expect(find.text('Quốc khánh · Nghỉ lễ'), findsOneWidget);
    expect(find.textContaining('Tuần 36'), findsOneWidget);
    expect(find.text('Nên làm'), findsOneWidget);
    expect(find.text('Nên tránh'), findsOneWidget);
    // Hero, three pillars, the conflicting sign and six good hours.
    expect(find.byType(ZodiacIcon), findsNWidgets(11));
  });

  testWidgets('shows harmonious signs and the next solar term', (tester) async {
    await pump(tester, LunarDayDetails(date: DateTime(2026, 12, 28)));

    expect(find.text('Thìn, Thân, Sửu'), findsOneWidget);
    expect(find.text('Tiểu hàn · 5/1/2027'), findsOneWidget);
  });

  for (final locale in ['vi', 'en']) {
    testWidgets('fits a narrow phone with large text in $locale', (
      tester,
    ) async {
      // A leap month, Tết eve and Hùng Kings cover long names and extra pills.
      for (final date in [
        DateTime(2025, 8, 1),
        DateTime(2026, 2, 16),
        DateTime(2026, 4, 26),
      ]) {
        await pump(
          tester,
          LunarDayDetails(date: date),
          locale: locale,
          size: const Size(320, 1800),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('scrolls under the home indicator but ends above it', (
    tester,
  ) async {
    const inset = 34.0;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: inset);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('vi'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LunarScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final scrollView = find.byType(SingleChildScrollView);
    expect(tester.getBottomLeft(scrollView).dy, 844);

    await tester.drag(scrollView, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(AppCard).last).dy,
      lessThanOrEqualTo(844 - inset),
    );
  });

  testWidgets('week numbers are opt-in on the grid', (tester) async {
    Widget grid({required bool extras}) => LunarCalendarGrid(
      focusedDay: DateTime(2026, 6, 15),
      selectedDay: DateTime(2026, 6, 15),
      firstDay: DateTime(2000),
      lastDay: DateTime(2100),
      onDaySelected: (_, _) {},
      onPageChanged: (_) {},
      showWeekNumbers: extras,
      showHolidays: extras,
    );

    // Week 25 is the only thing on the page that can add a second "25".
    await pump(tester, grid(extras: false));
    final plain = find.text('25').evaluate().length;
    await pump(tester, grid(extras: true));
    expect(find.text('25').evaluate().length, plain + 1);
  });

  // A `select` message silently renders nothing for a key it does not know.
  test('every enum value has a name in both languages', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final names = [
        for (final v in VietnamHoliday.values) l10n.lunarHolidayName(v.name),
        for (final v in AlmanacActivity.values) l10n.lunarActivityName(v.name),
        for (final v in DayOfficer.values) l10n.lunarOfficerName(v.name),
        for (final v in Zodiac.values) l10n.lunarZodiacName(v.name),
        for (final v in LunarTide.values) l10n.lunarTideName(v.name),
      ];
      expect(names, everyElement(isNotEmpty));
    }
  });
}
