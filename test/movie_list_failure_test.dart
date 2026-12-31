import 'dart:convert';
import 'dart:io';

import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/model/movie_model.dart';
import 'package:do_x/services/movie_service.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:do_x/view_model/movie/movie_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the movie list does when its server stops answering, against a server
/// on this machine that can be told to.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HttpServer server;
  var isDown = false;
  final pagesAsked = <String?>[];

  /// Twenty films a page, in the shape the Ophim API answers in.
  String listBody(int page) => jsonEncode({
    'items': [
      for (var i = 0; i < 20; i++)
        {'_id': 'p$page-$i', 'slug': 'p$page-$i', 'name': 'Film $page-$i'},
    ],
    'pagination': {'totalItems': 100},
  });

  setUpAll(() async {
    // The binding answers every request with a 400 of its own; these are meant
    // to reach the server below.
    HttpOverrides.global = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      final response = request.response;
      if (request.uri.path.contains('danh-sach')) {
        final page = request.uri.queryParameters['page'];
        pagesAsked.add(page);
        response.statusCode = isDown ? 500 : 200;
        response.headers.contentType = ContentType.json;
        if (!isDown) response.write(listBody(int.parse(page ?? '1')));
      }
      response.close();
    });

    final url = 'http://127.0.0.1:${server.port}';
    SharedPreferences.setMockInitialValues({
      'movieServers': [url],
      'movieBaseUrl': url,
      'primaryMovieServer': url,
    });
    await storageService.init();
    await movieService.discoverConfig();
  });

  tearDownAll(() => server.close(force: true));

  setUp(() {
    isDown = false;
    pagesAsked.clear();
  });

  Future<MovieViewModel> pumpViewModel(WidgetTester tester) async {
    final vm = MovieViewModel();
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            vm.setCurrentContext(context);
            return const Scaffold();
          },
        ),
      ),
    );
    await tester.runAsync(vm.retry);
    return vm;
  }

  Iterable<String> ids(List<Movie> movies) => movies.map((movie) => movie.id);

  testWidgets('a list that never arrived is an error, not an empty library', (
    tester,
  ) async {
    isDown = true;
    final vm = await pumpViewModel(tester);

    expect(vm.movies, isEmpty);
    expect(vm.hasError, isTrue);
    expect(vm.isLoading, isFalse);

    isDown = false;
    await tester.runAsync(vm.retry);

    expect(vm.hasError, isFalse);
    expect(vm.movies, hasLength(20));
  });

  testWidgets('a silent refresh that fails keeps the list on screen', (
    tester,
  ) async {
    final vm = await pumpViewModel(tester);
    await tester.runAsync(vm.loadMoreMovies);
    expect(vm.movies, hasLength(40));
    final before = ids(vm.movies).toList();

    isDown = true;
    await tester.runAsync(() => vm.loadMovies(refresh: true, silent: true));

    expect(ids(vm.movies), before);
    expect(vm.hasError, isFalse);

    // And carries on from where it had got to.
    isDown = false;
    pagesAsked.clear();
    await tester.runAsync(vm.loadMoreMovies);
    expect(pagesAsked, ['3']);
    expect(vm.movies, hasLength(60));

    // Past the toast that said so.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('switching category does not leave the old films up on failure', (
    tester,
  ) async {
    final vm = await pumpViewModel(tester);

    isDown = true;
    await tester.runAsync(() => vm.loadMovies(refresh: true));

    expect(vm.movies, isEmpty);
    expect(vm.hasError, isTrue);
  });

  testWidgets('a next page that fails waits to be asked for again', (
    tester,
  ) async {
    final vm = await pumpViewModel(tester);

    isDown = true;
    await tester.runAsync(vm.loadMoreMovies);
    expect(vm.hasLoadMoreError, isTrue);
    expect(vm.isLoadingMore, isFalse);
    expect(vm.movies, hasLength(20));

    // Scrolling about at the end of the list does not hammer the server.
    pagesAsked.clear();
    await tester.runAsync(vm.loadMoreMovies);
    expect(pagesAsked, isEmpty);

    isDown = false;
    await tester.runAsync(vm.retryLoadMore);
    expect(pagesAsked, ['2']);
    expect(vm.hasLoadMoreError, isFalse);
    expect(vm.movies, hasLength(40));
  });
}
