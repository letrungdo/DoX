import 'dart:convert';

import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/screen/tv/tv_screen.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:do_x/view_model/tv/tv_view_model.dart';
import 'package:do_x/widgets/surface/app_chip.dart';
import 'package:do_x/widgets/tv_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Enough channels that the grid is taller than the viewport and can be
/// scrolled, in the shape the `tv_channels` table hands them over in.
String _storedChannels() => jsonEncode([
  for (var i = 1; i <= 60; i++)
    {
      'country_code': 'VN',
      'slug': 'channel$i',
      'name': 'Channel $i',
      'url': 'https://example.com/$i/index.m3u8',
      'logo': null,
      'categories': [if (i <= 50) 'General' else 'Sports'],
      'quality': null,
      'is_geo_blocked': false,
      'is_intermittent': false,
      'headers': <String, String>{},
      'sort_order': i - 1,
    },
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await storageService.init();
    // In the preferences: file I/O never finishes on a widget test's clock.
    storageService.debugSetTvPlaylistDirectory(null);
  });

  setUp(() async {
    // Seeded as a fresh copy so the page has its channels without a network
    // round trip, which is the state the test is about.
    await storageService.setTvPlaylist('vn', _storedChannels());
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => TvShell(child: child!),
        home: ChangeNotifierProvider(
          create: (_) => TvViewModel(),
          child: const TvScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the search box stays put while the grid scrolls', (
    tester,
  ) async {
    await pumpPage(tester);

    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(find.text('Channel 1'), findsOneWidget);
    final restingAt = tester.getTopLeft(field);

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -600),
      1000,
    );
    await tester.pumpAndSettle();

    // The grid moved on and the box did not: it is how anyone reaches a
    // channel in a list this long, so it cannot scroll away with the rows.
    expect(find.text('Channel 1'), findsNothing);
    expect(field, findsOneWidget);
    expect(tester.getTopLeft(field), restingAt);
  });

  testWidgets('typing in it filters the grid underneath', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextField), 'Channel 42');
    await tester.pumpAndSettle();

    // Scoped to the grid: the words are in the box the user just typed them
    // into as well, and that match says nothing about the filter.
    Finder inGrid(String name) => find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.text(name),
    );
    expect(inGrid('Channel 42'), findsOneWidget);
    expect(inGrid('Channel 1'), findsNothing);
  });

  Finder chip(String label) => find.widgetWithText(AppChip, label);

  testWidgets('the categories stay in reach, and picking one starts its list '
      'from the top', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpPage(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(TvScreen)));

    // In line with the cards and the box, not with a margin of its own.
    expect(
      tester.getTopLeft(chip(l10n.all)).dx,
      tester.getTopLeft(find.byType(TextField)).dx,
    );

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -600),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Channel 1'), findsNothing);

    await tester.tap(chip(l10n.tvCategoryGeneral));
    await tester.pumpAndSettle();
    expect(find.text('Channel 1'), findsOneWidget);
  });

  testWidgets('a search that finds nothing in a category offers the rest', (
    tester,
  ) async {
    await pumpPage(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(TvScreen)));

    await tester.tap(chip(l10n.tvCategorySports));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Channel 42');
    await tester.pumpAndSettle();
    expect(find.text(l10n.tvNoResults), findsOneWidget);

    await tester.tap(find.text(l10n.tvSearchAllGroups));
    await tester.pumpAndSettle();
    expect(find.text(l10n.tvNoResults), findsNothing);
    expect(
      find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.text('Channel 42'),
      ),
      findsOneWidget,
    );
  });
}
