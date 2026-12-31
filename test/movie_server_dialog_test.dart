import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/screen/movie/movie_server_dialog.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const servers = ['https://a.example', 'https://b.example'];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'movieServers': servers,
      'movieBaseUrl': servers.first,
      'primaryMovieServer': servers.first,
    });
    await storageService.init();
  });

  // The preferences are read once for the whole run, so a deleted server has
  // to be put back.
  setUp(() => storageService.setMovieServers([...servers]));

  late AppLocalizations l10n;

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: MovieServerDialog(onServerChanged: () {})),
      ),
    );
    await tester.pumpAndSettle();
    l10n = AppLocalizations.of(tester.element(find.byType(MovieServerDialog)));
  }

  testWidgets('a server is only deleted once that is confirmed', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byTooltip(l10n.deleteMovieServer));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(storageService.getMovieServers(), servers);

    await tester.tap(find.byTooltip(l10n.deleteMovieServer));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.delete));
    await tester.pumpAndSettle();
    expect(storageService.getMovieServers(), [servers.first]);
  });

  testWidgets('an address that is not one is refused under the field', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip(l10n.addMovieServerUrl));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ftp://c.example');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(find.text(l10n.invalidMovieServerUrl), findsOneWidget);
    expect(storageService.getMovieServers(), servers);

    await tester.enterText(find.byType(TextField), 'c.example');
    await tester.pumpAndSettle();
    expect(find.text(l10n.invalidMovieServerUrl), findsNothing);
  });
}
