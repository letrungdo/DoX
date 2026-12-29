import 'dart:async';
import 'dart:math' as math;

import 'package:do_x/constants/enum/chart_interval.dart';
import 'package:do_x/constants/enum/market_code.dart';
import 'package:do_x/model/candle.dart';
import 'package:do_x/model/market/market_overview.dart';
import 'package:do_x/model/rate_push_model.dart';
import 'package:do_x/services/fx_rate_service.dart';
import 'package:do_x/services/web_socket/web_socket_service.dart';
import 'package:do_x/view_model/core/core_view_model.dart';
import 'package:provider/provider.dart';

class MarketDetailViewModel extends CoreViewModel {
  MarketDetailViewModel({required this.code});

  final MarketCode code;

  /// Number of candles fetched per window. The API only supports `countBack`
  /// (most-recent N bars) with no timestamp pagination, so we load a generous
  /// window that the chart can pan/zoom across.
  static const int _countBack = 300;

  late FxRateService _fxRateService;
  late WebSocketService _socketService;
  StreamSubscription<RatePushModel>? _rateSubscription;

  ChartInterval _interval = ChartInterval.m1;
  ChartInterval get interval => _interval;

  List<Candle> _candles = [];
  List<Candle> get candles => _candles;

  double? _price;
  double? get price => _price;

  double? _trendDiff;

  /// How far the visible window moved, signed. A view model has no `context`
  /// and so no palette; handing the widget the number instead of a colour keeps
  /// the accent a theme decision. Colour it with
  /// `vm.trendDiff.getColor(context.colors)`.
  double? get trendDiff => _trendDiff;

  /// The REST snapshot. Everything the socket pushes wins over it, but only
  /// crypto and commodities are pushed at all — for an index or a US stock this
  /// is the only source of the day's numbers.
  MarketOverview? _overview;
  MarketOverview? get overview => _overview;

  double? _dayChange;
  double? get dayChange => _dayChange ?? _overview?.dayChange;
  double? _dayChangePercent;
  double? get dayChangePercent =>
      _dayChangePercent ?? _overview?.dayChangePercent;

  double? _high52;
  double? get high52 => _high52 ?? _overview?.high52;
  double? _low52;
  double? get low52 => _low52 ?? _overview?.low52;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  /// Number of bars requests in flight. Counted rather than flagged so a stale
  /// request finishing (e.g. cancelled by an interval switch) can't clear the
  /// state of the one that replaced it.
  int _inFlight = 0;

  /// True while any bars request is running, whatever triggered it — this is
  /// what the app bar sync icon watches.
  bool get isFetching => _inFlight > 0;

  @override
  void initState() {
    _fxRateService = context.read<FxRateService>();
    _socketService = context.read<WebSocketService>();
    super.initState();
    _rateSubscription = _socketService.rateStream.listen(_onRateReceived);
    resumeLive();
  }

  void resumeLive() => _socketService.acquire(this, context);

  void pauseLive() => _socketService.release(this);

  @override
  void initData() {
    super.initData();
    fetchBars(showLoading: true);
    _fetchOverview();
  }

  /// The snapshot is a per-market fact, not a per-timeframe one, so it is
  /// refetched on a refresh but left alone when the interval changes.
  Future<void> _fetchOverview() async {
    final res = await _fxRateService.getMarketOverviews(
      markets: [code],
      cancelToken: cancelToken,
    );
    final data = res.data?[code];
    if (data == null) return;
    _overview = data;
    _price ??= data.price;
    notifyListenersSafe();
  }

  @override
  void dispose() {
    _rateSubscription?.cancel();
    pauseLive();
    super.dispose();
  }

  Future<void> changeInterval(ChartInterval value) async {
    if (value == _interval) return;
    _interval = value;
    // Drop the old series so the chart doesn't blend two timeframes.
    _candles = [];
    notifyListenersSafe();
    renewCancelToken('changeInterval');
    await fetchBars(showLoading: true);
  }

  Future<void> onRefresh() {
    renewCancelToken('onRefresh');
    return Future.wait([fetchBars(showLoading: true), _fetchOverview()]);
  }

  Future<void> fetchBars({bool showLoading = false}) async {
    _inFlight++;
    if (showLoading) _isLoading = true;
    notifyListenersSafe();
    try {
      await _fetchBars();
    } finally {
      _inFlight--;
      notifyListenersSafe();
    }
  }

  Future<void> _fetchBars() async {
    final res = await _fxRateService.getBars(
      code: code,
      timeframe: _interval.timeframe,
      countBack: _countBack,
      cancelToken: cancelToken,
    );
    if (res.isCancelByUser) return;
    if (res.isError) {
      _isLoading = false;
      notifyListenersSafe();
      showAppError(
        // ignore: use_build_context_synchronously
        context,
        res.error,
        onRetry: () => fetchBars(showLoading: true),
      );
      return;
    }

    // API returns newest-first; sort ascending so the x-axis is chronological.
    final bars = [...?res.data]..sort((a, b) => a.date.compareTo(b.date));

    // Some timeframes (e.g. 1M) return duplicate timestamps — keep the last
    // value per timestamp so each candle appears once.
    final byTime = <int, Candle>{};
    for (final b in bars) {
      byTime[b.date.millisecondsSinceEpoch] = Candle(
        time: b.date,
        open: b.open,
        high: b.high,
        low: b.low,
        close: b.close,
      );
    }
    _candles = byTime.values.toList()..sort((a, b) => a.time.compareTo(b.time));

    _price = _candles.lastOrNull?.close;
    _trendDiff = _trend(_candles);
    _isLoading = false;
    notifyListenersSafe();
  }

  void _onRateReceived(RatePushModel data) {
    if (data.code != code) return;
    final price = data.price;
    if (price == null) return;

    // Live stats straight from the push payload.
    _dayChange = data.dayChange;
    _dayChangePercent = data.dayChangePercent;
    _high52 = data.highWeek52Price;
    _low52 = data.lowWeek52Price;

    _price = price;

    // Update only the latest candle in place: it "breathes" with the live
    // price (close = last tick, high/low expand). New candles arrive on the
    // next fetch/refresh, so we never create fake buckets from ticks.
    if (_candles.isNotEmpty) {
      final last = _candles.last;
      if (last.close != price || price > last.high || price < last.low) {
        final updated = last.copyWith(
          close: price,
          high: math.max(last.high, price),
          low: math.min(last.low, price),
        );
        _candles = [..._candles];
        _candles[_candles.length - 1] = updated;
      }
    }

    _trendDiff = _trend(_candles);
    notifyListenersSafe();
  }

  double? _trend(List<Candle> candles) {
    if (candles.length < 2) return null;
    return candles.last.close - candles.first.close;
  }
}
