import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';

/// How strong a day's tide is for its place. Names are l10n select keys.
enum TideStrength { spring, neap, medium }

/// A high or low water. [time] is Vietnam wall-clock time held in a UTC
/// [DateTime]; [height] is in metres above the station's lowest tide.
typedef TideExtreme = ({DateTime time, double height, bool isHigh});

/// Tide stations along the Vietnamese coast, north to south, each with the
/// harmonic constants that predict its tide for any date, offline.
///
/// Every row is (amplitude in metres, Greenwich phase lag in degrees), in the
/// order of [_constituents]. Hòn Dấu, Quy Nhơn and Vũng Tàu are TICON-4
/// tide-gauge constants (CC BY 4.0). The rest were fitted to 14 months of
/// hourly Open-Meteo marine sea level (CC BY 4.0, Copernicus Marine data);
/// the same fit made at the three gauges correlates with them at 0.99 or
/// better. Weather surges are not predicted.
enum TideStation {
  cuaOng('Cửa Ông', 21.02, 107.37, 2.1, [
    (0.068, 270.4), // M2
    (0.049, 271.6), // S2
    (0.019, 267.1), // N2
    (0.015, 274.6), // K2
    (0.735, 340.7), // K1
    (0.811, 287.1), // O1
    (0.216, 337.5), // P1
    (0.169, 257.2), // Q1
    (0.062, 246.2), // SA
    (0.032, 61.6), // SSA
    (0.005, 147.3), // M4
    (0.015, 198.3), // MS4
  ]),
  haLong('Hạ Long', 20.90, 107.07, 2.11, [
    (0.066, 268.7),
    (0.05, 268.7),
    (0.018, 266.2),
    (0.015, 273.5),
    (0.735, 341.0),
    (0.811, 287.3),
    (0.217, 337.8),
    (0.168, 257.6),
    (0.069, 250.7),
    (0.034, 63.1),
    (0.005, 147.4),
    (0.015, 199.2),
  ]),
  honDau('Hòn Dấu (Hải Phòng)', 20.67, 106.82, 2.1, [
    (0.059, 197.8),
    (0.044, 254.4),
    (0.01, 227.6),
    (0.024, 224.9),
    (0.704, 347.2),
    (0.786, 290.7),
    (0.225, 341.6),
    (0.164, 262.9),
    (0.112, 190.5),
    (0.058, 59.0),
    (0.006, 203.5),
    (0.004, 255.4),
  ]),
  samSon('Sầm Sơn', 19.75, 105.93, 2.01, [
    (0.243, 158.2),
    (0.105, 228.6),
    (0.038, 132.3),
    (0.029, 235.3),
    (0.576, 345.0),
    (0.642, 290.8),
    (0.17, 342.3),
    (0.134, 260.6),
    (0.105, 257.3),
    (0.037, 58.3),
    (0.01, 200.5),
    (0.01, 300.3),
  ]),
  cuaLo('Cửa Lò', 18.82, 105.75, 1.92, [
    (0.296, 159.2),
    (0.113, 228.1),
    (0.047, 129.8),
    (0.03, 232.1),
    (0.504, 348.6),
    (0.565, 293.6),
    (0.149, 345.6),
    (0.119, 262.7),
    (0.131, 257.3),
    (0.039, 61.2),
    (0.008, 211.3),
    (0.009, 358.7),
  ]),
  nhatLe('Đồng Hới', 17.50, 106.65, 1.15, [
    (0.235, 143.8),
    (0.063, 205.6),
    (0.043, 111.8),
    (0.015, 197.1),
    (0.215, 351.4),
    (0.281, 293.4),
    (0.061, 343.9),
    (0.068, 258.0),
    (0.147, 256.3),
    (0.041, 68.9),
    (0.005, 53.9),
    (0.008, 157.1),
  ]),
  cuaViet('Cửa Việt', 16.92, 107.20, 0.72, [
    (0.205, 130.0),
    (0.048, 180.0),
    (0.041, 99.9),
    (0.014, 160.1),
    (0.063, 355.0),
    (0.134, 289.5),
    (0.016, 335.2),
    (0.041, 250.0),
    (0.151, 256.5),
    (0.04, 73.9),
    (0.005, 82.8),
    (0.006, 180.3),
  ]),
  thuanAn('Thuận An (Huế)', 16.58, 107.65, 0.45, [
    (0.188, 117.2),
    (0.045, 158.1),
    (0.039, 90.5),
    (0.015, 137.4),
    (0.044, 167.9),
    (0.036, 260.6),
    (0.017, 176.8),
    (0.023, 233.8),
    (0.148, 254.5),
    (0.033, 77.7),
    (0.004, 110.9),
    (0.004, 206.7),
  ]),
  daNang('Đà Nẵng', 16.12, 108.25, 0.78, [
    (0.179, 96.6),
    (0.051, 130.7),
    (0.037, 76.3),
    (0.019, 117.2),
    (0.184, 177.0),
    (0.119, 140.3),
    (0.06, 175.4),
    (0.02, 149.7),
    (0.152, 253.0),
    (0.029, 86.4),
    (0.003, 154.0),
    (0.003, 279.9),
  ]),
  dungQuat('Dung Quất', 15.42, 108.80, 1.05, [
    (0.183, 80.1),
    (0.056, 115.4),
    (0.036, 63.8),
    (0.021, 108.4),
    (0.294, 185.0),
    (0.237, 143.6),
    (0.094, 180.9),
    (0.043, 129.6),
    (0.154, 253.9),
    (0.022, 99.2),
    (0.002, 186.1),
    (0.003, 344.0),
  ]),
  quyNhon('Quy Nhơn', 13.77, 109.27, 1.12, [
    (0.172, 86.2),
    (0.07, 119.7),
    (0.036, 72.5),
    (0.021, 114.1),
    (0.328, 192.9),
    (0.278, 153.0),
    (0.101, 189.3),
    (0.054, 135.1),
    (0.149, 247.6),
    (0.062, 89.3),
    (0.002, 161.3),
    (0.001, 210.4),
  ]),
  nhaTrang('Nha Trang', 12.22, 109.23, 1.13, [
    (0.175, 87.4),
    (0.061, 125.6),
    (0.035, 71.0),
    (0.02, 113.8),
    (0.337, 191.7),
    (0.282, 151.1),
    (0.107, 186.9),
    (0.054, 131.3),
    (0.137, 265.1),
    (0.019, 134.4),
    (0.0, 137.6),
    (0.001, 71.0),
  ]),
  phanThiet('Phan Thiết', 10.90, 108.10, 1.8, [
    (0.339, 147.7),
    (0.143, 185.2),
    (0.073, 126.4),
    (0.037, 182.1),
    (0.452, 194.4),
    (0.356, 153.3),
    (0.147, 188.3),
    (0.067, 133.3),
    (0.203, 276.8),
    (0.041, 109.8),
    (0.007, 57.6),
    (0.006, 66.0),
  ]),
  vungTau('Vũng Tàu', 10.34, 107.07, 2.75, [
    (0.773, 193.8),
    (0.302, 228.6),
    (0.163, 174.1),
    (0.094, 239.9),
    (0.595, 206.6),
    (0.447, 164.9),
    (0.189, 203.1),
    (0.085, 147.8),
    (0.212, 278.1),
    (0.057, 95.4),
    (0.01, 216.2),
    (0.008, 258.7),
  ]),
  conDao('Côn Đảo', 8.68, 106.62, 2.59, [
    (0.727, 212.6),
    (0.296, 251.5),
    (0.15, 189.9),
    (0.092, 257.9),
    (0.592, 220.4),
    (0.422, 177.5),
    (0.191, 214.4),
    (0.077, 160.2),
    (0.197, 276.7),
    (0.033, 123.7),
    (0.004, 8.7),
    (0.005, 144.5),
  ]),
  baTri('Ba Tri', 9.95, 106.70, 2.93, [
    (0.835, 199.9),
    (0.349, 236.6),
    (0.173, 177.9),
    (0.101, 238.3),
    (0.606, 210.2),
    (0.443, 167.5),
    (0.204, 203.8),
    (0.083, 147.9),
    (0.261, 276.1),
    (0.049, 104.8),
    (0.02, 249.5),
    (0.019, 305.5),
  ]),
  ganhHao('Gành Hào', 9.00, 105.45, 3.04, [
    (0.915, 227.2),
    (0.389, 265.9),
    (0.189, 206.6),
    (0.122, 269.7),
    (0.663, 230.3),
    (0.441, 189.1),
    (0.202, 224.7),
    (0.081, 170.0),
    (0.265, 279.5),
    (0.046, 113.1),
    (0.026, 10.2),
    (0.032, 98.6),
  ]),
  ongDoc('Sông Đốc', 9.03, 104.78, 0.81, [
    (0.132, 243.6),
    (0.055, 318.4),
    (0.04, 215.7),
    (0.023, 346.9),
    (0.26, 272.5),
    (0.149, 248.2),
    (0.073, 268.5),
    (0.025, 236.3),
    (0.175, 275.5),
    (0.019, 172.0),
    (0.012, 315.6),
    (0.006, 292.5),
  ]),
  rachGia('Rạch Giá', 9.98, 105.05, 0.5, [
    (0.098, 232.2),
    (0.033, 13.3),
    (0.038, 219.2),
    (0.035, 42.7),
    (0.213, 304.3),
    (0.127, 288.3),
    (0.052, 291.6),
    (0.026, 273.0),
    (0.129, 273.6),
    (0.024, 233.1),
    (0.008, 120.9),
    (0.007, 66.0),
  ]),
  haTien('Hà Tiên', 10.35, 104.45, 0.59, [
    (0.089, 217.3),
    (0.016, 28.3),
    (0.03, 216.1),
    (0.031, 55.6),
    (0.193, 320.2),
    (0.13, 304.3),
    (0.044, 305.4),
    (0.026, 286.1),
    (0.158, 280.9),
    (0.011, 229.7),
    (0.014, 138.9),
    (0.006, 180.0),
  ]),
  phuQuoc('Phú Quốc', 10.22, 103.93, 0.65, [
    (0.062, 159.3),
    (0.008, 190.8),
    (0.014, 173.5),
    (0.013, 68.6),
    (0.166, 349.2),
    (0.129, 327.7),
    (0.039, 353.7),
    (0.026, 304.9),
    (0.184, 280.6),
    (0.014, 167.0),
    (0.007, 111.7),
    (0.006, 187.9),
  ]);

