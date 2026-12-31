import 'package:do_x/constants/dimens.dart';
import 'package:do_x/l10n/app_localization_delegates.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/model/movie_model.dart';
import 'package:do_x/screen/movie/movie_detail_controller.dart';
import 'package:do_x/screen/movie/movie_detail_screen.dart';
import 'package:do_x/screen/movie/movie_player_controls.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/theme/app_theme.dart';
import 'package:do_x/view_model/movie/movie_detail_view_model.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_video_player_platform.dart';

const _stream = 'https://a.example/film.m3u8';
const _episode = MovieEpisode(name: 'Full', slug: 'full', m3u8Url: _stream);
const _server = MovieEpisodeServer(name: 'Vietsub', episodes: [_episode]);

/// A second server whose copy of the film never opens.
const _deadServer = MovieEpisodeServer(
  name: 'Dubbed',
  episodes: [
    MovieEpisode(name: 'Full', slug: 'full', m3u8Url: 'https://b.example/dead'),
  ],
);

/// A film that is simply there, with nothing asked of any server.
class _FakeDetailViewModel extends MovieDetailViewModel {
  @override
  Future<void> init(
    String movieUrl,
    String movieId, {
    Movie? initialMovie,
  }) async {}

  @override
  bool get isLoading => false;
  MovieEpisodeServer _picked = _server;
  @override
  MovieEpisodeServer? get selectedServer => _picked;
  @override
  MovieEpisode? get selectedEpisode => _picked.episodes.first;
  @override
  void switchServer(MovieEpisodeServer server) {
    _picked = server;
    notifyListeners();
  }

  @override
  MovieDetail? get detail => const MovieDetail(
    id: 'm',
    title: 'Mai',
    url: 'u',
    poster: '',
    description: '',
    servers: [_server, _deadServer],
  );
  @override
  Future<String?> getStreamUrlForMaster(String streamUrl) async => streamUrl;
  @override
  Future<void> loadNativeVideoTracks(VideoPlayerController controller) async {}
  @override
  Future<void> recordWatched(
    Movie movie, {
    String? episodeName,
    String? serverName,
    int? positionSeconds,
    bool force = false,
  }) async {}
}

/// The controls over the film leave by themselves once nobody is using them,
/// whatever brought them up.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const orientation = EventChannel('dev.letrungdo/event/orientation');
  late MockStreamHandlerEventSink rotate;
  final original = VideoPlayerPlatform.instance;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'movieServers': ['https://a.example'],
      'movieBaseUrl': 'https://a.example',
      'primaryMovieServer': 'https://a.example',
    });
    await storageService.init();
  });

  setUp(() {
    VideoPlayerPlatform.instance = FakeVideoPlayerPlatform(
      playing: {_stream},
      duration: const Duration(hours: 1),
    );
    messenger
      ..setMockMethodCallHandler(
        const MethodChannel('flutter_orientation_manager'),
        (_) async => null,
      )
      ..setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.'
        'WakelockPlusApi.toggle',
        (_) async => const StandardMessageCodec().encodeMessage([null]),
      );
  });

  tearDown(() => VideoPlayerPlatform.instance = original);

  final back = MovieDetailController();

  Future<void> pumpFilm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // In the test's own zone, whose clock is the one its events arrive on.
    messenger.setMockStreamHandler(
      orientation,
      MockStreamHandler.inline(
        onListen: (_, events) {
          rotate = events;
        },
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.darkTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider<MovieDetailViewModel>(
          create: (_) => _FakeDetailViewModel(),
          child: MovieDetailScreen(
            movieUrl: 'u',
            movieId: 'm',
            controller: back,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(VideoPlayer), findsOneWidget);
  }

  bool isUp(WidgetTester tester) =>
      tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.byType(PlayerTopBar),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity ==
      1;

  /// Nobody touches anything for longer than the controls stay.
  Future<void> leaveAlone(WidgetTester tester) async {
    await tester.pump(
      Dimens.playerControlsTimeout + const Duration(milliseconds: 100),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Lets go of the page before the test ends, and its timers with it.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('after the film starts', (tester) async {
    await pumpFilm(tester);
    expect(isUp(tester), isTrue);
    await leaveAlone(tester);
    expect(isUp(tester), isFalse);
    await close(tester);
  });

  testWidgets('after the phone is turned, either way', (tester) async {
    await pumpFilm(tester);
    await leaveAlone(tester);
    expect(isUp(tester), isFalse);

    rotate.success('landscape');
    await tester.pump();
    await tester.pump();
    expect(isUp(tester), isTrue);
    await leaveAlone(tester);
    expect(isUp(tester), isFalse, reason: 'turned to landscape');

    rotate.success('portrait');
    await tester.pump();
    await tester.pump();
    expect(isUp(tester), isTrue);
    await leaveAlone(tester);
    expect(isUp(tester), isFalse, reason: 'turned back to portrait');
    await close(tester);
  });

  testWidgets('after back leaves full screen', (tester) async {
    await pumpFilm(tester);
    rotate.success('landscape');
    await tester.pump();
    await tester.pump();
    await leaveAlone(tester);

    expect(back.handleBack(), isTrue);
    await tester.pump();
    expect(isUp(tester), isTrue);
    await leaveAlone(tester);
    expect(isUp(tester), isFalse);
    await close(tester);
  });

  testWidgets('after another server turns out to be dead', (tester) async {
    await pumpFilm(tester);
    await leaveAlone(tester);
    expect(isUp(tester), isFalse);

    // The film in hand plays on under the attempt, and under the controls it
    // brought up.
    await tester.tap(find.text('Dubbed'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(isUp(tester), isTrue);
    await leaveAlone(tester);
    expect(isUp(tester), isFalse);
    // Past the toast that says it failed.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    await close(tester);
  });

  testWidgets('with the volume slider open on a phone', (tester) async {
    await pumpFilm(tester);
    await tester.tap(find.byType(PlayerVolumeButton));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PlayerVolumePopup), findsOneWidget);

    await leaveAlone(tester);
    expect(isUp(tester), isFalse);
    expect(find.byType(PlayerVolumePopup), findsNothing);
    await close(tester);
  });

  testWidgets('but not while the volume is being dragged', (tester) async {
    await pumpFilm(tester);
    await tester.tap(find.byType(PlayerVolumeButton));
    await tester.pump(const Duration(milliseconds: 400));

    final slider = find.byType(Slider);
    final finger = await tester.startGesture(tester.getCenter(slider));
    await finger.moveBy(const Offset(0, 30));
    await tester.pump();
    await leaveAlone(tester);
    expect(isUp(tester), isTrue);

    await finger.up();
    await tester.pump();
    await leaveAlone(tester);
    expect(isUp(tester), isFalse);
    await close(tester);
  });

  testWidgets('after full screen is left with the pointer over the seek bar', (
    tester,
  ) async {
    await pumpFilm(tester);
    await tester.pump(const Duration(milliseconds: 100));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(VideoSeekBar)));
    await tester.pump();
    // Held up for as long as the pointer rests there.
    await leaveAlone(tester);
    expect(isUp(tester), isTrue);

    expect(back.handleBack(), isTrue);
    await tester.pump();
    await tester.pump();
    await leaveAlone(tester);
    expect(isUp(tester), isFalse);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
