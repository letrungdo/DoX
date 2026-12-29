import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/utils/almanac.dart';
import 'package:do_x/utils/lunar_calendar.dart';
import 'package:do_x/utils/vietnam_holidays.dart';
import 'package:do_x/widgets/lunar_tide_card.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/surface/surface_scope.dart';
import 'package:do_x/widgets/zodiac_icon.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Everything the Lunar tab says about one solar day: its dates and holidays,
/// what the folk almanac advises, its good hours and its tide.
class LunarDayDetails extends StatelessWidget {
  const LunarDayDetails({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final lunar = LunarCalendar.solarToLunar(date.day, date.month, date.year);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryCard(date: date, lunar: lunar),
        const SizedBox(height: Dimens.cardSpacing),
        _AdviceCard(date: date, lunar: lunar),
        const SizedBox(height: Dimens.cardSpacing),
        _GoodHoursCard(date: date),
        const SizedBox(height: Dimens.cardSpacing),
        LunarTideCard(date: date),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.date, required this.lunar});

  final DateTime date;
  final LunarDate lunar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    final text = context.theme.textTheme;
    final localeName = Localizations.localeOf(context).toString();
    final (d, m, y) = (date.day, date.month, date.year);
    final quality = LunarCalendar.dayQuality(d, m, y, lunar.month);
    final dayChi = LunarCalendar.chiOfDay(d, m, y);
    final weekday = DateFormat.yMMMMEEEEd(localeName).format(date);

