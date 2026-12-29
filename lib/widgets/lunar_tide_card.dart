import 'dart:async';
import 'dart:math' as math;

import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/services/location_service.dart';
import 'package:do_x/services/storage_service.dart';
import 'package:do_x/utils/tide.dart';
import 'package:do_x/widgets/dialog/app_modal.dart';
import 'package:do_x/widgets/lunar_day_details.dart';
import 'package:do_x/widgets/surface/app_button.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/surface/surface_scope.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The tide of one day at the station nearest the user, or at the one they
/// picked.
class LunarTideCard extends StatefulWidget {
  const LunarTideCard({super.key, required this.date});

  final DateTime date;

  @override
  State<LunarTideCard> createState() => _LunarTideCardState();
}

enum _LocationIssue { unavailable, tooFar }

class _LunarTideCardState extends State<LunarTideCard> {
  late TideStation _station;
  late _TideDay _day;

  /// Distance to [_station] when it was chosen from the user's position.
  double? _km;
  bool _locating = false;
  _LocationIssue? _issue;

  /// Moves the "now" line and text along while the page stays open.
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    final saved = storageService.getTideStation();
    _station =
        TideStation.values.where((s) => s.name == saved).firstOrNull ??
        TideStation.fallback;
    _day = _TideDay(_station, widget.date);
    if (saved == null) _locate(ask: false);
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void didUpdateWidget(LunarTideCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) _day = _TideDay(_station, widget.date);
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _show(TideStation station, {double? km}) => setState(() {
    _station = station;
    _km = km;
    _issue = null;
    _day = _TideDay(station, widget.date);
  });

  /// Switches to the station nearest the user. Opening the page must not raise
  /// a permission prompt, so without [ask] it only uses access already given
  /// and stays silent when there is none.
  Future<void> _locate({required bool ask}) async {
    final service = context.read<LocationService?>();
    if (service == null) return;
    if (ask) setState(() => _locating = true);
    final position = ask
        ? await service.getCurrentPosition()
        : await service.getPositionIfAllowed();
    if (!mounted) return;
    // A station picked while the silent lookup was running wins over it.
    if (!ask && storageService.getTideStation() != null) return;
    setState(() => _locating = false);

    final nearest = position == null
        ? null
        : TideStation.nearest(position.latitude, position.longitude);
    if (nearest != null) {
      _show(nearest.station, km: nearest.km);
      if (ask) await storageService.setTideStation(null);
    } else if (ask) {
      setState(
        () => _issue = position == null
            ? _LocationIssue.unavailable
            : _LocationIssue.tooFar,
      );
    }
  }

