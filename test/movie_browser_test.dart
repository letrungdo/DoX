import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/model/movie_model.dart';
import 'package:do_x/screen/movie/movie_poster_card.dart';
import 'package:do_x/screen/movie/movie_screen.dart';
import 'package:do_x/services/movie_library_service.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:do_x/utils/device_type.dart';
import 'package:do_x/view_model/movie/movie_view_model.dart';
import 'package:do_x/widgets/tv_shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The movie page's own state without the server behind it: a list, a failure
/// or a filter is simply given to it, and what the page asks for is recorded.
class _FakeMovieViewModel extends MovieViewModel {
  _FakeMovieViewModel({
    this.films = const [],
    this.failed = false,
    this.loadMoreFailed = false,
    this.states = const {},
    this.genre,
  });

  final List<Movie> films;
  final bool failed;
  final bool loadMoreFailed;
  final Map<String, MovieLibraryState> states;
  final MovieCategory? genre;

  final searches = <String>[];
  int retries = 0;
  int loadMoreRetries = 0;
  int clearedFilters = 0;
  String _query = '';
  MovieCollection _shown = MovieCollection.browse;

  @override
  // ignore: must_call_super, the real one goes to the server.
  void initData() {}

  @override
  List<Movie> get movies => films;
  @override
  bool get isLoading => false;
  @override
  bool get hasError => failed;
  @override
  bool get hasLoadMoreError => loadMoreFailed;
  @override
  int get totalMovies => 1234;
  @override
  Map<String, MovieLibraryState> get libraryStates => states;
  @override
  List<MovieCategory> get categories => const [
    MovieCategory(id: 'phim-le', name: 'Phim lẻ', path: '/phim-le'),
  ];
  @override
  MovieCategory? get selectedGenre => genre;
  @override
  bool get hasFilter => genre != null;
  @override
  String get searchQuery => _query;
  @override
  MovieCollection get collection => _shown;

  @override
  Future<void> setSearchQuery(String query) async {
    searches.add(query);
    _query = query.trim();
    notifyListeners();
  }

  @override
  void setCollection(MovieCollection collection) {
    _shown = collection;
    notifyListeners();
  }

  @override
  Future<void> retry() async => retries++;
  @override
  Future<void> retryLoadMore() async => loadMoreRetries++;
  @override
  void clearFilters() => clearedFilters++;
  @override
  Future<void> loadMoreMovies() async {}
}