  const TideStation(
    this.label,
    this.latitude,
    this.longitude,
    this._meanLevel,
    this._constants,
  );

  /// Place name, the same in every language.
  final String label;
  final double latitude;
  final double longitude;

  /// Mean sea level above the lowest tide of a 19-year cycle, which is close
  /// to the chart datum that printed tide tables measure from.
  final double _meanLevel;
  final List<(double, double)> _constants;

  /// Shown until the user picks a station or shares their location.
  static const fallback = vungTau;

  /// Farthest a place in Vietnam gets from every station, with some slack.
  /// Beyond it "the nearest station" means nothing.
  static const _maxDistanceKm = 500;

  static const _vietnamOffset = Duration(hours: 7);
  static const _step = Duration(minutes: 10);

  /// Turning points closer in height than this are ripples, not tides.
  static const _minSwing = 0.05;

  /// The station closest to a position, or null when it is nowhere near
  /// Vietnam.
  static ({TideStation station, double km})? nearest(
    double latitude,
    double longitude,
  ) {
    final (station, km) = values
        .map(
          (s) => (
            s,
            Geolocator.distanceBetween(
                  latitude,
                  longitude,
                  s.latitude,
                  s.longitude,
                ) /
                1000,
          ),
        )
        .reduce((a, b) => a.$2 <= b.$2 ? a : b);
    return km <= _maxDistanceKm ? (station: station, km: km) : null;
  }

