import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:do_x/widgets/chicken_month_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpList(
    WidgetTester tester,
    List<DateTime> dates, {
    bool useLunar = false,
    bool showYear = true,
    ScrollController? controller,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      locale: const Locale('vi'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ChickenMonthList<DateTime>(
          items: dates,
          dateOf: (date) => date,
          useLunar: useLunar,
          showYear: showYear,
          controller: controller,
          itemBuilder: (context, date) =>
              SizedBox(height: 100, child: Text('$date')),
        ),
      ),
    ),
  );

  testWidgets('pins the month being read and lets the next one replace it', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpList(tester, [
      for (var day = 10; day > 0; day--) DateTime(2026, 6, day),
      for (var day = 10; day > 0; day--) DateTime(2026, 5, day),
    ], controller: controller);

    final june = find.text('Tháng 6/2026');
    final may = find.text('Tháng 5/2026');
    final pinnedTop = tester.getTopLeft(june).dy;

    controller.jumpTo(500);
    await tester.pump();
    expect(tester.getTopLeft(june).dy, pinnedTop);

    controller.jumpTo(1400);
    await tester.pump();
    expect(june.hitTestable(), findsNothing);
    expect(tester.getTopLeft(may).dy, pinnedTop);
  });

  testWidgets('leaves the year out of a single-year list', (tester) async {
    await pumpList(
      tester,
      [DateTime(2025, 8, 1), DateTime(2025, 7, 10)],
      useLunar: true,
      showYear: false,
    );

    expect(find.text('Tháng 6 (nhuận)'), findsOneWidget);
    expect(find.text('Tháng 6'), findsOneWidget);
  });

  testWidgets('merges a month whose items are not contiguous', (tester) async {
    await pumpList(tester, [
      DateTime(2026, 5, 20),
      DateTime(2026, 6, 1),
      DateTime(2026, 5, 10),
    ]);

    expect(find.text('Tháng 5/2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Tháng 6/2026')).dy,
      lessThan(tester.getTopLeft(find.text('Tháng 5/2026')).dy),
    );
  });

  testWidgets('keeps a lunar leap month apart from the ordinary one', (
    tester,
  ) async {
    // 2025 has a leap 6th lunar month, starting on 25 July.
    await pumpList(tester, [
      DateTime(2025, 8, 1),
      DateTime(2025, 7, 10),
    ], useLunar: true);

    expect(find.text('Tháng 6 (nhuận)/2025'), findsOneWidget);
    expect(find.text('Tháng 6/2025'), findsOneWidget);
  });
}