    return AppCard(
      margin: EdgeInsets.zero,
      padding: Dimens.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weekday[0].toUpperCase() + weekday.substring(1),
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildLunarDate(context),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ZodiacIcon(chi: dayChi, size: Dimens.lunarZodiacHeroSize),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${l10n.lunarYearLine(LunarCalendar.canChiOfYear(lunar.year))}'
            ' · ${l10n.lunarWeekNumber(Almanac.isoWeek(date))}',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final holiday in VietnamHoliday.of(date))
                LunarPill(
                  icon: Icons.celebration_rounded,
                  label: holiday.isDayOff(y)
                      ? '${l10n.lunarHolidayName(holiday.name)} · '
                            '${l10n.lunarDayOff}'
                      : l10n.lunarHolidayName(holiday.name),
                  color: holiday.isDayOff(y)
                      ? context.colors.danger
                      : context.colors.info,
                ),
              LunarPill(
                icon: quality.isGood
                    ? Icons.wb_sunny_rounded
                    : Icons.nightlight_round,
                label:
                    '${quality.isGood ? l10n.lunarGoodDay : l10n.lunarBadDay}'
                    ' · ${quality.star}',
                color: quality.isGood
                    ? context.colors.success
                    : scheme.onSurfaceVariant,
              ),
              if (Almanac.isTamNuong(lunar.day))
                LunarPill(
                  icon: Icons.warning_amber_rounded,
                  label: l10n.lunarTamNuong,
                  color: context.colors.warning,
                ),
              if (Almanac.isNguyetKy(lunar.day))
                LunarPill(
                  icon: Icons.warning_amber_rounded,
                  label: l10n.lunarNguyetKy,
                  color: context.colors.warning,
                ),
            ],
          ),
          const SizedBox(height: 14),
          // The day is up in the header, and the year barely changes: only the
          // two pillars that are news get a tile.
          Row(
            children: [
              Expanded(
                child: LunarTile(
                  leading: ZodiacIcon(
                    chi: LunarCalendar.chiOfMonth(lunar.month),
                    size: Dimens.lunarZodiacTileSize,
                  ),
                  label: l10n.lunarCanChiMonth,
                  value: LunarCalendar.canChiOfMonth(lunar.month, lunar.year),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LunarTile(
                  leading: const ZodiacIcon(
                    chi: 0,
                    size: Dimens.lunarZodiacTileSize,
                  ),
                  label: l10n.lunarFirstHour,
                  value: LunarCalendar.canChiOfZiHour(d, m, y),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The lunar day the way a tear-off calendar prints it: one oversized number,
  /// red on Sundays and days off, with its month and can chi beside it.
  Widget _buildLunarDate(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    final text = context.theme.textTheme;
    final isRed =
        date.weekday == DateTime.sunday ||
        VietnamHoliday.of(date).any((h) => h.isDayOff(date.year));
    final leap = lunar.isLeap ? ' (${l10n.lunarLeapMonth})' : '';
    return Row(
      children: [
        // The month beside it is read out with the day, as one date.
        Text(
          '${lunar.day}',
          semanticsLabel: l10n.lunarFullDate(lunar.day, lunar.month, leap),
          style: TextStyle(
            fontSize: Dimens.lunarHeroDaySize,
            height: 1,
            fontWeight: FontWeight.w700,
            color: isRed ? scheme.error : scheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Text(
                  l10n.lunarMonthOf(lunar.month, leap),
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                l10n.lunarDayOf(
                  LunarCalendar.canChiOfDay(date.day, date.month, date.year),
                ),
                style: text.titleMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdviceCard extends StatelessWidget {
  const _AdviceCard({required this.date, required this.lunar});

  final DateTime date;
  final LunarDate lunar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    final (d, m, y) = (date.day, date.month, date.year);
    final officer = DayOfficer.of(date);
    final unluckyDay = Almanac.isTamNuong(lunar.day)
        ? l10n.lunarTamNuong
        : Almanac.isNguyetKy(lunar.day)
        ? l10n.lunarNguyetKy
        : null;
    final dayChi = LunarCalendar.chiOfDay(d, m, y);
    final conflict = Almanac.conflictingChi(dayChi);
    final nextTerm = LunarCalendar.nextSolarTerm(date);
    final localeName = Localizations.localeOf(context).toString();

    return AppCard(
      margin: EdgeInsets.zero,
      padding: Dimens.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AdviceRow(
            icon: Icons.check_circle_rounded,
            color: context.colors.success,
            fill: context.colors.successSoft,
            title: l10n.lunarShouldDo,
            activities: officer.good,
          ),
          const SizedBox(height: Dimens.rowSpacing),
          _AdviceRow(
            icon: Icons.cancel_rounded,
            color: context.colors.danger,
            fill: context.colors.dangerSoft,
            title: l10n.lunarShouldAvoid,
            activities: officer.avoid,
          ),
          if (unluckyDay != null) ...[
            const SizedBox(height: 10),
            Text(
              l10n.lunarUnluckyDayNote(unluckyDay),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.colors.warning,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            l10n.lunarFolkNote,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
          const Divider(height: 24),
          LunarFactRow(
            label: l10n.lunarOfficer,
            value: l10n.lunarOfficerName(officer.name),
          ),
          LunarFactRow(
            label: l10n.lunarConflictAge,
            value: LunarCalendar.chiName(conflict),
            chi: conflict,
          ),
          LunarFactRow(
            label: l10n.lunarHarmoniousAges,
            value: Almanac.harmoniousChis(dayChi)
                .map(LunarCalendar.chiName)
                .join(', '),
          ),
          LunarFactRow(
            label: l10n.lunarSolarTerm,
            value: LunarCalendar.solarTerm(d, m, y),
          ),
          LunarFactRow(
            label: l10n.lunarNextSolarTerm,
            value:
                '${nextTerm.name} · '
                '${DateFormat.yMd(localeName).format(nextTerm.date)}',
          ),
        ],
      ),
    );
  }
}

class _GoodHoursCard extends StatelessWidget {
  const _GoodHoursCard({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final hours = LunarCalendar.goodHours(date.day, date.month, date.year);
    return AppCard(
      margin: EdgeInsets.zero,
      padding: Dimens.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LunarSectionTitle(
            icon: Icons.access_time_rounded,
            title: context.l10n.lunarGoodHours,
          ),
          const SizedBox(height: 12),
          LunarTileGrid(
            itemCount: hours.length,
            minTileWidth: Dimens.lunarHourTileMinWidth,
            // Six hours a day: rows of six, three or two all come out even.
            columnsFor: (fit) => fit >= 6 ? 6 : (fit >= 3 ? 3 : 2),
            itemBuilder: (i) =>
                _HourTile(chi: hours[i].chi, range: hours[i].range),
          ),
        ],
      ),
    );
  }
}

/// Icon and heading that open a card on the Lunar tab.
class LunarSectionTitle extends StatelessWidget {
  const LunarSectionTitle({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: context.theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: context.theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// A tinted one-line tag on the Lunar tab.
class LunarPill extends StatelessWidget {
  const LunarPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.tintOnSurface(color, amount: 0.14),
        borderRadius: BorderRadius.circular(Dimens.radiusPanel),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A tinted tile of the Lunar tab: a picture, and a label over its value.
class LunarTile extends StatelessWidget {
  const LunarTile({
    super.key,
    required this.leading,
    required this.label,
    required this.value,
  });

  final Widget leading;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: context.tintOnSurface(scheme.primary, amount: 0.08),
        borderRadius: BorderRadius.circular(Dimens.radiusControlSmall),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lays tiles out in equal columns, as many as [columnsFor] makes of the number
/// that fit. A tile left alone on the last row takes the whole of it.
class LunarTileGrid extends StatelessWidget {
  const LunarTileGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.minTileWidth,
    required this.columnsFor,
  });

  final int itemCount;
  final Widget Function(int index) itemBuilder;
  final double minTileWidth;
  final int Function(int fit) columnsFor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final columns = columnsFor(
          (constraints.maxWidth + gap) ~/ (minTileWidth + gap),
        );
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < itemCount; i++)
              // Floored so rounding never pushes the last one down.
              SizedBox(
                width: i == itemCount - 1 && itemCount % columns == 1
                    ? constraints.maxWidth
                    : width.floorToDouble(),
                child: itemBuilder(i),
              ),
          ],
        );
      },
    );
  }
}

class _AdviceRow extends StatelessWidget {
  const _AdviceRow({
    required this.icon,
    required this.color,
    required this.fill,
    required this.title,
    required this.activities,
  });

  final IconData icon;
  final Color color;
  final Color fill;
  final String title;
  final List<AlmanacActivity> activities;

  @override
  Widget build(BuildContext context) {
    final names = activities
        .map((a) => context.l10n.lunarActivityName(a.name))
        .join(', ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(Dimens.radiusControlSmall),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  names[0].toUpperCase() + names.substring(1),
                  style: const TextStyle(fontSize: 15, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A label and its value on one line of a Lunar card.
class LunarFactRow extends StatelessWidget {
  const LunarFactRow({
    super.key,
    required this.label,
    required this.value,
    this.chi,
  });

  final String label;
  final String value;

  /// Draws the animal of this branch before the value.
  final int? chi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                color: context.theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (chi case final chi?) ...[
                  ExcludeSemantics(
                    child: ZodiacIcon(
                      chi: chi,
                      size: Dimens.lunarZodiacInlineSize,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourTile extends StatelessWidget {
  const _HourTile({required this.chi, required this.range});

  final int chi;
  final String range;

  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: context.tintOnSurface(scheme.primary, amount: 0.08),
        borderRadius: BorderRadius.circular(Dimens.radiusControlSmall),
      ),
      child: Row(
        children: [
          ZodiacIcon(chi: chi, size: Dimens.lunarZodiacInlineSize),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LunarCalendar.chiName(chi),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${range}h',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