  /// The current time as Vietnam wall-clock time, see [TideExtreme].
  static DateTime vietnamNow() => DateTime.now().toUtc().add(_vietnamOffset);

  /// Predicted height at a Vietnam wall-clock [time].
  double heightAt(DateTime time) {
    final days =
        time.subtract(_vietnamOffset).difference(_epoch).inSeconds / 86400;
    // Mean longitudes of the moon, the sun and the lunar perigee, and the
    // lunar node, whose 18.6-year cycle scales and shifts the lunar tides.
    final s = 218.3165 + 13.17639648 * days;
    final h = 280.4661 + 0.98564736 * days;
    final p = 83.3532 + 0.11140353 * days;
    final n = (125.0445 - 0.05295377 * days) * _rad;
    final t = 360 * (days + 0.5);

    var height = _meanLevel;
    for (final (i, c) in _constituents.indexed) {
      final (amplitude, lag) = _constants[i];
      final (factor, shift) = c.node.correction(n);
      final angle =
          c.t * t + c.s * s + c.h * h + c.p * p + c.phase + shift - lag;
      height += factor * amplitude * math.cos(angle * _rad);
    }
    return height;
  }

  /// Heights every [_step] through a day, both midnights included.
  List<double> curveOf(DateTime day) {
    final start = DateTime.utc(day.year, day.month, day.day);
    return [
      for (var i = 0; i <= Duration.minutesPerDay ~/ _step.inMinutes; i++)
        heightAt(start.add(_step * i)),
    ];
  }

