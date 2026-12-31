import 'package:auto_route/auto_route.dart';
import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/router/app_router.gr.dart';
import 'package:do_x/screen/lunar_screen.dart';
import 'package:do_x/services/location_service.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:do_x/utils/almanac.dart';
import 'package:do_x/utils/tide.dart';
import 'package:do_x/utils/vietnam_holidays.dart';
import 'package:do_x/view_model/main_view_model.dart';
import 'package:do_x/widgets/confetti_overlay.dart';
import 'package:do_x/widgets/lunar_calendar_grid.dart';
import 'package:do_x/widgets/lunar_day_details.dart';
import 'package:do_x/widgets/lunar_tide_card.dart';
import 'package:do_x/widgets/surface/app_button.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/zodiac_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hanoi unless told otherwise, with access granted only after asking.
class _FakeLocationService extends LocationService {
  _FakeLocationService({this.allowed = false, this.position = _hanoi});

  static const _hanoi = (21.03, 105.85);

  final bool allowed;
  final (double, double)? position;

  @override
  Future<Position?> getPositionIfAllowed() async =>
      allowed ? await getCurrentPosition() : null;

  @override
  Future<Position?> getCurrentPosition() async => switch (position) {
    (final latitude, final longitude) => Position(
      latitude: latitude,
      longitude: longitude,
      timestamp: DateTime(2026),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    ),
    null => null,
  };
}

/// The lunar page as a bottom tab next to two empty ones, hosted the way the
/// real shell hosts it.
class _TabsRouter extends RootStackRouter {
  static const _tabs = [
    LunarRoute(),
    PageRouteInfo<void>('SecondTab'),
    PageRouteInfo<void>('ThirdTab'),
  ];