List<Movie> _films(int count) => [
  for (var i = 0; i < count; i++)
    Movie(
      id: 'm$i',
      title: 'Phim $i',
      url: 'u$i',
      poster: '',
      views: '1.234.567',
      likes: '12.3K',
    ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Where the poster cache asks for a folder; it finds none and every poster
    // falls back to its stand-in.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => '.',
        );
    SharedPreferences.setMockInitialValues({
      'movieServers': ['https://a.example'],
      'movieBaseUrl': 'https://a.example',
      'primaryMovieServer': 'https://a.example',
    });
    await storageService.init();
  });

  late AppLocalizations l10n;

  Future<void> pumpPage(WidgetTester tester, MovieViewModel vm) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider<MovieViewModel>(
          create: (_) => vm,
          child: const MovieScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    l10n = AppLocalizations.of(tester.element(find.byType(MovieScreen)));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// The system's back, as Android sends it.
  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  testWidgets('a failed load offers another try and another server', (
    tester,
  ) async {
    final vm = _FakeMovieViewModel(failed: true);
    await pumpPage(tester, vm);

    expect(find.text(l10n.loadMoviesFailed), findsOneWidget);
    expect(find.text(l10n.noMoviesFound), findsNothing);
    expect(find.text(l10n.changeMovieServer), findsOneWidget);

    await tester.tap(find.text(l10n.retry));
    await settle(tester);
    expect(vm.retries, 1);
  });

  testWidgets('a filter that matches nothing can be dropped from there', (
    tester,
  ) async {
    final vm = _FakeMovieViewModel(
      genre: const MovieCategory(id: 'genre_a', name: 'A', path: '/a'),
    );
    await pumpPage(tester, vm);

    expect(find.text(l10n.noMoviesFound), findsOneWidget);
    await tester.tap(find.text(l10n.clearFilters));
    await settle(tester);
    expect(vm.clearedFilters, 1);
  });

  testWidgets('a page that failed at the end of the list can be retried', (
    tester,
  ) async {
    final vm = _FakeMovieViewModel(films: _films(4), loadMoreFailed: true);
    await pumpPage(tester, vm);

    expect(find.text(l10n.loadMoreMoviesFailed), findsOneWidget);
    await tester.tap(find.text(l10n.retry));
    await settle(tester);
    expect(vm.loadMoreRetries, 1);
  });

  testWidgets('back closes the search before it leaves the page', (
    tester,
  ) async {
    final vm = _FakeMovieViewModel(films: _films(4));
    await pumpPage(tester, vm);

    await tester.tap(find.byTooltip(l10n.searchMoviesPlaceholder));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'mai');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    // The Search key does not wait for the typing to pause.
    expect(vm.searches, ['mai']);

    await pressBack(tester);

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(vm.searches, ['mai', '']);
    expect(find.text('mai'), findsNothing);
  });

  testWidgets('the clear button is there from the first letter to the last', (
    tester,
  ) async {
    final vm = _FakeMovieViewModel(films: _films(4));
    await pumpPage(tester, vm);
    await tester.tap(find.byTooltip(l10n.searchMoviesPlaceholder));
    await settle(tester);
    expect(find.byTooltip(l10n.clearSearch), findsNothing);

    await tester.enterText(find.byType(TextField), 'm');
    await tester.pump();
    expect(find.byTooltip(l10n.clearSearch), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.clearSearch));
    await tester.pump();
    expect(find.byTooltip(l10n.clearSearch), findsNothing);
    // Cleared before the typing paused, so nothing was ever asked for.
    await tester.pump(const Duration(seconds: 1));
    expect(vm.searches, isEmpty);
  });

  testWidgets('selecting films: all, none, and back out of it', (tester) async {
    final vm = _FakeMovieViewModel(films: _films(4))
      ..setCollection(MovieCollection.watched);
    await pumpPage(tester, vm);

    await tester.longPress(find.text('Phim 0'));
    await settle(tester);
    expect(find.text(l10n.selectedCountTitle(1)), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.selectAll));
    await settle(tester);
    expect(find.text(l10n.selectedCountTitle(4)), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.unselectAll));
    await settle(tester);
    expect(find.text(l10n.selectedCountTitle(0)), findsOneWidget);
    // Nothing selected, nothing to delete.
    final delete = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.delete_outline_rounded),
        matching: find.byType(IconButton),
      ),
    );
    expect(delete.onPressed, isNull);

    await pressBack(tester);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(find.text(l10n.selectedCountTitle(0)), findsNothing);
  });

  testWidgets('the loaded count only shows while the list moves', (
    tester,
  ) async {
    final vm = _FakeMovieViewModel(films: _films(40));
    await pumpPage(tester, vm);

    double opacity() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text(l10n.movieCountStatus(40, '1234')),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;

    expect(opacity(), 0);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pump();
    expect(opacity(), 1);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    expect(opacity(), 0);
  });

  testWidgets('a poster says where it was left instead of how it is doing', (
    tester,
  ) async {
    final vm = _FakeMovieViewModel(
      films: _films(2),
      states: {
        'm0': (
          isFavorite: false,
          watchedAt: null,
          lastEpisodeName: 'Tập 12',
          lastServerName: null,
          lastPositionSeconds: 65,
        ),
      },
    );
    await pumpPage(tester, vm);

    Finder on(String title, Finder what) => find.descendant(
      of: find.ancestor(
        of: find.text(title),
        matching: find.byType(MoviePosterCard),
      ),
      matching: what,
    );
    expect(on('Phim 0', find.textContaining('Tập 12')), findsOneWidget);
    expect(on('Phim 0', find.text('1.234.567')), findsNothing);
    expect(on('Phim 1', find.text('1.234.567')), findsOneWidget);
  });

  testWidgets('a remote walks down the grid with the poster in view', (
    tester,
  ) async {
    deviceType.isTv = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() {
      deviceType.isTv = false;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
    });
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => TvShell(child: child!),
        home: ChangeNotifierProvider<MovieViewModel>(
          create: (_) => _FakeMovieViewModel(films: _films(40)),
          child: const MovieScreen(),
        ),
      ),
    );
    await settle(tester);

    Focus.of(tester.element(find.text('Phim 0'))).requestFocus();
    await settle(tester);
    for (var press = 0; press < 4; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await settle(tester);
    }

    final focused = FocusManager.instance.primaryFocus!;
    final card = focused.context!
        .findAncestorWidgetOfExactType<MoviePosterCard>();
    expect(card?.movie.id, isNot('m0'));
    final page = tester.getRect(find.byType(CustomScrollView));
    expect(page.top, lessThanOrEqualTo(focused.rect.top));
    expect(page.bottom, greaterThanOrEqualTo(focused.rect.bottom));
  });
}