  /// High and low waters of a day, in time order.
  List<TideExtreme> extremesOf(DateTime day) {
    final start = DateTime.utc(day.year, day.month, day.day);
    return extremesBetween(start, start.add(const Duration(days: 1)));
  }

  /// High and low waters from [from] up to, but not including, [to].
  List<TideExtreme> extremesBetween(DateTime from, DateTime to) {
    // Looked for over a day more on both sides, so that a ripple next to an
    // edge is still measured against the real tides around it.
    const margin = Duration(days: 1);
    final end = to.add(margin);
    final found = <TideExtreme>[];
    var time = from.subtract(margin);
    var before = heightAt(time);
    time = time.add(_step);
    var here = heightAt(time);
    while (time.isBefore(end)) {
      final after = heightAt(time.add(_step));
      final isHigh = here >= before && here > after;
      if (isHigh || (here <= before && here < after)) {
        // The top of the parabola through the three samples.
        final offset = (before - after) / (2 * (before - 2 * here + after));
        found.add((
          time: time.add(_step * offset),
          height: here - (before - after) * offset / 4,
          isHigh: isHigh,
        ));
      }
      time = time.add(_step);
      before = here;
      here = after;
    }
    _dropRipples(found);
    return [
      for (final e in found)
        if (!e.time.isBefore(from) && e.time.isBefore(to)) e,
    ];
  }

  /// Removes the smallest swing first: taking out a neighbouring high and low
  /// keeps the rest alternating.
  static void _dropRipples(List<TideExtreme> found) {
    while (found.length > 2) {
      var smallest = 0;
      double swing(int i) => (found[i].height - found[i + 1].height).abs();
      for (var i = 1; i < found.length - 1; i++) {
        if (swing(i) < swing(smallest)) smallest = i;
      }
      if (swing(smallest) >= _minSwing) return;
      found.removeRange(smallest, smallest + 2);
    }
  }

  /// Difference between the highest and lowest water of a day.
  double rangeOf(DateTime day) {
    final start = DateTime.utc(day.year, day.month, day.day);
    var low = double.infinity;
    var high = double.negativeInfinity;
    for (var i = 0; i <= 48; i++) {
      final height = heightAt(start.add(const Duration(minutes: 30) * i));
      low = math.min(low, height);
      high = math.max(high, height);
    }
    return high - low;
  }