  static PageInfo _emptyTab(String name) =>
      PageInfo(name, builder: (_) => const SizedBox.shrink());

  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      initial: true,
      page: PageInfo(
        'Shell',
        builder: (_) => const AutoTabsRouter(routes: _tabs),
      ),
      children: [
        AutoRoute(initial: true, path: 'lunar', page: LunarRoute.page),
        AutoRoute(path: 'second', page: _emptyTab('SecondTab')),
        AutoRoute(path: 'third', page: _emptyTab('ThirdTab')),
      ],
    ),
  ];
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await storageService.init();
    await storageService.setTideStation(null);
  });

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
    // Hero, month and hour, the conflicting sign and six good hours.
    expect(find.byType(ZodiacIcon), findsNWidgets(10));
  });

  testWidgets('warns about big undertakings on a Tam nương day only', (
    tester,
  ) async {
    final warning = find.textContaining('kiêng khởi sự việc lớn');
    // The 22nd and 21st of the eleventh lunar month.
    await pump(tester, LunarDayDetails(date: DateTime(2026, 12, 30)));
    expect(warning, findsOneWidget);
    await pump(tester, LunarDayDetails(date: DateTime(2026, 12, 29)));
    expect(warning, findsNothing);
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

  testWidgets('names the day once and gives the hour its own tile', (
    tester,
  ) async {
    await pump(tester, LunarDayDetails(date: DateTime(2026, 12, 29)));

    expect(find.textContaining('Đinh Sửu'), findsOneWidget);
    expect(find.text('Canh Tý'), findsNWidgets(2));
    expect(find.textContaining('Bính Ngọ'), findsOneWidget);
  });

  testWidgets('the month Tết falls in names both lunar years', (tester) async {
    Future<void> next() async {
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
    }

    await pump(
      tester,
      const SizedBox(height: 1400, child: LunarScreen()),
      // The test font is wider than the real one.
      size: const Size(600, 1400),
    );
    // Walk to January 2027 from whatever month the test runs in.
    final now = DateTime.now();
    final months = (2027 - now.year) * 12 + 1 - now.month;
    for (var i = 0; i < months.abs(); i++) {
      if (months > 0) {
        await next();
      } else {
        await tester.tap(find.byIcon(Icons.chevron_left_rounded));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('Năm Bính Ngọ'), findsOneWidget);
    expect(find.textContaining('Đinh Mùi từ'), findsNothing);

    await next();
    expect(find.text('Năm Bính Ngọ'), findsOneWidget);
    expect(find.text('Đinh Mùi từ 6/2'), findsOneWidget);

    await next();
    expect(find.text('Năm Đinh Mùi'), findsOneWidget);
    expect(find.text('Năm Bính Ngọ'), findsNothing);
  });

  testWidgets('the labelled today button returns to the current month', (
    tester,
  ) async {
    await pump(
      tester,
      const SizedBox(height: 1400, child: LunarScreen()),
      size: const Size(600, 1400),
    );
    DateTime focused() => tester
        .widget<LunarCalendarGrid>(find.byType(LunarCalendarGrid))
        .focusedDay;
    final today = DateUtils.dateOnly(DateTime.now());

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(focused().month, isNot(today.month));

    await tester.tap(find.widgetWithText(AppButton, 'Hôm nay'));
    await tester.pumpAndSettle();
    expect(DateUtils.isSameDay(focused(), today), isTrue);
  });

  group('tide station', () {
    Widget card(_FakeLocationService service) => Provider<LocationService>(
      create: (_) => service,
      child: LunarTideCard(date: DateTime(2026, 12, 29)),
    );
    final myLocation = find.byIcon(Icons.my_location_rounded);

    testWidgets('waits for a tap when access was never given', (tester) async {
      await pump(tester, card(_FakeLocationService()));
      expect(find.text('Vũng Tàu'), findsOneWidget);

      await tester.tap(myLocation);
      await tester.pumpAndSettle();
      expect(find.text('Hòn Dấu (Hải Phòng)'), findsOneWidget);
      expect(find.textContaining('Gần bạn nhất'), findsOneWidget);
    });

    testWidgets('follows the user at once when access is there', (
      tester,
    ) async {
      await pump(tester, card(_FakeLocationService(allowed: true)));
      expect(find.text('Hòn Dấu (Hải Phòng)'), findsOneWidget);
    });

    testWidgets('a picked station is kept over the location', (tester) async {
      await pump(tester, card(_FakeLocationService(allowed: true)));
      await tester.tap(find.text('Hòn Dấu (Hải Phòng)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sầm Sơn'));
      await tester.pumpAndSettle();
      expect(find.text('Sầm Sơn'), findsOneWidget);
      expect(storageService.getTideStation(), TideStation.samSon.name);

      await tester.pumpWidget(const SizedBox());
      await pump(tester, card(_FakeLocationService(allowed: true)));
      expect(find.text('Sầm Sơn'), findsOneWidget);
    });

    testWidgets('says why the location was no use', (tester) async {
      await pump(tester, card(_FakeLocationService(position: null)));
      await tester.tap(myLocation);
      await tester.pumpAndSettle();
      expect(find.textContaining('Không lấy được vị trí'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pump(tester, card(_FakeLocationService(position: (35.68, 139.77))));
      await tester.tap(myLocation);
      await tester.pumpAndSettle();
      expect(find.textContaining('quá xa bờ biển'), findsOneWidget);
    });
  });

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

  testWidgets('only the first of a lunar month carries its month', (
    tester,
  ) async {
    await pump(
      tester,
      LunarCalendarGrid(
        focusedDay: DateTime(2026, 12, 15),
        selectedDay: DateTime(2026, 12, 15),
        firstDay: DateTime(2000),
        lastDay: DateTime(2100),
        onDaySelected: (_, _) {},
        onPageChanged: (_) {},
      ),
    );

    // 9/12/2026 opens the eleventh lunar month.
    expect(find.text('1/11'), findsOneWidget);
    expect(find.textContaining('/'), findsOneWidget);
    // No week column: December 2026 ends in week 53.
    expect(find.text('53'), findsNothing);
  });

  testWidgets('picking a holiday throws confetti that clears itself', (
    tester,
  ) async {
    await pump(
      tester,
      const SizedBox(height: 1400, child: LunarScreen()),
      size: const Size(600, 1400),
    );
    await tester.pumpAndSettle();
    void pick(DateTime day) => tester
        .widget<LunarCalendarGrid>(find.byType(LunarCalendarGrid))
        .onDaySelected(day, day);
    final confetti = find.byType(ConfettiOverlay);

    // An ordinary day, then a day of remembrance.
    for (final day in [DateTime(2026, 12, 29), DateTime(2026, 12, 19)]) {
      pick(day);
      await tester.pump();
      expect(confetti, findsNothing);
    }

    pick(DateTime(2027, 1, 1));
    await tester.pump();
    expect(confetti, findsOneWidget);
    await tester.pumpAndSettle();
    expect(confetti, findsNothing);
  });

  testWidgets('leaving the tab takes the confetti along', (tester) async {
    final router = _TabsRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.lightTheme,
        locale: const Locale('vi'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router.config(),
      ),
    );
    await tester.pumpAndSettle();
    final confetti = find.byType(ConfettiOverlay);
    final day = DateTime(2027, 1, 1);
    tester
        .widget<LunarCalendarGrid>(find.byType(LunarCalendarGrid))
        .onDaySelected(day, day);
    await tester.pump();
    expect(confetti, findsOneWidget);

    final tabs = router.innerRouterOf<TabsRouter>('Shell')!;
    for (final index in [1, 2, 0]) {
      tabs.setActiveIndex(index);
      await tester.pump();
      await tester.pump();
      expect(confetti, findsNothing, reason: 'on tab $index');
    }
  });

  testWidgets("today's holiday throws confetti by itself only once", (
    tester,
  ) async {
    addTearDown(() => LunarScreen.debugToday = null);
    LunarScreen.debugToday = DateTime(2027, 9, 2);
    final mainVm = MainViewModel();
    addTearDown(mainVm.dispose);
    final confetti = find.byType(ConfettiOverlay);
    Future<void> open() async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.lightTheme,
          locale: const Locale('vi'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChangeNotifierProvider.value(
            value: mainVm,
            child: const LunarScreen(),
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> comeBack() async {
      await mainVm.handleTabSwitch(LunarRoute.name);
      await tester.pump();
    }

    await open();
    expect(confetti, findsOneWidget);
    await tester.pumpAndSettle();

    await comeBack();
    expect(confetti, findsNothing);
    await open();
    expect(confetti, findsNothing);
    await tester.pumpAndSettle();

    // Asking for the day still gets it.
    await tester.tap(find.text('Hôm nay'));
    await tester.pump();
    expect(confetti, findsOneWidget);
    await tester.pumpAndSettle();

    // The app left running until the next holiday.
    LunarScreen.debugToday = DateTime(2027, 10, 20);
    await comeBack();
    expect(confetti, findsOneWidget);
    await tester.pumpAndSettle();
    await comeBack();
    expect(confetti, findsNothing);
  });

  testWidgets('a rebuild of the app does not throw the confetti again', (
    tester,
  ) async {
    late BuildContext context;
    Widget app() => MaterialApp(
      home: Builder(
        builder: (c) {
          context = c;
          return const SizedBox.shrink();
        },
      ),
    );
    await tester.pumpWidget(app());
    ConfettiOverlay.show(context);
    await tester.pump();
    final thrown = tester.state(find.byType(ConfettiOverlay));

    await tester.pumpWidget(app());

    expect(tester.state(find.byType(ConfettiOverlay)), same(thrown));
    await tester.pumpAndSettle();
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
        for (final v in TideStrength.values) l10n.lunarTideName(v.name),
      ];
      expect(names, everyElement(isNotEmpty));
    }
  });
}