  Future<void> _pickStation() async {
    final picked = await showAppOptionSheet<TideStation>(
      context,
      title: context.l10n.tideStation,
      options: TideStation.values,
      selected: _station,
      labelBuilder: (s) => s.label,
    );
    if (picked == null || !mounted) return;
    _show(picked);
    await storageService.setTideStation(picked.name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    final localeName = Localizations.localeOf(context).toString();
    final now = TideStation.vietnamNow();
    final isToday = DateUtils.isSameDay(now, widget.date);

    return AppCard(
      margin: EdgeInsets.zero,
      padding: Dimens.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LunarSectionTitle(icon: Icons.waves_rounded, title: l10n.lunarTide),
          const SizedBox(height: 12),
          _buildStation(context),
          if (_issue case final issue?) ...[
            const SizedBox(height: 6),
            Text(switch (issue) {
              _LocationIssue.unavailable => l10n.tideLocationUnavailable,
              _LocationIssue.tooFar => l10n.tideTooFar,
            }, style: TextStyle(fontSize: 13, color: scheme.error)),
          ],
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LunarPill(
              icon: Icons.water_rounded,
              label: l10n.lunarTideName(_day.strength.name),
              color: switch (_day.strength) {
                TideStrength.spring => context.colors.warning,
                TideStrength.medium => context.colors.info,
                TideStrength.neap => scheme.onSurfaceVariant,
              },
            ),
          ),
          if (isToday) ...[
            const SizedBox(height: 10),
            Text(
              _describeNow(context, now),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 12),
          _TideChart(day: _day, now: isToday ? now : null),
          const SizedBox(height: 12),
          LunarTileGrid(
            itemCount: _day.extremes.length,
            // One row when they all fit, pairs otherwise.
            columnsFor: (fit) =>
                fit >= 4 ? _day.extremes.length.clamp(1, 4) : 2,
            minTileWidth: Dimens.lunarTideTileMinWidth,
            itemBuilder: (i) => _ExtremeTile(extreme: _day.extremes[i]),
          ),
          const SizedBox(height: 10),
          LunarFactRow(
            label: l10n.tideRange,
            value: _metres(context, _day.range),
          ),
          LunarFactRow(
            label: l10n.tideNextPeak,
            value:
                '${DateFormat.yMd(localeName).format(_day.nextPeak.date)} · '
                '${_metres(context, _day.nextPeak.range)}',
          ),
          const SizedBox(height: 6),
          Text(
            l10n.tideNote,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildStation(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: AppCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            radius: Dimens.radiusControlSmall,
            onTap: _pickStation,
            child: Row(
              children: [
                Icon(Icons.place_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _station.label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        switch (_km) {
                          final km? => l10n.tideNearestStation(km.round()),
                          null => l10n.tideChangeStation,
                        },
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.expand_more_rounded, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        AppIconButton(
          icon: Icons.my_location_rounded,
          tooltip: l10n.tideUseMyLocation,
          loading: _locating,
          onPressed: _locating ? null : () => _locate(ask: true),
        ),
      ],
    );
  }

  String _describeNow(BuildContext context, DateTime now) {
    // Every station turns at least once a day; two leaves room to spare.
    final next = _station
        .extremesBetween(now, now.add(const Duration(days: 2)))
        .first;
    final height = _metres(context, _station.heightAt(now));
    final time = DateFormat.Hm().format(next.time);
    return next.isHigh
        ? context.l10n.tideRising(height, time)
        : context.l10n.tideFalling(height, time);
  }
}

String _metres(BuildContext context, double value) {
  final locale = Localizations.localeOf(context).toString();
  return '${NumberFormat('0.0', locale).format(value)} m';
}

/// Everything the card shows about a day, worked out once rather than on every
/// rebuild.
class _TideDay {
  _TideDay(TideStation station, DateTime date)
    : curve = station.curveOf(date),
      extremes = station.extremesOf(date),
      range = station.rangeOf(date),
      strength = station.strengthOf(date),
      nextPeak = station.nextPeak(date);

  final List<double> curve;
  final List<TideExtreme> extremes;
  final double range;
  final TideStrength strength;
  final ({DateTime date, double range}) nextPeak;
}

class _ExtremeTile extends StatelessWidget {
  const _ExtremeTile({required this.extreme});

  final TideExtreme extreme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    return LunarTile(
      leading: Icon(
        extreme.isHigh
            ? Icons.arrow_upward_rounded
            : Icons.arrow_downward_rounded,
        size: 20,
        color: extreme.isHigh ? scheme.primary : scheme.onSurfaceVariant,
      ),
      label: extreme.isHigh ? l10n.tideHigh : l10n.tideLow,
      value:
          '${DateFormat.Hm().format(extreme.time)} · '
          '${_metres(context, extreme.height)}',
    );
  }
}

/// The day's water level from midnight to midnight, with its turning points
/// and, today, the current time.
class _TideChart extends StatelessWidget {
  const _TideChart({required this.day, required this.now});

  final _TideDay day;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    final axisStyle = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    // The tiles below say the same thing in words.
    return ExcludeSemantics(
      child: Column(
        children: [
          SizedBox(
            height: Dimens.lunarTideChartHeight,
            width: double.infinity,
            child: CustomPaint(
              painter: _TidePainter(
                day: day,
                now: now,
                line: scheme.primary,
                fill: context.tintOnSurface(scheme.primary, amount: 0.12),
                grid: scheme.outlineVariant,
                marker: context.colors.danger,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final hour in ['0h', '6h', '12h', '18h', '24h'])
                Text(hour, style: axisStyle),
            ],
          ),
        ],
      ),
    );
  }
}

class _TidePainter extends CustomPainter {
  const _TidePainter({
    required this.day,
    required this.now,
    required this.line,
    required this.fill,
    required this.grid,
    required this.marker,
  });

  final _TideDay day;
  final DateTime? now;
  final Color line;
  final Color fill;
  final Color grid;
  final Color marker;

  static const _dotRadius = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final low = day.curve.reduce(math.min);
    final span = day.curve.reduce(math.max) - low;
    // Room above and below for the dots.
    const inset = _dotRadius * 2;
    double y(double height) =>
        size.height - inset - (height - low) / span * (size.height - inset * 2);
    double x(DateTime time) =>
        (time.hour * 60 + time.minute) / Duration.minutesPerDay * size.width;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final dx = size.width * i / 4;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
    }

    final curve = Path();
    for (final (i, height) in day.curve.indexed) {
      final dx = size.width * i / (day.curve.length - 1);
      i == 0 ? curve.moveTo(dx, y(height)) : curve.lineTo(dx, y(height));
    }
    canvas.drawPath(
      Path.from(curve)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = fill,
    );
    canvas.drawPath(
      curve,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    for (final extreme in day.extremes) {
      canvas.drawCircle(
        Offset(x(extreme.time), y(extreme.height)),
        _dotRadius,
        Paint()..color = line,
      );
    }
    if (now case final now?) {
      canvas.drawLine(
        Offset(x(now), 0),
        Offset(x(now), size.height),
        Paint()
          ..color = marker
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_TidePainter old) =>
      old.day != day ||
      old.now != now ||
      old.line != line ||
      old.fill != fill ||
      old.grid != grid ||
      old.marker != marker;
}