  /// Whether a day's range is in the upper, middle or lower third of the month
  /// around it.
  ///
  /// Measured rather than read off the lunar day: the once-a-day tides of the
  /// Gulf of Tonkin follow the moon's declination, so there the strong days
  /// drift away from the new and full moon.
  TideStrength strengthOf(DateTime day) {
    final ranges = [
      for (var i = -14; i <= 14; i++)
        rangeOf(DateTime.utc(day.year, day.month, day.day + i)),
    ];
    final low = ranges.reduce(math.min);
    final share = (ranges[14] - low) / (ranges.reduce(math.max) - low);
    return switch (share) {
      >= 2 / 3 => TideStrength.spring,
      <= 1 / 3 => TideStrength.neap,
      _ => TideStrength.medium,
    };
  }

  /// The next day after [day] whose range tops the days around it.
  ({DateTime date, double range}) nextPeak(DateTime day) {
    DateTime dateAt(int i) => DateTime.utc(day.year, day.month, day.day + i);
    var i = 1;
    var before = rangeOf(dateAt(0));
    var here = rangeOf(dateAt(1));
    while (true) {
      final after = rangeOf(dateAt(i + 1));
      if (here >= before && here > after) return (date: dateAt(i), range: here);
      i++;
      before = here;
      here = after;
    }
  }
}

const _rad = math.pi / 180;

/// J2000, which the mean longitudes are counted from.
final _epoch = DateTime.utc(2000, 1, 1, 12);

/// Speeds are built from multiples of the mean solar time angle and the mean
/// longitudes of the moon, the sun and the lunar perigee.
typedef _Constituent = ({int t, int s, int h, int p, double phase, _Node node});

const List<_Constituent> _constituents = [
  (t: 2, s: -2, h: 2, p: 0, phase: 0, node: _Node.m2), // M2
  (t: 2, s: 0, h: 0, p: 0, phase: 0, node: _Node.none), // S2
  (t: 2, s: -3, h: 2, p: 1, phase: 0, node: _Node.m2), // N2
  (t: 2, s: 0, h: 2, p: 0, phase: 0, node: _Node.k2), // K2
  (t: 1, s: 0, h: 1, p: 0, phase: 90, node: _Node.k1), // K1
  (t: 1, s: -2, h: 1, p: 0, phase: 270, node: _Node.o1), // O1
  (t: 1, s: 0, h: -1, p: 0, phase: 270, node: _Node.none), // P1
  (t: 1, s: -3, h: 1, p: 1, phase: 270, node: _Node.o1), // Q1
  (t: 0, s: 0, h: 1, p: 0, phase: 0, node: _Node.none), // SA
  (t: 0, s: 0, h: 2, p: 0, phase: 0, node: _Node.none), // SSA
  (t: 4, s: -4, h: 4, p: 0, phase: 0, node: _Node.m4), // M4
  (t: 4, s: -2, h: 2, p: 0, phase: 0, node: _Node.m2), // MS4
];

/// Standard nodal corrections (Pugh, "Tides, Surges and Mean Sea-Level").
enum _Node {
  none,
  m2,
  m4,
  o1,
  k1,
  k2;

  /// Amplitude factor and phase shift in degrees for a lunar node in radians.
  (double, double) correction(double n) => switch (this) {
    none => (1, 0),
    m2 => (1 - 0.037 * math.cos(n), -2.1 * math.sin(n)),
    m4 => (math.pow(1 - 0.037 * math.cos(n), 2).toDouble(), -4.2 * math.sin(n)),
    o1 => (
      1.009 + 0.187 * math.cos(n) - 0.015 * math.cos(2 * n),
      10.8 * math.sin(n) - 1.3 * math.sin(2 * n) + 0.2 * math.sin(3 * n),
    ),
    k1 => (
      1.006 + 0.115 * math.cos(n) - 0.009 * math.cos(2 * n),
      -8.9 * math.sin(n) + 0.7 * math.sin(2 * n),
    ),
    k2 => (
      1.024 + 0.286 * math.cos(n) + 0.008 * math.cos(2 * n),
      -17.7 * math.sin(n) + 0.7 * math.sin(2 * n),
    ),
  };
}
