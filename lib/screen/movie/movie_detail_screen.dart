import 'dart:async';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/model/movie_model.dart';
import 'package:do_x/router/app_router.gr.dart';
import 'package:do_x/screen/core/screen_state.dart';
import 'package:do_x/screen/movie/movie_detail_body.dart';
import 'package:do_x/screen/movie/movie_detail_controller.dart';
import 'package:do_x/screen/movie/movie_player_controls.dart';
import 'package:do_x/screen/movie/movie_player_layout.dart';
import 'package:do_x/screen/movie/movie_settings_sheet.dart';
import 'package:do_x/screen/movie/movie_thumbnail_track.dart';
import 'package:do_x/services/movie_service.dart';
import 'package:do_x/utils/device_type.dart';
import 'package:do_x/utils/logger.dart';
import 'package:do_x/view_model/movie/movie_detail_view_model.dart';
import 'package:do_x/widgets/app_bar/app_bar_base.dart';
import 'package:do_x/widgets/app_scaffold.dart';
import 'package:do_x/widgets/dialog/app_modal.dart';
import 'package:do_x/widgets/focusable_tap.dart';
import 'package:do_x/widgets/loading.dart';
import 'package:do_x/widgets/surface/app_button.dart';
import 'package:do_x/widgets/player_controls_focus.dart';
import 'package:do_x/widgets/tv_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_orientation_manager/flutter_orientation_manager.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// How long playback may report itself as playing without the position moving
/// before the player is treated as wedged and rebuilt.
const _stallLimit = Duration(seconds: 12);

/// How long playback must run cleanly before the stall budget is handed back,
/// so a film that hiccups once an hour never runs out of retries.
const _healthyRunToForgiveStalls = Duration(seconds: 30);

/// Rebuild attempts for one wedged stream before the user is asked to retry.
const _maxRecoveryAttempts = 3;

/// How often the position is written to the watch history while a film runs.
/// Pausing, switching episode and leaving the page save it on the spot, so
/// this only bounds what a crash can lose.
const _progressSaveInterval = Duration(seconds: 30);

/// The least time between two seeks while the timeline is dragged without a
/// thumbnail track, where the picture itself is the preview.
const _dragSeekInterval = Duration(milliseconds: 200);

/// How long a drag seek is waited on before it is given up on. A wedged
/// stream may never answer one, and a drag still waiting would keep the stall
/// watchdog — which stands aside while the timeline is held — off for good.
const _dragSeekTimeout = Duration(seconds: 2);

@RoutePage()
class MovieDetailScreen extends StatefulScreen implements AutoRouteWrapper {
  final String movieUrl;
  final String movieId;
  final Movie? initialMovie;

  /// Rendered inside the YouTube-style overlay of `MovieScreen` instead of as a
  /// route of its own: no [Scaffold] chrome, and the layout collapses towards a
  /// mini player as [minimizeProgress] goes to 0.
  final bool embedded;

  /// 1 = fully expanded page, 0 = mini player bar. Only used when [embedded],
  /// and only when [minimizeAnimation] is not given.
  final double minimizeProgress;

  /// [minimizeProgress] as it moves. The host hands its overlay animation in
  /// so a drag or a snap re-lays only the pieces that change size, instead of
  /// rebuilding the whole page on every frame of it.
  final Animation<double>? minimizeAnimation;

  final ValueChanged<bool>? onFullScreenChanged;
  final MovieDetailController? controller;

  /// Embedded mode never pushes a route for a related movie; the host swaps the
  /// movie it is showing instead.
  final ValueChanged<Movie>? onRelatedMovieTap;
  final VoidCallback? onClose;
  final VoidCallback? onMinimize;
  final GestureDragStartCallback? onPlayerDragStart;
  final GestureDragUpdateCallback? onPlayerDragUpdate;
  final GestureDragEndCallback? onPlayerDragEnd;

  const MovieDetailScreen({
    super.key,
    required this.movieUrl,
    required this.movieId,
    this.initialMovie,
    this.embedded = false,
    this.minimizeProgress = 1,
    this.minimizeAnimation,
    this.onFullScreenChanged,
    this.controller,
    this.onRelatedMovieTap,
    this.onClose,
    this.onMinimize,
    this.onPlayerDragStart,
    this.onPlayerDragUpdate,
    this.onPlayerDragEnd,
  });

  @override
  Widget wrappedRoute(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovieDetailViewModel(),
      child: this,
    );
  }

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState
    extends ScreenState<MovieDetailScreen, MovieDetailViewModel> {
  late MovieDetailViewModel _vm;
  VideoPlayerController? _videoController;
  bool _isPlaying = false;
  bool _isFullScreen = false;
  double _playbackSpeed = 1.0;
  double _volume = 1.0;
  double _lastAudibleVolume = 1.0;
  bool _showVolumeControl = false;
  bool _showControls = true;
  Timer? _controlsTimer;
  Timer? _progressTimer;
  StreamSubscription<Orientation>? _orientationSubscription;
  final FocusNode _videoFocusNode = FocusNode(debugLabel: 'movie-video');

  /// The button that loads the stream again when it would not open.
  final FocusNode _loadStreamFocusNode = FocusNode(
    debugLabel: 'movie-load-stream',
  );

  /// The two control bars, named so the remote can be handed to them: they sit
  /// inside the video's own focus node, where directional traversal has no way
  /// to find them. See [PlayerControlsFocus].
  final FocusScopeNode _topControlsScope = FocusScopeNode(
    debugLabel: 'movie-top-controls',
  );
  final FocusScopeNode _bottomControlsScope = FocusScopeNode(
    debugLabel: 'movie-bottom-controls',
  );

  /// Whether the remote is resting on one of the control bars.
  bool get _controlsHaveFocus =>
      _topControlsScope.hasFocus || _bottomControlsScope.hasFocus;

  /// The seek bar as a control the remote can stand on. Scrubbing with a D-pad
  /// is a pending position the arrows move and OK commits, so the film does
  /// not re-buffer on every press of the key.
  final FocusNode _timelineFocusNode = FocusNode(debugLabel: 'movie-timeline');

  /// The episode grid laid over the picture in full screen, and the remote's
  /// place inside it.
  final FocusScopeNode _episodeOverlayScope = FocusScopeNode(
    debugLabel: 'movie-episode-overlay',
  );
  final FocusNode _currentEpisodeFocusNode = FocusNode(
    debugLabel: 'movie-episode-current',
  );
  final ScrollController _episodeOverlayController = ScrollController();
  bool _showEpisodeOverlay = false;

  /// How many times the arrow being held has repeated, so a long press seeks
  /// further per step than a tap does.
  int _seekRepeatCount = 0;

  /// Anchors the volume popup to the volume button, whatever the bar layout is.
  final LayerLink _volumeButtonLink = LayerLink();
  VoidCallback? _videoValueListener;
  int _controllerGeneration = 0;

  /// Bumped whenever the viewer (or auto-next) asks for something else to play.
  /// Whatever was still loading or recovering for an older request finds it
  /// moved on and gives way.
  int _playRequest = 0;

  /// What the live controller is playing. The selection moves on as soon as
  /// another episode is asked for, while this one still runs — its position
  /// must not be saved under the new name.
  String? _playingEpisodeName;
  String? _playingServerName;

  bool _isSpeedBoosted = false;
  Offset? _doubleTapPosition;

  /// The ±seconds badges of a double tap or a held arrow. Notifiers rather
  /// than state: they change on every press, and only the badges read them.
  final _skipForward = ValueNotifier<int>(0);
  final _skipBackward = ValueNotifier<int>(0);
  late final Listenable _skipBadges = Listenable.merge([
    _skipForward,
    _skipBackward,
  ]);
  Timer? _skipForwardTimer;
  Timer? _skipBackwardTimer;

  /// The pointer or the remote on the timeline. It moves at pointer rate while
  /// dragging or hovering, so only the bar, the preview and the clock follow
  /// it — never the page around them.
  final _timeline = ValueNotifier<_TimelineState>(const _TimelineState());
  late final Listenable _timelineBar = Listenable.merge([
    _timeline,
    _timelineFocusNode,
  ]);
  bool get _isDragging => _timeline.value.isDragging;
  bool get _isTimelineHovering => _timeline.value.isHovering;
  bool get _isScrubbing => _timeline.value.isScrubbing;
  Duration get _dragPosition => _timeline.value.position;
  bool _resumeAfterDrag = false;

  /// Bumped by every drag that starts, so the end of one that is still
  /// waiting on its seek cannot close a newer one.
  int _dragGeneration = 0;

  /// The latest drag position still to be sought to, and whether a seek is
  /// already running — see [_requestDragSeek].
  Duration? _pendingDragSeek;
  bool _isDragSeekRunning = false;

  bool _isRotationLocked = false;
  bool _isPlayPauseKeyDown = false;
  Timer? _playPauseLongPressTimer;

  /// Every key that means "play/pause" on the hardware the player runs on: the
  /// space bar on a desktop keyboard, the OK button of a TV remote (which
  /// arrives as `select`, or as a game-pad button on some boxes), and the
  /// dedicated transport key when the remote has one.
  static final _playPauseKeys = <LogicalKeyboardKey>{
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.gameButtonA,
    LogicalKeyboardKey.mediaPlayPause,
  };
  Timer? _volumeHideTimer;

  /// Full screen only: `true` crops the video to cover the whole screen,
  /// `false` keeps the whole frame visible. Toggled by the button or a pinch.
  bool _isVideoCover = false;

  /// Where a jump just sent the film, shown by the clock until the player's
  /// own position catches up.
  final _virtualSeek = ValueNotifier<Duration?>(null);
  Timer? _virtualSeekTimer;

  /// Settles a remote's scrub once the arrows have rested — see [_scrubBy].
  Timer? _scrubCommitTimer;

  /// True while the platform player is refilling its buffer. Without this the
  /// frame simply freezes and a normal stall is indistinguishable from a dead
  /// player. Only the spinner listens to it.
  final _buffering = ValueNotifier<bool>(false);

  /// Whether the control overlay has finished fading out. Once it has, the
  /// hidden bar stops following the film — see [_controlsIdle].
  bool _controlsFadedOut = false;

  /// Hidden and done fading: nothing of the overlay is visible, so it neither
  /// ticks nor follows the controller until it is shown again.
  bool get _controlsIdle => !_showControls && _controlsFadedOut;

  /// The detail body as last built, and what it was built from. The player
  /// rebuilds this State for every control it shows or hides; the body only
  /// changes with the film, the server or the episode.
  Widget? _detailBody;
  Object? _detailBodyKey;

  /// The stream the current controller was built from, so a stall can be
  /// recovered by rebuilding it at the position playback died at.
  String? _currentStreamUrl;

  /// Playback watchdog. An HLS stream that errors or stalls mid-play leaves the
  /// platform player wedged: the frame stops, `isPlaying` stays true and
  /// nothing ever recovers, which is why the app had to be killed.
  Timer? _watchdogTimer;
  Duration _watchdogPosition = Duration.zero;
  int _stalledSeconds = 0;
  int _healthySeconds = 0;
  int _recoveryAttempts = 0;
  bool _isRecovering = false;

  /// Guards every call into the orientation plugin: forcing landscape on the
  /// way into full screen, resetting on the way out, the rotation lock in the
  /// settings sheet and the listener that follows the device. A television
  /// answers no to this, so none of them run there.
  bool get _supportsOrientationManager => deviceType.canDriveOrientation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vm = context.read<MovieDetailViewModel>();
  }

  @override
  void initState() {
    super.initState();
    logger.d('MovieDetailScreen: initState');
    widget.controller?.attach(_handleBackPress);
    _initOrientationListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A television too: the set has nothing but the picture to show, and a
      // film boxed into the top of a page is the one shape a ten-foot screen
      // has no use for.
      final shouldAutoEnterFullScreen =
          deviceType.isTv ||
          kIsWeb ||
          defaultTargetPlatform == TargetPlatform.macOS;
      if (mounted && shouldAutoEnterFullScreen) _enterFullScreen();
    });
  }

  @override
  void initData() async {
    await _vm.init(
      widget.movieUrl,
      widget.movieId,
      initialMovie: widget.initialMovie,
    );
    if (!mounted) return;
    if (_shouldAutoPlay) _playEpisode(_vm.selectedEpisode!);
    super.initData();
  }

  /// Whether the episode the page settled on should start by itself. It
  /// always should: the page exists to play the film.
  bool get _shouldAutoPlay =>
      _vm.selectedEpisode != null && _videoController == null;

  void _initOrientationListener() {
    if (!_supportsOrientationManager) return;
    _orientationSubscription = FlutterOrientationManager.orientationStream
        .listen((orientation) {
          if (!mounted || _isRotationLocked) return;
          if (orientation == Orientation.landscape && !_isFullScreen) {
            if (_videoController?.value.isInitialized == true) {
              _enterFullScreen();
            }
          } else if (orientation == Orientation.portrait && _isFullScreen) {
            _exitFullScreen();
          }
        });
  }

  @override
  void didUpdateWidget(MovieDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(_handleBackPress);
      widget.controller?.attach(_handleBackPress);
    }
    if (oldWidget.movieId != widget.movieId ||
        oldWidget.movieUrl != widget.movieUrl) {
      _playRequest++;
      unawaited(_detachAndDisposeController());
      () async {
        await _vm.init(
          widget.movieUrl,
          widget.movieId,
          initialMovie: widget.initialMovie,
        );
        if (!mounted) return;
        if (_shouldAutoPlay) _playEpisode(_vm.selectedEpisode!);
      }();
    }
  }

  @override
  void dispose() {
    logger.d('MovieDetailScreen: dispose');
    widget.controller?.detach(_handleBackPress);
    _controllerGeneration++;
    final controller = _videoController;
    final listener = _videoValueListener;
    _videoController = null;
    _videoValueListener = null;
    if (controller != null) {
      if (controller.value.isInitialized) {
        final position = controller.value.position.inSeconds;
        logger.d('MovieDetailScreen: Saving final position $position');
        unawaited(_recordWatched(positionSeconds: position));
      }
      if (listener != null) controller.removeListener(listener);
      unawaited(controller.dispose());
    }
    _controlsTimer?.cancel();
    _playPauseLongPressTimer?.cancel();
    _volumeHideTimer?.cancel();
    _skipForwardTimer?.cancel();
    _skipBackwardTimer?.cancel();
    _virtualSeekTimer?.cancel();
    _scrubCommitTimer?.cancel();
    _orientationSubscription?.cancel();
    _skipForward.dispose();
    _skipBackward.dispose();
    _timeline.dispose();
    _virtualSeek.dispose();
    _buffering.dispose();
    _videoFocusNode.dispose();
    _loadStreamFocusNode.dispose();
    _topControlsScope.dispose();
    _bottomControlsScope.dispose();
    _timelineFocusNode.dispose();
    _episodeOverlayScope.dispose();
    _currentEpisodeFocusNode.dispose();
    _episodeOverlayController.dispose();
    _progressTimer?.cancel();
    _watchdogTimer?.cancel();
    // Unconditionally, not through [_setWakelock]: the page may be leaving
    // mid-film, and a screen held awake by a player that no longer exists is
    // never switched off again.
    unawaited(WakelockPlus.disable());

    // Reset everything to normal
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (_supportsOrientationManager) {
      FlutterOrientationManager.enableAutoRotation();
    }

    super.dispose();
  }

  Future<void> _refreshDetail() async {
    final hadDetail = _vm.detail != null;
    await _vm.init(
      widget.movieUrl,
      widget.movieId,
      initialMovie: widget.initialMovie,
    );
    if (!mounted || hadDetail) return;
    // The first load had failed, so nothing has started the film yet.
    if (_shouldAutoPlay) unawaited(_playEpisode(_vm.selectedEpisode!));
  }

  Future<void> _recordWatched({int? positionSeconds}) async {
    final movie = _vm.getLibraryMovie(
      widget.movieId,
      widget.movieUrl,
      widget.initialMovie,
    );
    await _vm.recordWatched(
      movie,
      episodeName: _playingEpisodeName,
      serverName: _playingServerName,
      positionSeconds: positionSeconds,
    );
  }

  /// Holds the screen awake while the film runs, and hands it back the moment
  /// it stops. A player is the one page that has to: nothing is being touched
  /// for two hours, so the display would otherwise time out mid-scene.
  Future<void> _setWakelock(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } on Object catch (error) {
      // A platform that has no such switch is not a reason to fail playback.
      logger.d('MovieDetailScreen: wakelock unavailable ($error)');
    }
  }

  void _startProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(_progressSaveInterval, (timer) {
      if (_isPlaying) {
        final position = _videoController?.value.position.inSeconds;
        if (position != null) {
          unawaited(_recordWatched(positionSeconds: position));
        }
      }
    });
  }

  Future<void> _toggleFavorite() async {
    final l10n = AppLocalizations.of(context);
    final movie = _vm.getLibraryMovie(
      widget.movieId,
      widget.movieUrl,
      widget.initialMovie,
    );
    try {
      await _vm.toggleFavorite(movie);
    } catch (error) {
      if (mounted) {
        context.showToast(l10n.updateFavoriteFailed, isError: true);
      }
    }
  }

  /// Builds a controller for [url] and hands the screen over to it. Returns
  /// whether it came up; [isRecovery] keeps the retry budget of the stream that
  /// wedged instead of starting a fresh one.
  Future<bool> _initVideoPlayer(
    String url, {
    Duration? seekTo,
    bool isRecovery = false,
  }) async {
    final generation = ++_controllerGeneration;
    final l10n = AppLocalizations.of(context);
    final episodeName = isRecovery
        ? _playingEpisodeName
        : _vm.selectedEpisode?.name;
    final serverName = isRecovery
        ? _playingServerName
        : _vm.selectedServer?.name;

    // Cancel progress timer before switching controllers
    _progressTimer?.cancel();
    _watchdogTimer?.cancel();
    _currentStreamUrl = url;
    if (!isRecovery) _recoveryAttempts = 0;

    _vm.setStreamLoading(true);
    // A television's full screen opens on the bare picture, and a stream
    // starting there — the first, or the next episode — keeps it bare; the
    // first press brings the bar up.
    setState(() => _showControls = !(deviceType.isTv && _isFullScreen));
    _timeline.value = _timeline.value.copyWith(isHovering: false);

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(url),
      httpHeaders: {'Referer': '${movieService.effectiveBaseUrl}/'},
    );

    try {
      // Initialize the NEW controller before disposing the OLD one for a smoother transition
      await controller.initialize();

      if (!mounted || generation != _controllerGeneration) {
        await controller.dispose();
        return false;
      }

      await controller.setPlaybackSpeed(_playbackSpeed);
      await controller.setVolume(_volume);

      Duration? initialSeek = seekTo;
      initialSeek ??= resumePositionFor(
        _vm.savedPosition(
          widget.movieId,
          episodeName: episodeName,
          serverName: serverName,
        ),
        controller.value.duration,
      );

      // Seek and play go out together. Awaiting the seek first made the
      // platform player fill its buffer at the target and only then start,
      // which is what made resuming a saved position sit still for seconds.
      final seek = initialSeek == null ? null : controller.seekTo(initialSeek);
      final play = controller.play();
      if (initialSeek != null && !isRecovery && seekTo == null && mounted) {
        context.showToast(l10n.resumePlayback(formatDuration(initialSeek)));
      }
      await Future.wait([?seek, play]);

      if (!mounted || generation != _controllerGeneration) {
        await controller.dispose();
        return false;
      }

      // Now dispose the old controller
      final oldController = _videoController;
      final oldListener = _videoValueListener;
      if (oldController != null) {
        if (oldListener != null) oldController.removeListener(oldListener);
        // We don't await disposal to avoid blocking the UI thread
        unawaited(oldController.dispose());
      }

      // The end is reported several times over, and only the first may move on:
      // each further one would skip another episode.
      var hasAdvanced = false;

      void videoValueListener() {
        if (!mounted ||
            generation != _controllerGeneration ||
            !identical(_videoController, controller)) {
          return;
        }

        // A stream that drops mid-play surfaces here and nowhere else; left
        // alone the frame just freezes for good.
        if (controller.value.hasError) {
          logger.e(
            'MovieDetailScreen: playback error '
            '${controller.value.errorDescription}',
          );
          unawaited(_recoverPlayback());
          return;
        }

        _buffering.value = controller.value.isBuffering;

        // Auto play next episode when current one ends
        final duration = controller.value.duration;
        final position = controller.value.position;
        final isPlaying = controller.value.isPlaying;
        final hasEnded =
            duration > Duration.zero && position >= duration && !isPlaying;
        if (hasEnded && (hasAdvanced || _hasNextEpisode)) {
          if (!hasAdvanced) {
            hasAdvanced = true;
            _playNextEpisode();
          }
          return;
        }
        // Played again from an earlier point: its end counts once more.
        if (isPlaying && position < duration) hasAdvanced = false;

        if (isPlaying != _isPlaying) {
          setState(() => _isPlaying = isPlaying);
          unawaited(_setWakelock(isPlaying));
          if (isPlaying) {
            _startControlsTimer();
            _startProgressTimer();
          } else {
            _progressTimer?.cancel();
            // Save progress immediately on pause
            final position = controller.value.position.inSeconds;
            unawaited(_recordWatched(positionSeconds: position));
          }
        }
      }

      setState(() {
        _videoController = controller;
        _videoValueListener = videoValueListener;
        _playingEpisodeName = episodeName;
        _playingServerName = serverName;
        _isPlaying = true;
      });
      _buffering.value = controller.value.isBuffering;
      _vm.setStreamLoading(false);
      unawaited(_setWakelock(true));
      controller.addListener(videoValueListener);
      _startControlsTimer();
      if (deviceType.isTv && !_isFullScreen) {
        _enterFullScreen();
      }
      _startProgressTimer();
      _startWatchdog();
      unawaited(_recordWatched(positionSeconds: initialSeek?.inSeconds ?? 0));
      // Off the critical path: playback is already running, the quality menu
      // just fills in behind it.
      unawaited(_vm.loadNativeVideoTracks(controller));
      return true;
    } catch (e) {
      // Not awaited: a controller whose creation threw never finishes
      // disposing — it waits on the very creation that failed — and the
      // spinner, the message and the retry below would wait with it.
      unawaited(controller.dispose());
      if (!mounted || generation != _controllerGeneration) return false;
      _vm.setStreamLoading(false);
      // The film this one was to replace may still be running, under the
      // controls the attempt brought up.
      if (_videoController?.value.isPlaying ?? false) _startControlsTimer();
      // A failed recovery attempt is reported by the retry that gives up, not
      // by every round of it.
      if (!isRecovery) {
        context.showToast(l10n.videoStreamError, isError: true);
      }
      return false;
    }
  }

  /// Watches the position while playback claims to be running. A wedged HLS
  /// stream keeps `isPlaying` true forever without advancing, so the position
  /// standing still is the only signal there is.
  void _startWatchdog() {
    _watchdogTimer?.cancel();
    _watchdogPosition = _videoController?.value.position ?? Duration.zero;
    _stalledSeconds = 0;
    _healthySeconds = 0;
    _watchdogTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _tickWatchdog(),
    );
  }

  void _tickWatchdog() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;
    if (_isRecovering || _isDragging) return;

    final value = controller.value;
    // A pause, a manual seek or the end of the episode are not stalls.
    if (!value.isPlaying || value.position != _watchdogPosition) {
      if (value.isPlaying && value.position > _watchdogPosition) {
        _healthySeconds++;
        if (_healthySeconds >= _healthyRunToForgiveStalls.inSeconds) {
          _recoveryAttempts = 0;
          _healthySeconds = 0;
        }
      }
      _stalledSeconds = 0;
      _watchdogPosition = value.position;
      return;
    }

    _healthySeconds = 0;
    _stalledSeconds++;
    if (_stalledSeconds >= _stallLimit.inSeconds) {
      logger.d('MovieDetailScreen: playback stalled at ${value.position}');
      unawaited(_recoverPlayback());
    }
  }

  /// Rebuilds the player on the same stream at the position it died at, which
  /// is what the user used to have to kill the app to get. After
  /// [_maxRecoveryAttempts] it hands the stream back to the retry button.
  Future<void> _recoverPlayback() async {
    final url = _currentStreamUrl;
    final controller = _videoController;
    if (_isRecovering || url == null || controller == null || !mounted) return;

    final l10n = AppLocalizations.of(context);
    _watchdogTimer?.cancel();
    _progressTimer?.cancel();
    // An errored controller has had its value replaced, position included, so
    // the watchdog's last reading is where the film really was.
    final resumeFrom = controller.value.hasError
        ? _watchdogPosition
        : controller.value.position;
    final request = _playRequest;
    if (resumeFrom > Duration.zero) {
      unawaited(_recordWatched(positionSeconds: resumeFrom.inSeconds));
    }

    _isRecovering = true;
    try {
      while (mounted && _recoveryAttempts < _maxRecoveryAttempts) {
        // Backing off matters: a stream that dropped because the host is
        // rate-limiting comes back only if we stop hammering it.
        if (_recoveryAttempts > 0) {
          await Future.delayed(Duration(seconds: _recoveryAttempts));
          if (!mounted || request != _playRequest) return;
        }
        _recoveryAttempts++;
        if (await _initVideoPlayer(url, seekTo: resumeFrom, isRecovery: true)) {
          return;
        }
        // Not a failure: something else was picked meanwhile, and retrying the
        // old stream would take the player back from it.
        if (request != _playRequest) return;
      }
      if (!mounted) return;
      await _detachAndDisposeController();
      if (!mounted) return;
      context.showToast(l10n.videoStreamError, isError: true);
    } finally {
      _isRecovering = false;
    }
  }

  Future<void> _detachAndDisposeController() async {
    _controllerGeneration++;
    _watchdogTimer?.cancel();
    _progressTimer?.cancel();
    final controller = _videoController;
    final listener = _videoValueListener;
    if (controller == null) return;

    unawaited(_setWakelock(false));
    if (mounted) {
      setState(() {
        _videoController = null;
        _videoValueListener = null;
        _isPlaying = false;
      });
      _buffering.value = false;
      _timeline.value = _timeline.value.copyWith(isHovering: false);
      if (listener != null) {
        controller.removeListener(listener);
      }
      await WidgetsBinding.instance.endOfFrame;
    }
    await controller.dispose();
  }

  Future<void> _switchQuality(String quality) async {
    if (quality == _vm.selectedQuality || _vm.masterStreamUrl == null) return;
    final controller = _videoController;

    // video_player 2.14.0 can override the track on the running player, so the
    // picture changes where it is instead of tearing the controller down and
    // buffering the whole stream again from the current position.
    if (controller != null &&
        controller.value.isInitialized &&
        _vm.canSwitchQualityInPlace) {
      final l10n = AppLocalizations.of(context);
      try {
        await controller.selectVideoTrack(_vm.nativeTrackFor(quality));
        _vm.setSelectedQuality(quality);
        return;
      } catch (error, stackTrace) {
        logger.e(
          'MovieDetailScreen: in-place quality switch failed',
          error: error,
          stackTrace: stackTrace,
        );
        if (mounted) context.showToast(l10n.videoStreamError, isError: true);
        return;
      }
    }

    final targetUrl = _vm.qualityUrlFor(quality);
    if (targetUrl == null) return;
    final currentPos = _videoController?.value.position;
    _vm.setSelectedQuality(quality);
    _playRequest++;
    await _initVideoPlayer(targetUrl, seekTo: currentPos);
  }

  Future<void> _switchServer(MovieEpisodeServer server) async {
    final currentPos = _videoController?.value.position;
    final currentEpisodeName = _vm.selectedEpisode?.name;

    _vm.switchServer(server);

    if (_vm.selectedEpisode != null) {
      final shouldSeek = _vm.selectedEpisode?.name == currentEpisodeName;
      await _playEpisode(
        _vm.selectedEpisode!,
        seekTo: shouldSeek ? currentPos : null,
      );
    }
  }

  bool get _hasNextEpisode => _vm.hasNextEpisode;

  bool get _hasPreviousEpisode => _vm.hasPreviousEpisode;

  void _playNextEpisode() {
    final next = _vm.nextEpisode;
    if (next != null) {
      _playEpisode(next);
    }
  }

  void _playPreviousEpisode() {
    final prev = _vm.previousEpisode;
    if (prev != null) {
      _playEpisode(prev);
    }
  }

  Future<void> _playEpisode(MovieEpisode episode, {Duration? seekTo}) async {
    final request = ++_playRequest;
    final playing = _videoController?.value;
    if (playing != null && playing.isInitialized) {
      unawaited(_recordWatched(positionSeconds: playing.position.inSeconds));
    }
    final streamUrl = await _vm.prepareEpisode(
      episode,
      widget.movieId,
      widget.movieUrl,
    );
    if (!mounted || request != _playRequest) return;
    if (streamUrl != null && streamUrl.isNotEmpty) {
      final url = await _vm.getStreamUrlForMaster(streamUrl);
      if (!mounted || request != _playRequest) return;
      if (url != null) {
        await _initVideoPlayer(url, seekTo: seekTo);
      }
    } else if (episode.embedUrl != null) {
      _vm.setStreamLoading(false);
    } else {
      if (mounted) {
        _vm.setStreamLoading(false);
        final l10n = AppLocalizations.of(context);
        context.showToast(l10n.videoStreamError, isError: true);
      }
    }
  }

  /// Puts the remote on the bar above the video ([top]) or the one below it.
  ///
  /// [afterFrame] for a bar that is only now being shown: [ExcludeFocus] holds
  /// a hidden bar out of the focus tree, so there is nothing to hand the remote
  /// to until the frame carrying it has been built. A bar already on screen is
  /// entered straight away — waiting on a frame nobody has asked for would
  /// leave the press doing nothing at all.
  void _enterControls(bool top, {required bool afterFrame}) {
    final scope = top && _topBarHasControls
        ? _topControlsScope
        : _bottomControlsScope;
    if (!afterFrame) {
      focusPlayerControls(scope);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_showControls) return;
      focusPlayerControls(scope);
    });
  }

  /// Whether the bar at the top has anything to focus. On a television it has
  /// nothing: the settings button lives in the bottom bar, and the remote's
  /// own Back key stands in for the back button.
  bool get _topBarHasControls => !deviceType.isTv;

  /// Takes the remote off the control bars and puts it back on the video —
  /// what a press away from a bar does, and what hiding the bars has to do
  /// before the focus they hold is excluded out from under the user.
  void _releaseControlsFocus() {
    if (!_controlsHaveFocus) return;
    _videoFocusNode.requestFocus();
  }

  /// Whether the volume slider is opened by a tap on its button and closed by
  /// another, rather than by a pointer resting there. Nothing tells a tapped
  /// one that the viewer is done with it, so it leaves with the controls
  /// instead of holding them up.
  bool get _opensVolumeByTap =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Counts down to the controls leaving by themselves. Whatever brings them
  /// up has to call this, or they stay until the next touch.
  void _startControlsTimer() {
    _controlsTimer?.cancel();
    if (_isPlaying && (!_showVolumeControl || _opensVolumeByTap)) {
      _controlsTimer = Timer(Dimens.playerControlsTimeout, () {
        // An idle timer, not a mouse-only one: on a television the remote is
        // *always* resting on a bar, so a bar the focus is on has to go too,
        // or it never goes at all. Every press restarts the countdown from
        // [_handlePageKeyEvent], so this only fires once the viewer has
        // actually stopped, and [_hideControls] hands the remote back to the
        // picture before the bars leave the focus tree under it.
        //
        // A gesture part way through is the one thing that still holds them:
        // a position being dragged or scrubbed is a choice not yet made.
        if (mounted &&
            !_isTimelineHovering &&
            !_isDragging &&
            !_isScrubbing &&
            !_showEpisodeOverlay) {
          _hideControls();
        }
      });
    }
  }

  /// Brings the control overlay back up and restarts its countdown — what
  /// every key the player claims does before doing its own work, so the viewer
  /// sees what the press changed.
  void _wakeControls() {
    if (!_showControls) setState(() => _showControls = true);
    _startControlsTimer();
  }

  /// The ladder BACK climbs: the episode grid first, then the control overlay,
  /// and only then the picture itself. True when the press was used up here
  /// and whatever this screen is sitting in should stay where it is.
  bool _handleBackPress() {
    if (_showEpisodeOverlay) {
      _closeEpisodeOverlay();
      return true;
    }
    if (deviceType.isTv &&
        _isFullScreen &&
        _showControls &&
        _videoController != null) {
      _hideControls();
      return true;
    }
    if (_isFullScreen) {
      _exitFullScreen();
      return true;
    }
    return false;
  }

  /// Hides the overlay and takes the remote off it, which is what the first
  /// press of BACK means on a television.
  void _hideControls() {
    if (!_showControls) return;
    setState(() {
      _showControls = false;
      _showVolumeControl = false;
    });
    _controlsTimer?.cancel();
    _releaseControlsFocus();
  }

  void _togglePlayback() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;

    final wasPlaying = controller.value.isPlaying;
    if (!_showControls) setState(() => _showControls = true);
    if (wasPlaying) {
      _controlsTimer?.cancel();
      unawaited(controller.pause());
    } else {
      unawaited(controller.play());
      _startControlsTimer();
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
      if (!_showControls) _showVolumeControl = false;
    });
    if (_showControls) {
      _startControlsTimer();
    } else {
      _releaseControlsFocus();
    }
  }

  void _setVolume(double value) {
    final volume = value.clamp(0.0, 1.0);
    if (volume > 0) _lastAudibleVolume = volume;
    setState(() => _volume = volume);
    unawaited(_videoController?.setVolume(volume));
  }

  /// Long-pressing the volume button mutes, and restores the level it was at.
  void _toggleMute() {
    _setVolume(_volume > 0 ? 0 : _lastAudibleVolume);
    HapticFeedback.selectionClick();
    _startControlsTimer();
  }

  void _toggleVolumeControl() {
    _volumeHideTimer?.cancel();
    setState(() => _showVolumeControl = !_showVolumeControl);
    _startControlsTimer();
  }

  void _handleVolumeTap() {
    // A television's own remote owns the volume, and the popup slider is a
    // dead end for a D-pad — so here the button simply mutes and unmutes.
    if (deviceType.isTv) {
      _toggleMute();
      return;
    }
    if (_opensVolumeByTap) {
      _toggleVolumeControl();
    } else {
      _toggleMute();
    }
  }

  IconData get _volumeIcon {
    if (_volume == 0) return Icons.volume_off_rounded;
    if (_volume < 0.5) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }

  void _toggleRotationLock() {
    if (!_supportsOrientationManager) return;
    final shouldLock = !_isRotationLocked;
    setState(() => _isRotationLocked = shouldLock);
    if (shouldLock) {
      FlutterOrientationManager.lockOrientation();
    } else {
      FlutterOrientationManager.enableAutoRotation();
    }
    _startControlsTimer();
  }

  KeyEventResult _handleVideoKeyEvent(FocusNode node, KeyEvent event) {
    // This node wraps the controls as well as the picture, so a key pressed on
    // a focused button walks up through here first. Claiming it would seek the
    // film instead of moving along the bar, and swallow the OK that was meant
    // to press the button the remote is sitting on.
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;

    // No film, only the button that loads it again. It sits inside this
    // node's rectangle, where traversal cannot find it, so the remote is
    // handed to it by name — and every key the picture would claim goes to
    // that instead.
    if (_showsLoadStreamButton) {
      if (event is KeyDownEvent &&
          (_isSelectKey(event.logicalKey) ||
              event.logicalKey == LogicalKeyboardKey.arrowUp ||
              event.logicalKey == LogicalKeyboardKey.arrowDown ||
              event.logicalKey == LogicalKeyboardKey.arrowLeft ||
              event.logicalKey == LogicalKeyboardKey.arrowRight) &&
          _loadStreamFocusNode.context != null) {
        _loadStreamFocusNode.requestFocus();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    // A held arrow arrives as a repeat, and a repeat left alone walks up to
    // `TvShell`'s shortcuts — whose activators count repeats — and carries the
    // remote off the picture. Every arrow the player claims is claimed on the
    // way down and on every repeat of it.
    final isPress = event is KeyDownEvent;
    if (isPress || event is KeyRepeatEvent) {
      final key = event.logicalKey;

      if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.arrowRight) {
        final isForward = key == LogicalKeyboardKey.arrowRight;
        _seekRepeatCount = isPress ? 0 : _seekRepeatCount + 1;
        final seconds = _seekStepSeconds;
        _seekBy(Duration(seconds: isForward ? seconds : -seconds));
        _triggerSkipIndicator(isForward: isForward, seconds: seconds);
        return KeyEventResult.handled;
      }

      final isUp = key == LogicalKeyboardKey.arrowUp;
      if (isUp || key == LogicalKeyboardKey.arrowDown) {
        final wasVisible = _showControls;
        if (!wasVisible) {
          // The transport bar is hidden, and hidden means out of the focus
          // tree — so this press wakes it, the way a set-top box behaves.
          // Handled either way, or traversal would run now and carry the
          // remote off the video to whatever sits under the player.
          _wakeControls();
          return KeyEventResult.handled;
        }
        if (!deviceType.isTv) {
          // Bar already up: leave the key alone so traversal can walk onto it.
          return KeyEventResult.ignored;
        }
        if (!isPress) return KeyEventResult.handled;
        // Traversal cannot find the bars — they are inside this very node's
        // rectangle — so the remote is handed to them by name. Up reaches the
        // transport bar (and from there, up again, the bar at the top); down
        // is left to traversal, which is how the server chips and the episode
        // list under an inline player are reached at all. Full screen has no
        // page under the picture, so there down means the transport bar too.
        if (isUp || _isFullScreen) {
          _enterControls(isUp, afterFrame: false);
          return KeyEventResult.handled;
        }
        _startControlsTimer();
        return KeyEventResult.ignored;
      }
    }

    if (event is KeyDownEvent) {
      // Full screen on a television, OK on the picture opens the episode grid
      // rather than pausing: with the transport bar a press away, choosing
      // what to watch next is the thing the picture itself has no key for.
      if (_canOpenEpisodeOverlay && _isSelectKey(event.logicalKey)) {
        _openEpisodeOverlay();
        return KeyEventResult.handled;
      }
      if (_playPauseKeys.contains(event.logicalKey)) {
        if (!_isPlayPauseKeyDown) {
          _isPlayPauseKeyDown = true;
          _playPauseLongPressTimer?.cancel();
          _playPauseLongPressTimer = Timer(
            const Duration(milliseconds: 500),
            () {
              if (_isPlayPauseKeyDown && mounted) {
                _start2xSpeed();
              }
            },
          );
        }
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.escape && _isFullScreen) {
        _exitFullScreen();
        return KeyEventResult.handled;
      }
    } else if (event is KeyRepeatEvent) {
      if (_playPauseKeys.contains(event.logicalKey)) {
        return KeyEventResult.handled;
      }
    } else if (event is KeyUpEvent) {
      if (_playPauseKeys.contains(event.logicalKey)) {
        _playPauseLongPressTimer?.cancel();
        if (_isPlayPauseKeyDown) {
          if (_isSpeedBoosted) {
            _stop2xSpeed();
          } else {
            _togglePlayback();
          }
          _isPlayPauseKeyDown = false;
        }
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  /// Whether the picture's place holds the button that loads the stream again:
  /// no film ready, and none on its way.
  bool get _showsLoadStreamButton =>
      !(_videoController?.value.isInitialized ?? false) &&
      !_vm.isLoadingStream &&
      !_vm.isLoading;

  /// Loads the stream again — the episode picked, or the whole film when
  /// there is none. The remote goes back to the picture first: the button
  /// is about to give way to the spinner, and the focus with it.
  Future<void> _reloadStream() async {
    if (_loadStreamFocusNode.hasFocus) _videoFocusNode.requestFocus();
    if (_vm.selectedEpisode != null) {
      await _playEpisode(_vm.selectedEpisode!);
    } else {
      await _vm.loadDetail(widget.movieUrl, widget.movieId, force: true);
      if (!mounted) return;
      if (_shouldAutoPlay) await _playEpisode(_vm.selectedEpisode!);
    }
  }

  /// The OK button, under each of the names a remote sends it by.
  bool _isSelectKey(LogicalKeyboardKey key) =>
      key == LogicalKeyboardKey.select ||
      key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.gameButtonA;

  /// How far one press of left or right jumps. A held key jumps further, so
  /// crossing half an hour of film is a couple of seconds of holding rather
  /// than a hundred presses.
  static const _seekStepShort = 10;
  static const _seekStepLong = 30;
  static const _seekRepeatsBeforeLongStep = 5;

  int get _seekStepSeconds => _seekRepeatCount >= _seekRepeatsBeforeLongStep
      ? _seekStepLong
      : _seekStepShort;

  /// The keys a remote's transport row sends, handled for the whole page
  /// rather than for the picture: they mean the same thing wherever the remote
  /// happens to be resting — on a chip in the body, on the transport bar, in
  /// the episode grid.
  KeyEventResult _handlePageKeyEvent(FocusNode node, KeyEvent event) {
    // Wherever the remote is resting — the picture, a bar, the seek bar — a
    // press means the viewer is still there, so the overlay's countdown starts
    // again. Every key reaches this node on its way up, which is what makes
    // one restart here enough for all of them; a held key counts too, or a
    // long walk along a bar would time out part way.
    if (_showControls && event is! KeyUpEvent) _startControlsTimer();
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final controller = _videoController;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.mediaPlayPause) {
      _wakeControls();
      _togglePlayback();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaPlay) {
      if (controller?.value.isInitialized ?? false) {
        _wakeControls();
        unawaited(controller!.play());
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaPause) {
      if (controller?.value.isInitialized ?? false) {
        _wakeControls();
        unawaited(controller!.pause());
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaStop) {
      if (controller?.value.isInitialized ?? false) {
        unawaited(controller!.pause());
      }
      _leavePlayer();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaFastForward ||
        key == LogicalKeyboardKey.mediaRewind) {
      final isForward = key == LogicalKeyboardKey.mediaFastForward;
      _wakeControls();
      _seekBy(Duration(seconds: isForward ? _seekStepLong : -_seekStepLong));
      _triggerSkipIndicator(isForward: isForward, seconds: _seekStepLong);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaTrackNext) {
      if (_hasNextEpisode) {
        _wakeControls();
        _playNextEpisode();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaTrackPrevious) {
      if (_hasPreviousEpisode) {
        _wakeControls();
        _playPreviousEpisode();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// What the stop key does once playback is paused: back out of the picture,
  /// then out of the page — the same ladder the BACK key climbs.
  void _leavePlayer() {
    if (widget.embedded) {
      widget.onClose?.call();
      return;
    }
    if (_isFullScreen) {
      _exitFullScreen();
      return;
    }
    unawaited(Navigator.of(context).maybePop());
  }

  void _seekBy(Duration offset) {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;

    final duration = controller.value.duration;
    final currentPos = _virtualSeek.value ?? controller.value.position;
    var target = currentPos + offset;

    if (target < Duration.zero) target = Duration.zero;
    if (duration > Duration.zero && target > duration) target = duration;

    _virtualSeek.value = target;

    unawaited(controller.seekTo(target));

    _virtualSeekTimer?.cancel();
    _virtualSeekTimer = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) _virtualSeek.value = null;
    });

    if (!_showControls) setState(() => _showControls = true);
    _startControlsTimer();
  }

  /// Moves the drag marker to [localX] of [width]. [seek] is for a tap on the
  /// bar, which is a seek in itself; a drag leaves the seeking to
  /// [_requestDragSeek] and [_finishDragging].
  void _updateDragPosition(
    VideoPlayerController controller,
    double localX,
    double width, {
    bool seek = false,
  }) {
    final fraction = (localX / width).clamp(0.0, 1.0);
    final target = controller.value.duration * fraction;
    _timeline.value = _timeline.value.moveTo(
      fraction: fraction,
      position: target,
      cue: _vm.thumbnailTrack?.cueAt(target),
    );
    if (seek) {
      unawaited(controller.seekTo(target));
    } else if (_vm.thumbnailTrack == null) {
      // Without a sprite the preview is the picture itself, so it has to be
      // moved as the finger does — but one seek at a time, or a fast drag
      // queues up more of them than the player can ever work through.
      _requestDragSeek(controller, target);
    }
    // With a sprite the preview is the sprite; the film is sought once, where
    // the drag ends.
  }

  /// Seeks to the latest drag position, never more than one seek at a time
  /// and never more often than [_dragSeekInterval]. Positions passed while one
  /// is running are folded into the next.
  void _requestDragSeek(VideoPlayerController controller, Duration target) {
    _pendingDragSeek = target;
    if (_isDragSeekRunning) return;
    _isDragSeekRunning = true;
    unawaited(() async {
      try {
        while (mounted && identical(controller, _videoController)) {
          final next = _pendingDragSeek;
          if (next == null) break;
          _pendingDragSeek = null;
          await Future.wait([
            controller
                .seekTo(next)
                .timeout(_dragSeekTimeout)
                .catchError((Object _) {}),
            Future<void>.delayed(_dragSeekInterval),
          ]);
        }
      } finally {
        _isDragSeekRunning = false;
      }
    }());
  }

  void _updateHoverPreview(
    double localX,
    double width, {
    bool showPreview = true,
  }) {
    if (width <= 0) return;
    final fraction = (localX / width).clamp(0.0, 1.0);
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;
    final target = controller.value.duration * fraction;
    _controlsTimer?.cancel();
    if (!_showControls) setState(() => _showControls = true);
    _timeline.value = _timeline.value
        .copyWith(isHovering: showPreview)
        .moveTo(
          fraction: fraction,
          position: target,
          cue: _vm.thumbnailTrack?.cueAt(target),
        );
  }

  void _startDragging(VideoPlayerController controller) {
    _dragGeneration++;
    _resumeAfterDrag = controller.value.isPlaying;
    unawaited(controller.pause());
    _controlsTimer?.cancel();
    _timeline.value = _timeline.value.copyWith(isDragging: true);
  }

  /// Seeks to where the drag let go, and only then lets the bar go back to the
  /// player's own position — otherwise it would flick back to where the film
  /// was for as long as the seek takes.
  Future<void> _finishDragging(VideoPlayerController controller) async {
    final generation = _dragGeneration;
    final shouldResume = _resumeAfterDrag;
    _resumeAfterDrag = false;
    _pendingDragSeek = null;
    try {
      await controller.seekTo(_dragPosition).timeout(_dragSeekTimeout);
    } catch (_) {
      // A controller torn down mid-seek, or a stream that never answered: the
      // drag is over either way.
    }
    if (!mounted) return;
    if (generation != _dragGeneration) {
      // Another drag began while this seek ran, with the film already paused
      // by this one — so that drag is the one to set it playing again.
      _resumeAfterDrag = _resumeAfterDrag || shouldResume;
      return;
    }
    _timeline.value = _timeline.value.copyWith(isDragging: false);
    if (shouldResume && identical(controller, _videoController)) {
      unawaited(controller.play());
    }
    _startControlsTimer();
  }

  void _enterFullScreen() {
    if (_isFullScreen) return;
    // On a television the picture comes up bare, the way a set's own player
    // opens: the bar waits for the first press. The remote is taken off the
    // button that asked for the full screen before the bar leaves under it.
    final isTv = deviceType.isTv;
    if (isTv) {
      _controlsTimer?.cancel();
      _releaseControlsFocus();
    }
    setState(() {
      _isFullScreen = true;
      _showControls = !isTv;
      if (isTv) _showVolumeControl = false;
    });
    _onPlayerRebuilt();
    widget.onFullScreenChanged?.call(true);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (_supportsOrientationManager && !_isRotationLocked) {
      FlutterOrientationManager.forceToLandscape();
    }
  }

  void _exitFullScreen() {
    if (!_isFullScreen) return;
    setState(() {
      _isFullScreen = false;
      _showControls = true;
    });
    _onPlayerRebuilt();
    widget.onFullScreenChanged?.call(false);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (_supportsOrientationManager && !_isRotationLocked) {
      FlutterOrientationManager.resetToPortrait();
    }
  }

  /// Going in or out of full screen builds the player anew, with its controls
  /// up. It is reached by turning the phone and by back as much as by the
  /// button, so the countdown starts here and not in each of them.
  ///
  /// The seek bar the pointer was on goes without saying the pointer left it,
  /// and a hover nobody ends would hold the controls up for good. The new bar
  /// reports its own if the pointer is over it.
  void _onPlayerRebuilt() {
    _timeline.value = _timeline.value.copyWith(isHovering: false);
    if (_showControls) _startControlsTimer();
  }

  /// Toggle full screen manually
  void _toggleFullScreen() {
    logger.d('MovieDetailScreen: _toggleFullScreen (Manual)');
    if (_isFullScreen) {
      _exitFullScreen();
    } else {
      _enterFullScreen();
    }
  }

  void _setVideoCover(bool isCover) {
    if (_isVideoCover == isCover) return;
    setState(() => _isVideoCover = isCover);
    _startControlsTimer();
  }

  void _start2xSpeed() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return;
    }
    setState(() => _isSpeedBoosted = true);
    _videoController!.setPlaybackSpeed(2.0);
    HapticFeedback.mediumImpact();
  }

  void _stop2xSpeed() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return;
    }
    setState(() => _isSpeedBoosted = false);
    _videoController!.setPlaybackSpeed(_playbackSpeed);
  }

  Future<void> _showSettingsBottomSheet() async {
    final l10n = AppLocalizations.of(context);
    final action = await showAppBottomSheet<MovieSettingsAction>(
      context,
      title: l10n.settings,
      padding: EdgeInsets.zero,
      builder: (_) => MovieSettingsSheet(
        selectedQuality: _vm.selectedQuality,
        playbackSpeed: _playbackSpeed,
        isRotationLocked: _isRotationLocked,
        supportsOrientationManager: _supportsOrientationManager,
        onRotationLockToggled: _toggleRotationLock,
      ),
    );
    if (!mounted) return;
    _startControlsTimer();
    if (action == null) return;

    // The follow-up picker is opened from here, not from inside the sheet: by
    // the time it is needed the sheet's own context is gone.
    switch (action) {
      case MovieSettingsAction.quality:
        final quality = await showAppOptionSheet<String>(
          context,
          title: l10n.resolutionQuality,
          options: ['Auto', ..._vm.availableQualities.map((e) => e.label)],
          selected: _vm.selectedQuality,
        );
        if (quality != null) _switchQuality(quality);
      case MovieSettingsAction.speed:
        final speed = await showAppOptionSheet<double>(
          context,
          title: l10n.playbackSpeed,
          options: const [0.5, 0.75, 1.0, 1.25, 1.5, 2.0],
          selected: _playbackSpeed,
          labelBuilder: (v) => v == 1.0 ? '1x' : '${v}x',
        );
        if (speed == null || !mounted) return;
        setState(() => _playbackSpeed = speed);
        _videoController?.setPlaybackSpeed(speed);
    }
  }

  /// [seconds] is how far the jump that raised this badge went, so a held
  /// arrow reads the same as the double tap it is standing in for.
  void _triggerSkipIndicator({
    required bool isForward,
    int seconds = _seekStepShort,
  }) {
    if (isForward) {
      _skipForwardTimer?.cancel();
      _skipForward.value += seconds;
      _skipForwardTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) _skipForward.value = 0;
      });
    } else {
      _skipBackwardTimer?.cancel();
      _skipBackward.value += seconds;
      _skipBackwardTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) _skipBackward.value = 0;
      });
    }
  }

  /// Moves the pending scrub position by [offset] without seeking.
  ///
  /// A remote has no pointer to drag, so the timeline is scrubbed the way a
  /// set-top box does it: the arrows walk a marker along the bar with the
  /// thumbnail preview following it, and the film moves once OK says so — or
  /// once the arrows have rested a moment, which is where the viewer stopped.
  /// Left pending, the marker held the preview up and the overlay with it, for
  /// as long as nobody pressed OK.
  void _scrubBy(Duration offset) {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;
    final duration = controller.value.duration;
    if (duration <= Duration.zero) return;

    final base = _isScrubbing
        ? _dragPosition
        : (_virtualSeek.value ?? controller.value.position);
    var target = base + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (target > duration) target = duration;

    _controlsTimer?.cancel();
    if (!_showControls) setState(() => _showControls = true);
    _timeline.value = _timeline.value
        .copyWith(isScrubbing: true)
        .moveTo(
          fraction: target.inMilliseconds / duration.inMilliseconds,
          position: target,
          cue: _vm.thumbnailTrack?.cueAt(target),
        );
    _scrubCommitTimer?.cancel();
    _scrubCommitTimer = Timer(Dimens.playerScrubCommitDelay, () {
      if (mounted) _commitScrub();
    });
  }

  void _commitScrub() {
    _scrubCommitTimer?.cancel();
    final controller = _videoController;
    if (!_isScrubbing) return;
    final target = _dragPosition;
    // Even with no film left to seek: a scrub still open when the next one
    // starts would hold its controls up.
    _timeline.value = _timeline.value.copyWith(isScrubbing: false);
    if (controller == null) return;
    unawaited(controller.seekTo(target));
    _startControlsTimer();
  }

  void _cancelScrub() {
    _scrubCommitTimer?.cancel();
    if (!_isScrubbing) return;
    _timeline.value = _timeline.value.copyWith(isScrubbing: false);
    _startControlsTimer();
  }

  KeyEventResult _handleTimelineKeyEvent(FocusNode node, KeyEvent event) {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) {
      return KeyEventResult.ignored;
    }
    final isPress = event is KeyDownEvent;
    if (!isPress && event is! KeyRepeatEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      final isForward = key == LogicalKeyboardKey.arrowRight;
      _seekRepeatCount = isPress ? 0 : _seekRepeatCount + 1;
      final seconds = _seekStepSeconds;
      _scrubBy(Duration(seconds: isForward ? seconds : -seconds));
      return KeyEventResult.handled;
    }
    if (!isPress) return KeyEventResult.ignored;
    if (_isSelectKey(key) || key == LogicalKeyboardKey.space) {
      _commitScrub();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      // Left to the bar's own exit, which is the way off every other control
      // in it; the marker is simply dropped on the way out.
      _cancelScrub();
      return KeyEventResult.ignored;
    }
    return KeyEventResult.ignored;
  }

  /// The episodes of the server currently selected.
  List<MovieEpisode> get _episodes =>
      _vm.selectedServer?.episodes ?? const <MovieEpisode>[];

  bool get _isSeries => _episodes.length > 1;

  /// Whether OK on the picture should bring the episode grid up.
  bool get _canOpenEpisodeOverlay =>
      deviceType.isTv && _isFullScreen && _isSeries && !_showEpisodeOverlay;

  void _openEpisodeOverlay() {
    if (!_isSeries || _showEpisodeOverlay) return;
    _controlsTimer?.cancel();
    setState(() => _showEpisodeOverlay = true);
    // The grid is only now being built, so there is nothing to hand the remote
    // to until the frame carrying it exists.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_showEpisodeOverlay) return;
      final context = _currentEpisodeFocusNode.context;
      if (context != null && context.mounted) {
        unawaited(
          Scrollable.ensureVisible(
            context,
            alignment: Dimens.tvFocusScrollAlignment,
            duration: Dimens.tvFocusScrollDuration,
          ),
        );
        _currentEpisodeFocusNode.requestFocus();
        return;
      }
      _episodeOverlayScope.requestFocus();
    });
  }

  void _closeEpisodeOverlay() {
    if (!_showEpisodeOverlay) return;
    setState(() => _showEpisodeOverlay = false);
    // Back where the grid was opened from: the picture.
    _videoFocusNode.requestFocus();
    _startControlsTimer();
  }

  /// The original title, shown as a strip right under the app bar so it stays
  /// visible while the body scrolls.
  Widget _buildOriginalTitleBar(String originalTitle, TextStyle style) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      color: theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Text(
        originalTitle,
        maxLines: subtitleMaxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MovieDetailViewModel>(
      builder: (context, vm, child) {
        final l10n = AppLocalizations.of(context);
        final rawTitle =
            vm.detail?.title ??
            widget.initialMovie?.title ??
            movieService.getLabel();
        final titleParts = splitMovieTitle(rawTitle);
        final title = titleParts.title;
        final alternateTitle = titleParts.subtitle;
        final rawOriginalTitle =
            (vm.detail?.originalTitle ?? widget.initialMovie?.originalTitle)
                ?.trim();
        final originalTitle =
            (rawOriginalTitle == null ||
                rawOriginalTitle.isEmpty ||
                rawOriginalTitle == title ||
                rawOriginalTitle == alternateTitle)
            ? null
            : rawOriginalTitle;
        final titleFit = appBarTitleFit(
          context,
          title,
          subtitle: alternateTitle,
          subtitleLines: widget.embedded ? 1 : subtitleMaxLines,
        );

        final page = _isFullScreen
            ? Scaffold(
                backgroundColor: Colors.black,
                body: SizedBox.expand(
                  child: _buildVideoPlayerArea(isFullScreen: true),
                ),
              )
            : widget.embedded
            ? _buildEmbedded(
                context,
                title: title,
                alternateTitle: alternateTitle,
                originalTitle: originalTitle,
                titleFit: titleFit,
              )
            : GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: AppScaffold(
                  appBar: DoAppBar(
                    title: title,
                    titleStyle: titleFit.titleStyle,
                    subtitle: alternateTitle == null
                        ? null
                        : Text(
                            alternateTitle,
                            style: titleFit.subtitleStyle,
                            maxLines: subtitleMaxLines,
                            overflow: TextOverflow.ellipsis,
                          ),
                    titleMaxLines: titleMaxLines,
                    height: titleFit.height,
                    actions: [
                      AppIconButton(
                        size: Dimens.appBarActionSize,
                        iconSize: 18,
                        tooltip: vm.isFavorite
                            ? l10n.removeFromFavorites
                            : l10n.addToFavorites,
                        onPressed: vm.isUpdatingFavorite
                            ? null
                            : _toggleFavorite,
                        icon: vm.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: vm.isFavorite ? Colors.pinkAccent : null,
                      ),
                    ],
                  ),
                  body: vm.isLoading
                      ? const Center(child: Loading())
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (originalTitle != null)
                              _buildOriginalTitleBar(
                                originalTitle,
                                subtitleStripStyle(context, originalTitle),
                              ),
                            _buildVideoPlayerArea(isFullScreen: false),
                            Expanded(child: _buildDetailBody()),
                          ],
                        ),
                ),
              );

        return PopScope(
          canPop: (widget.embedded || !_isFullScreen) && !_showEpisodeOverlay,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            // Embedded, the browse page owns BACK and asks this screen first
            // through [MovieDetailController]. Both scopes sit on the one
            // route, so both are told of every press — climbing the ladder
            // here as well would take two rungs at a time, which is what shut
            // the episode grid and left full screen on the same press.
            if (widget.embedded) return;
            _handleBackPress();
          },
          // Watching the whole page, taking no turn of its own: the transport
          // keys below are read wherever the remote happens to be resting.
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _handlePageKeyEvent,
            child: _showEpisodeOverlay
                ? Stack(children: [page, _buildEpisodeOverlay(l10n)])
                : page,
          ),
        );
      },
    );
  }

  /// The episode grid, over the picture it will change.
  Widget _buildEpisodeOverlay(AppLocalizations l10n) {
    final episodes = _episodes;
    final selectedSlug = _vm.selectedEpisode?.slug;
    return Positioned.fill(
      child: FocusScope(
        node: _episodeOverlayScope,
        child: Shortcuts(
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          },
          child: Actions(
            actions: {
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) {
                  _closeEpisodeOverlay();
                  return null;
                },
              ),
            },
            // Dimmed rather than opaque: the film keeps running underneath,
            // and the viewer is choosing where to take it next.
            child: Material(
              color: Colors.black.withValues(alpha: 0.85),
              child: SafeArea(
                child: Padding(
                  padding: Dimens.screenPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.episodeLabel,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: Dimens.modalItemSpacing),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _episodeOverlayController,
                          child: Wrap(
                            spacing: Dimens.modalItemSpacing,
                            runSpacing: Dimens.modalItemSpacing,
                            children: [
                              for (final episode in episodes)
                                _EpisodeOverlayTile(
                                  key: ValueKey(episode.slug),
                                  label: episode.name,
                                  isSelected: episode.slug == selectedSlug,
                                  focusNode: episode.slug == selectedSlug
                                      ? _currentEpisodeFocusNode
                                      : null,
                                  onTap: () {
                                    _closeEpisodeOverlay();
                                    unawaited(_playEpisode(episode));
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The body, rebuilt only when what it shows changes. Handing the framework
  /// the same widget back is what lets it skip the whole subtree — every chip
  /// of every episode — on the many rebuilds the player causes.
  Widget _buildDetailBody() {
    final key = (_vm.detail, _vm.selectedServer, _vm.selectedEpisode);
    final cached = _detailBody;
    if (cached != null && _detailBodyKey == key) return cached;
    _detailBodyKey = key;
    return _detailBody = MovieDetailBody(
      detail: _vm.detail,
      selectedServer: _vm.selectedServer,
      selectedEpisode: _vm.selectedEpisode,
      onRefresh: _refreshDetail,
      onServerSelected: _switchServer,
      onEpisodeSelected: _playEpisode,
      onRelatedTap: (related) {
        if (widget.embedded) {
          widget.onRelatedMovieTap?.call(related);
        } else {
          context.replaceRoute(
            MovieDetailRoute(
              movieUrl: related.url,
              movieId: related.id,
              initialMovie: related,
            ),
          );
        }
      },
    );
  }

  /// The page as it lives inside the `MovieScreen` overlay. The minimise
  /// progress (1 = expanded, 0 = mini bar) drives every size here, so a drag
  /// reads as the player shrinking into the bottom bar while the rest fades
  /// away.
  ///
  /// Everything that does not change size with it — the header, the body, the
  /// player itself — is built once here and handed to the animation as it
  /// is, so a frame of the drag only re-lays the boxes around them.
  Widget _buildEmbedded(
    BuildContext context, {
    required String title,
    required String? alternateTitle,
    required String? originalTitle,
    required AppBarTitleFit titleFit,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final progress =
        widget.minimizeAnimation ??
        AlwaysStoppedAnimation(widget.minimizeProgress.clamp(0.0, 1.0));
    final mediaQuery = MediaQuery.of(context);
    final controller = _videoController;
    final aspectRatio = (controller?.value.isInitialized ?? false)
        ? controller!.value.aspectRatio
        : 16 / 9;
    final screenWidth = mediaQuery.size.width;
    // Landscape puts the notch and the rounded corners on the sides, where the
    // header controls and the body text would otherwise run underneath them.
    // The video itself stays full bleed.
    final sideInsets = EdgeInsets.only(
      left: mediaQuery.padding.left,
      right: mediaQuery.padding.right,
    );
    // Fixed so the player can be clamped against the space the header leaves.
    final headerHeight =
        mediaQuery.padding.top +
        titleFit.height +
        (originalTitle != null ? embeddedSubtitleHeight : 0);

    final header = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: mediaQuery.padding.top),
        SizedBox(
          height: titleFit.height,
          child: Row(
            children: [
              // Gone, not disabled, when the host does not minimise: a dead
              // button is one more row for a remote to stop on.
              if (widget.onMinimize != null)
                IconButton(
                  tooltip: l10n.minimize,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  onPressed: widget.onMinimize,
                ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: titleFit.titleStyle,
                      maxLines: titleMaxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (alternateTitle != null)
                      Text(
                        alternateTitle,
                        style: titleFit.subtitleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppIconButton(
                size: Dimens.appBarActionSize,
                iconSize: 18,
                tooltip: _vm.isFavorite
                    ? l10n.removeFromFavorites
                    : l10n.addToFavorites,
                onPressed: _vm.isUpdatingFavorite ? null : _toggleFavorite,
                icon: _vm.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _vm.isFavorite ? Colors.pinkAccent : null,
              ),
              IconButton(
                tooltip: l10n.close,
                icon: const Icon(Icons.close_rounded),
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        if (originalTitle != null)
          SizedBox(
            height: embeddedSubtitleHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                originalTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: subtitleStripStyle(context, originalTitle, maxLines: 1),
              ),
            ),
          ),
      ],
    );

    // Built once per state change, not once per frame of the drag.
    final headerBox = FadeTransition(
      opacity: progress,
      child: SizedBox(
        height: headerHeight,
        child: Padding(padding: sideInsets, child: header),
      ),
    );
    final fullPlayer = _buildVideoPlayerArea(
      isFullScreen: false,
      fillParent: true,
    );
    final compactPlayer = _buildVideoPlayerArea(
      isFullScreen: false,
      fillParent: true,
      compact: true,
    );
    final miniChrome = FadeTransition(
      opacity: ReverseAnimation(progress),
      child: _buildMiniChrome(title, alternateTitle ?? originalTitle),
    );
    final body = Padding(
      padding: sideInsets,
      child: _vm.isLoading
          ? const Center(child: Loading())
          : _buildDetailBody(),
    );

    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final t = progress.value.clamp(0.0, 1.0);
          final playerWidth =
              miniPlayerWidth + (screenWidth - miniPlayerWidth) * t;
          // Capped against the space left under the header, so a wide desktop
          // window (or a landscape phone) still leaves a body to scroll.
          // The insets fade in with the page: expanded, the video sits inside
          // them; collapsed to the mini bar, the host already places it clear
          // of the edges, so applying them there would shift the bar sideways.
          final activeSideInsets = sideInsets * t;
          final fullPlayerHeight = inlinePlayerHeight(
            width: screenWidth - sideInsets.horizontal,
            aspectRatio: aspectRatio,
            availableHeight: constraints.maxHeight - headerHeight,
          );
          final playerHeight = math.min(
            miniPlayerHeight + (fullPlayerHeight - miniPlayerHeight) * t,
            math.max(
              miniPlayerHeight,
              constraints.maxHeight - headerHeight * t,
            ),
          );
          // The box is still card-sized while the opening zoom runs.
          final boxedPlayerWidth = math.min(
            playerWidth,
            constraints.maxWidth - activeSideInsets.horizontal,
          );
          final isBodyShown = t >= 0.99;
          return Material(
            color: theme.colorScheme.surface,
            child: Column(
              children: [
                // Align+ClipRect collapses the header without reflowing its
                // content. Kept mounted at t == 0 so a drag that bottoms out
                // keeps feeding this recognizer instead of being cancelled.
                GestureDetector(
                  // The strip above the video drags the page down just like
                  // the video itself does.
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: widget.onPlayerDragStart,
                  onVerticalDragUpdate: widget.onPlayerDragUpdate,
                  onVerticalDragEnd: widget.onPlayerDragEnd,
                  child: ClipRect(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      heightFactor: t,
                      child: headerBox,
                    ),
                  ),
                ),
                Padding(
                  padding: activeSideInsets,
                  child: SizedBox(
                    height: playerHeight,
                    child: Row(
                      children: [
                        SizedBox(
                          width: boxedPlayerWidth,
                          height: playerHeight,
                          child: GestureDetector(
                            onVerticalDragStart: widget.onPlayerDragStart,
                            onVerticalDragUpdate: widget.onPlayerDragUpdate,
                            onVerticalDragEnd: widget.onPlayerDragEnd,
                            child: t < 0.6 ? compactPlayer : fullPlayer,
                          ),
                        ),
                        if (t < 1) Expanded(child: miniChrome),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRect(
                    child: FadeTransition(
                      opacity: progress,
                      child: IgnorePointer(
                        ignoring: !isBodyShown,
                        // Untappable is not enough for a remote: left in the
                        // focus tree, a body faded out behind the mini player
                        // still takes the D-pad. It enters the tree exactly
                        // when it becomes visible.
                        child: ExcludeFocus(
                          excluding: !isBodyShown,
                          child: body,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Title and transport controls sitting next to the collapsed player.
  Widget _buildMiniChrome(String title, String? originalTitle) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (originalTitle != null && constraints.maxWidth > 180)
                      Text(
                        originalTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (constraints.maxWidth > 90)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  onPressed: _togglePlayback,
                ),
              if (constraints.maxWidth > 130)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.close,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: widget.onClose,
                ),
            ],
          );
        },
      ),
    );
  }

  /// The frame under the pointer or the remote's marker, floating over the
  /// timeline for as long as there is one. [width] is the timeline's.
  Widget _buildScrubPreview(VideoPlayerController controller, double width) {
    const previewWidth = 160.0;
    return ValueListenableBuilder<_TimelineState>(
      valueListenable: _timeline,
      builder: (context, timeline, _) {
        if (!timeline.showsPreview) return const SizedBox.shrink();
        final maxPreviewLeft = width > previewWidth
            ? width - previewWidth
            : 0.0;
        final previewLeft = (width * timeline.fraction - previewWidth / 2)
            .clamp(0.0, maxPreviewLeft);
        return Positioned(
          left: previewLeft,
          bottom: 42,
          child: PlayerScrubPreview(
            track: _vm.thumbnailTrack,
            cue: timeline.cue,
            width: previewWidth,
            referer: '${movieService.effectiveBaseUrl}/',
            // No sprite: the live frame, a second view of the same texture.
            fallback: VideoPlayer(controller),
            position: timeline.position,
          ),
        );
      },
    );
  }

  /// `position / duration` beside the transport buttons. It stops following
  /// the film while the overlay is hidden and nobody can read it.
  Widget _buildPlaybackClock(VideoPlayerController controller) {
    Widget clock(VideoPlayerValue value) {
      final timeline = _timeline.value;
      final currentPos = (timeline.isDragging || timeline.isScrubbing)
          ? timeline.position
          : (_virtualSeek.value ?? value.position);
      return Text(
        '${formatDuration(currentPos)} / ${formatDuration(value.duration)}',
        style: const TextStyle(color: Colors.white, fontSize: 12),
      );
    }

    if (_controlsIdle) return clock(controller.value);
    return ListenableBuilder(
      listenable: Listenable.merge([controller, _timeline, _virtualSeek]),
      builder: (context, _) => clock(controller.value),
    );
  }

  /// Records when the control overlay has finished fading either way, so a
  /// hidden one can stop following the film — see [_controlsIdle].
  void _onControlsFadeEnd() {
    if (!mounted) return;
    final fadedOut = !_showControls;
    if (fadedOut == _controlsFadedOut) return;
    setState(() => _controlsFadedOut = fadedOut);
  }

  /// The picture of [controller], keyed to it, so a new episode's controller
  /// gets a picture of its own rather than being dropped into the element of
  /// the old one.
  Widget _buildPicture(VideoPlayerController controller) =>
      VideoPlayer(key: ObjectKey(controller), controller);

  Widget _buildVideoPlayerArea({
    required bool isFullScreen,
    bool fillParent = false,
    bool compact = false,
  }) {
    final controller = _videoController;
    final l10n = AppLocalizations.of(context);

    final aspectRatio = (controller != null && controller.value.isInitialized)
        ? controller.value.aspectRatio
        : 16 / 9;

    if (compact) {
      return Container(
        color: Colors.black,
        child: (controller != null && controller.value.isInitialized)
            ? Center(
                child: AspectRatio(
                  aspectRatio: aspectRatio,
                  child: _buildPicture(controller),
                ),
              )
            : const Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: Loading(size: 20, strokeWidth: 2),
                ),
              ),
      );
    }

    Widget playerWidget = TvFocusSurface(
      node: _videoFocusNode,
      child: Focus(
        focusNode: _videoFocusNode,
        autofocus: true,
        onKeyEvent: _handleVideoKeyEvent,
        child: PlayerBox(
          aspectRatio: aspectRatio,
          // Ultra-wide videos would otherwise be so short that the centre play
          // button covers the progress bar.
          minHeight: (isFullScreen || fillParent) ? 0 : minPlayerHeight,
          fill: isFullScreen || fillParent,
          child: MouseRegion(
            cursor: _showControls
                ? SystemMouseCursors.click
                : SystemMouseCursors.none,
            onEnter: (_) {
              if (!_showControls) {
                setState(() => _showControls = true);
              }
              _startControlsTimer();
            },
            onHover: (_) {
              if (!_showControls) {
                setState(() => _showControls = true);
              }
              _startControlsTimer();
            },
            onExit: (_) {
              if (mounted) {
                setState(() {
                  _showControls = false;
                  _showVolumeControl = false;
                });
                _timeline.value = _timeline.value.copyWith(isHovering: false);
                _releaseControlsFocus();
                _controlsTimer?.cancel();
                _volumeHideTimer?.cancel();
              }
            },
            child: Container(
              color: Colors.black,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  if (controller != null && controller.value.isInitialized)
                    // Zoomed full screen covers the screen, notch area included, so
                    // the sides are cropped rather than letterboxed. Everything else
                    // keeps the whole frame visible.
                    (isFullScreen && _isVideoCover)
                        ? SizedBox.expand(
                            child: FittedBox(
                              fit: BoxFit.cover,
                              clipBehavior: Clip.hardEdge,
                              child: SizedBox(
                                width: controller.value.size.width,
                                height: controller.value.size.height,
                                child: _buildPicture(controller),
                              ),
                            ),
                          )
                        : Center(
                            child: AspectRatio(
                              aspectRatio: controller.value.aspectRatio,
                              child: _buildPicture(controller),
                            ),
                          )
                  // `_isLoading` counts too: the detail request runs before the
                  // stream one, and without it the retry button flashes up first.
                  else if (_vm.isLoadingStream || _vm.isLoading)
                    const Center(child: Loading())
                  else
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.play_circle_outline_rounded,
                            size: 56,
                            color: Colors.white54,
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            focusNode: _loadStreamFocusNode,
                            onPressed: _reloadStream,
                            accent: Theme.of(context).colorScheme.primary,
                            child: Text(l10n.loadStream),
                          ),
                        ],
                      ),
                    ),

                  if (controller != null && controller.value.isInitialized)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          _videoFocusNode.requestFocus();
                          _toggleControls();
                        },
                        onDoubleTapDown: (details) {
                          _doubleTapPosition = details.localPosition;
                        },
                        onDoubleTap: () {
                          if (_doubleTapPosition != null) {
                            final width = context.size?.width ?? 0;
                            if (width > 0) {
                              if (_doubleTapPosition!.dx < width / 2) {
                                _seekBy(const Duration(seconds: -10));
                                _triggerSkipIndicator(isForward: false);
                              } else {
                                _seekBy(const Duration(seconds: 10));
                                _triggerSkipIndicator(isForward: true);
                              }
                            }
                          }
                        },
                        onLongPressStart: (_) => _start2xSpeed(),
                        onLongPressEnd: (_) => _stop2xSpeed(),
                        // Pinch out fills the screen, pinch in goes back to the
                        // whole frame — the way a video player is expected to zoom.
                        onScaleUpdate: isFullScreen
                            ? (details) {
                                if (details.pointerCount < 2) return;
                                if (details.scale > 1.15) {
                                  _setVideoCover(true);
                                } else if (details.scale < 0.85) {
                                  _setVideoCover(false);
                                }
                              }
                            : null,
                      ),
                    ),

                  // Refilling the buffer, or rebuilding the player after a stall,
                  // holds the last frame — say so, or it reads as a freeze.
                  //
                  // This slot is occupied whether or not the spinner shows.
                  // Dropping it out of the list shifts every child below it, and
                  // the reconciliation that follows tears down the timeline's
                  // drag recogniser mid-scrub — buffering starts on the very seek
                  // the scrub asks for, so the drag would die as it began.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _buffering,
                          builder: (context, isBuffering, _) =>
                              controller != null &&
                                  controller.value.isInitialized &&
                                  (isBuffering || _vm.isLoadingStream)
                              ? const Loading()
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),

                  // Always-on Overlays (2x, Skip indicators)
                  if (controller != null && controller.value.isInitialized)
                    Positioned.fill(
                      child: ListenableBuilder(
                        listenable: _skipBadges,
                        builder: (context, _) => PlayerGestureOverlays(
                          isSpeedBoosted: _isSpeedBoosted,
                          skipForwardValue: _skipForward.value,
                          skipBackwardValue: _skipBackward.value,
                        ),
                      ),
                    ),

                  // Video Controls Overlay
                  if (controller != null && controller.value.isInitialized)
                    Positioned.fill(
                      child: ExcludeFocus(
                        // Hidden, the bar is only invisible and untappable —
                        // it stays perfectly focusable, so the D-pad lands on
                        // a play button nobody can see and OK presses it. An
                        // arrow brings the bar back and puts the remote on it
                        // in the same press.
                        excluding: !_showControls,
                        child: IgnorePointer(
                          ignoring: !_showControls,
                          child: AnimatedOpacity(
                            opacity: _showControls ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            onEnd: _onControlsFadeEnd,
                            // Faded out, the overlay is not drawn at all, so
                            // nothing in it needs to tick or follow the film.
                            child: TickerMode(
                              enabled: !_controlsIdle,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      // Tapping the video only shows and hides the
                                      // controls, never plays or pauses. Play/pause
                                      // is the centre button's job, so a tap meant to
                                      // dismiss the controls cannot stop the film.
                                      onTap: () {
                                        _videoFocusNode.requestFocus();
                                        _toggleControls();
                                      },
                                      onDoubleTapDown: (details) {
                                        _doubleTapPosition =
                                            details.localPosition;
                                      },
                                      onDoubleTap: () {
                                        if (_doubleTapPosition != null) {
                                          final width =
                                              context.size?.width ?? 0;
                                          if (width > 0) {
                                            if (_doubleTapPosition!.dx <
                                                width / 2) {
                                              _seekBy(
                                                const Duration(seconds: -10),
                                              );
                                              _triggerSkipIndicator(
                                                isForward: false,
                                              );
                                            } else {
                                              _seekBy(
                                                const Duration(seconds: 10),
                                              );
                                              _triggerSkipIndicator(
                                                isForward: true,
                                              );
                                            }
                                          }
                                        }
                                      },
                                      onLongPressStart: (_) => _start2xSpeed(),
                                      onLongPressEnd: (_) => _stop2xSpeed(),
                                    ),
                                  ),
                                  // Bottom Gradient and Controls
                                  PlayerControlsFocus(
                                    node: _bottomControlsScope,
                                    // Up is the way off the bottom bar: back onto
                                    // the picture, not further into the page.
                                    //
                                    // On a television it leads to the bar above
                                    // instead, which the remote otherwise has no
                                    // way to reach: up from the picture is what
                                    // enters this bar, and down from the top bar
                                    // is what comes back to the picture. Down
                                    // out of this bar is left to traversal, which
                                    // is how the episode list under an inline
                                    // player is reached.
                                    exit: TraversalDirection.up,
                                    onExit: () {
                                      _cancelScrub();
                                      if (deviceType.isTv &&
                                          _topBarHasControls) {
                                        _enterControls(true, afterFrame: false);
                                      } else {
                                        _videoFocusNode.requestFocus();
                                      }
                                      _startControlsTimer();
                                    },
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        padding: EdgeInsets.only(
                                          bottom:
                                              4 +
                                              (isFullScreen
                                                  ? MediaQuery.paddingOf(
                                                      context,
                                                    ).bottom
                                                  : 0),
                                          left: isFullScreen
                                              ? MediaQuery.paddingOf(context)
                                                    .left
                                              : 0,
                                          right: isFullScreen
                                              ? MediaQuery.paddingOf(context)
                                                    .right
                                              : 0,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                alpha: 0.7,
                                              ),
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            LayoutBuilder(
                                              builder: (context, constraints) {
                                                return Stack(
                                                  clipBehavior: Clip.none,
                                                  children: [
                                                    // The seek bar as a control
                                                    // of its own, so a remote
                                                    // can stand on it: the
                                                    // arrows walk a marker
                                                    // along it and OK commits.
                                                    TvOwnFocusRing(
                                                      node: _timelineFocusNode,
                                                      child: Focus(
                                                        focusNode:
                                                            _timelineFocusNode,
                                                        onKeyEvent:
                                                            _handleTimelineKeyEvent,
                                                        child: MouseRegion(
                                                          cursor:
                                                              SystemMouseCursors
                                                                  .click,
                                                          onEnter: (event) =>
                                                              _updateHoverPreview(
                                                                event
                                                                    .localPosition
                                                                    .dx,
                                                                constraints
                                                                    .maxWidth,
                                                              ),
                                                          onHover: (event) =>
                                                              _updateHoverPreview(
                                                                event
                                                                    .localPosition
                                                                    .dx,
                                                                constraints
                                                                    .maxWidth,
                                                              ),
                                                          onExit: (_) {
                                                            if (_isTimelineHovering) {
                                                              _timeline
                                                                  .value = _timeline
                                                                  .value
                                                                  .copyWith(
                                                                    isHovering:
                                                                        false,
                                                                  );
                                                            }
                                                            _startControlsTimer();
                                                          },
                                                          child: GestureDetector(
                                                            behavior:
                                                                HitTestBehavior
                                                                    .opaque,
                                                            onHorizontalDragStart: (details) {
                                                              _startDragging(
                                                                controller,
                                                              );
                                                              _updateDragPosition(
                                                                controller,
                                                                details
                                                                    .localPosition
                                                                    .dx,
                                                                constraints
                                                                    .maxWidth,
                                                              );
                                                            },
                                                            onHorizontalDragUpdate:
                                                                (details) {
                                                                  _updateDragPosition(
                                                                    controller,
                                                                    details
                                                                        .localPosition
                                                                        .dx,
                                                                    constraints
                                                                        .maxWidth,
                                                                  );
                                                                },
                                                            onHorizontalDragEnd:
                                                                (
                                                                  _,
                                                                ) => unawaited(
                                                                  _finishDragging(
                                                                    controller,
                                                                  ),
                                                                ),
                                                            onHorizontalDragCancel:
                                                                () => unawaited(
                                                                  _finishDragging(
                                                                    controller,
                                                                  ),
                                                                ),
                                                            onTapDown: (details) {
                                                              _updateDragPosition(
                                                                controller,
                                                                details
                                                                    .localPosition
                                                                    .dx,
                                                                constraints
                                                                    .maxWidth,
                                                                seek: true,
                                                              );
                                                            },
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets.only(
                                                                    top: 10,
                                                                    bottom: 2,
                                                                  ),
                                                              // Follows the
                                                              // pointer and the
                                                              // focus without
                                                              // rebuilding the
                                                              // player around it.
                                                              child: ListenableBuilder(
                                                                listenable:
                                                                    _timelineBar,
                                                                builder: (context, _) {
                                                                  final timeline =
                                                                      _timeline
                                                                          .value;
                                                                  return VideoSeekBar(
                                                                    controller:
                                                                        controller,
                                                                    isFocused:
                                                                        _timelineFocusNode
                                                                            .hasFocus,
                                                                    isHovered:
                                                                        timeline
                                                                            .isHovering,
                                                                    isDragging:
                                                                        timeline
                                                                            .isDragging,
                                                                    isScrubbing:
                                                                        timeline
                                                                            .isScrubbing,
                                                                    dragFraction:
                                                                        timeline
                                                                            .fraction,
                                                                    live:
                                                                        !_controlsIdle,
                                                                  );
                                                                },
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    _buildScrubPreview(
                                                      controller,
                                                      constraints.maxWidth,
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                            LayoutBuilder(
                                              builder: (context, constraints) {
                                                final isNarrow =
                                                    constraints.maxWidth <
                                                    Dimens
                                                        .playerNarrowThreshold;
                                                return Row(
                                                  children: [
                                                    const SizedBox(width: 8),
                                                    if (!isNarrow &&
                                                        _hasPreviousEpisode)
                                                      IconButton(
                                                        tooltip: l10n
                                                            .previousEpisode,
                                                        icon: const Icon(
                                                          Icons
                                                              .skip_previous_rounded,
                                                          color: Colors.white,
                                                          size: 24,
                                                        ),
                                                        onPressed:
                                                            _playPreviousEpisode,
                                                      ),
                                                    if (!isNarrow)
                                                      IconButton(
                                                        icon: Icon(
                                                          _isPlaying
                                                              ? Icons
                                                                    .pause_rounded
                                                              : Icons
                                                                    .play_arrow_rounded,
                                                          color: Colors.white,
                                                          size: 28,
                                                        ),
                                                        onPressed:
                                                            _togglePlayback,
                                                      ),
                                                    if (!isNarrow &&
                                                        _hasNextEpisode)
                                                      IconButton(
                                                        tooltip:
                                                            l10n.nextEpisode,
                                                        icon: const Icon(
                                                          Icons
                                                              .skip_next_rounded,
                                                          color: Colors.white,
                                                          size: 24,
                                                        ),
                                                        onPressed:
                                                            _playNextEpisode,
                                                      ),
                                                    const SizedBox(width: 4),
                                                    _buildPlaybackClock(
                                                      controller,
                                                    ),
                                                    const Spacer(),
                                                    CompositedTransformTarget(
                                                      link: _volumeButtonLink,
                                                      child: PlayerVolumeButton(
                                                        icon: _volumeIcon,
                                                        muted: _volume == 0,
                                                        tooltip: _volume == 0
                                                            ? l10n.unmute
                                                            : l10n.volume,
                                                        onTap: _handleVolumeTap,
                                                        onLongPress:
                                                            _toggleMute,
                                                        onHover: (hovering) {
                                                          if (hovering) {
                                                            if (!_showVolumeControl) {
                                                              setState(
                                                                () =>
                                                                    _showVolumeControl =
                                                                        true,
                                                              );
                                                              _controlsTimer
                                                                  ?.cancel();
                                                              _volumeHideTimer
                                                                  ?.cancel();
                                                            }
                                                          } else {
                                                            _volumeHideTimer
                                                                ?.cancel();
                                                            _volumeHideTimer = Timer(
                                                              const Duration(
                                                                milliseconds:
                                                                    200,
                                                              ),
                                                              () {
                                                                if (mounted) {
                                                                  setState(
                                                                    () => _showVolumeControl =
                                                                        false,
                                                                  );
                                                                  _startControlsTimer();
                                                                }
                                                              },
                                                            );
                                                          }
                                                        },
                                                      ),
                                                    ),
                                                    // Fit / fill toggle, full screen only —
                                                    // inline there is nothing to crop to.
                                                    if (isFullScreen)
                                                      IconButton(
                                                        tooltip: _isVideoCover
                                                            ? l10n.zoomToFit
                                                            : l10n.zoomToFill,
                                                        icon: Icon(
                                                          _isVideoCover
                                                              ? Icons
                                                                    .zoom_in_map_rounded
                                                              : Icons
                                                                    .zoom_out_map_rounded,
                                                          color: Colors.white,
                                                        ),
                                                        onPressed: () =>
                                                            _setVideoCover(
                                                              !_isVideoCover,
                                                            ),
                                                      ),
                                                    if (deviceType.isTv)
                                                      IconButton(
                                                        tooltip: l10n.settings,
                                                        icon: const Icon(
                                                          Icons
                                                              .settings_rounded,
                                                          color: Colors.white,
                                                        ),
                                                        onPressed:
                                                            _showSettingsBottomSheet,
                                                      ),
                                                    // Fullscreen button
                                                    IconButton(
                                                      icon: Icon(
                                                        isFullScreen
                                                            ? Icons
                                                                  .fullscreen_exit_rounded
                                                            : Icons
                                                                  .fullscreen_rounded,
                                                        color: Colors.white,
                                                      ),
                                                      onPressed:
                                                          _toggleFullScreen,
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Center Controls (Play/Pause, Next/Prev)
                                  // Only shown if the bottom bar is too narrow to hold them
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      if (constraints.maxWidth >=
                                          Dimens.playerNarrowThreshold) {
                                        return const SizedBox.shrink();
                                      }
                                      // Out of the way of the finger while the
                                      // timeline is being dragged.
                                      return ValueListenableBuilder<
                                        _TimelineState
                                      >(
                                        valueListenable: _timeline,
                                        builder: (context, timeline, child) =>
                                            timeline.isDragging
                                            ? const SizedBox.shrink()
                                            : child!,
                                        child: Center(
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: _hasPreviousEpisode
                                                      ? PlayerCenterButton(
                                                          icon: Icons
                                                              .skip_previous_rounded,
                                                          size: 44,
                                                          onPressed:
                                                              _playPreviousEpisode,
                                                        )
                                                      : const SizedBox.shrink(),
                                                ),
                                              ),
                                              const SizedBox(width: 32),
                                              PlayerCenterButton(
                                                icon: _isPlaying
                                                    ? Icons.pause_rounded
                                                    : Icons.play_arrow_rounded,
                                                size: 64,
                                                onPressed: _togglePlayback,
                                              ),
                                              const SizedBox(width: 32),
                                              Expanded(
                                                child: Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: _hasNextEpisode
                                                      ? PlayerCenterButton(
                                                          icon: Icons
                                                              .skip_next_rounded,
                                                          size: 44,
                                                          onPressed:
                                                              _playNextEpisode,
                                                        )
                                                      : const SizedBox.shrink(),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                  if (_showVolumeControl)
                                    Positioned(
                                      left: 0,
                                      top: 0,
                                      // Follows the button itself, so it stays centred
                                      // on it no matter how the bar is laid out.
                                      child: CompositedTransformFollower(
                                        link: _volumeButtonLink,
                                        showWhenUnlinked: false,
                                        targetAnchor: Alignment.topCenter,
                                        followerAnchor: Alignment.bottomCenter,
                                        offset: const Offset(0, -4),
                                        child: MouseRegion(
                                          onEnter: (_) {
                                            _controlsTimer?.cancel();
                                            _volumeHideTimer?.cancel();
                                          },
                                          onExit: (_) {
                                            setState(
                                              () => _showVolumeControl = false,
                                            );
                                            _startControlsTimer();
                                          },
                                          child: PlayerVolumePopup(
                                            volume: _volume,
                                            onChanged: _setVolume,
                                            onChangeStart: () =>
                                                _controlsTimer?.cancel(),
                                            onChangeEnd: _startControlsTimer,
                                          ),
                                        ),
                                      ),
                                    ),

                                  // Top bar with back icon and settings
                                  Positioned(
                                    top:
                                        12 +
                                        (isFullScreen
                                            ? MediaQuery.paddingOf(context).top
                                            : 0),
                                    left:
                                        12 +
                                        (isFullScreen
                                            ? MediaQuery.paddingOf(context).left
                                            : 0),
                                    right:
                                        12 +
                                        (isFullScreen
                                            ? MediaQuery.paddingOf(context)
                                                  .right
                                            : 0),
                                    child: PlayerControlsFocus(
                                      node: _topControlsScope,
                                      exit: TraversalDirection.down,
                                      onExit: () {
                                        _videoFocusNode.requestFocus();
                                        _startControlsTimer();
                                      },
                                      child: PlayerTopBar(
                                        showBack:
                                            isFullScreen && !deviceType.isTv,
                                        onBack: _toggleFullScreen,
                                        onSettings: _showSettingsBottomSheet,
                                        // In the bottom bar on a television,
                                        // beside the other buttons the remote
                                        // walks along.
                                        showSettings: !deviceType.isTv,
                                        title: isFullScreen
                                            ? splitMovieTitle(
                                                _vm.detail?.title ?? '',
                                              ).title
                                            : null,
                                        subtitle: isFullScreen
                                            ? [
                                                    splitMovieTitle(
                                                      _vm.detail?.title ?? '',
                                                    ).subtitle,
                                                    _vm.selectedEpisode?.name,
                                                  ]
                                                  .whereType<String>()
                                                  .where((s) => s.isNotEmpty)
                                                  .join(' • ')
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (isFullScreen) {
      return SizedBox.expand(child: playerWidget);
    }
    return playerWidget;
  }
}

/// The timeline under the pointer or the remote: whether it is being dragged,
/// hovered or scrubbed, and the position it points at.
@immutable
class _TimelineState {
  const _TimelineState({
    this.isDragging = false,
    this.isHovering = false,
    this.isScrubbing = false,
    this.fraction = 0,
    this.position = Duration.zero,
    this.cue,
  });

  final bool isDragging;
  final bool isHovering;
  final bool isScrubbing;
  final double fraction;
  final Duration position;

  /// The sprite frame for [position], when the film has a thumbnail track.
  final ThumbnailCue? cue;

  /// Whether the frame preview floats over the bar.
  bool get showsPreview => isDragging || isHovering || isScrubbing;

  _TimelineState copyWith({
    bool? isDragging,
    bool? isHovering,
    bool? isScrubbing,
  }) {
    return _TimelineState(
      isDragging: isDragging ?? this.isDragging,
      isHovering: isHovering ?? this.isHovering,
      isScrubbing: isScrubbing ?? this.isScrubbing,
      fraction: fraction,
      position: position,
      cue: cue,
    );
  }

  _TimelineState moveTo({
    required double fraction,
    required Duration position,
    required ThumbnailCue? cue,
  }) {
    return _TimelineState(
      isDragging: isDragging,
      isHovering: isHovering,
      isScrubbing: isScrubbing,
      fraction: fraction,
      position: position,
      cue: cue,
    );
  }
}

/// One episode in the grid laid over the player, sized and spaced to be read
/// and hit from across a room rather than with a fingertip.
class _EpisodeOverlayTile extends StatelessWidget {
  const _EpisodeOverlayTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.focusNode,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FocusableTap(
      focusNode: focusNode,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimens.pagePadding,
          vertical: Dimens.modalItemSpacing,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primary
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(Dimens.radiusControl),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? scheme.onPrimary : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
