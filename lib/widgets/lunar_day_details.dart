import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/utils/almanac.dart';
import 'package:do_x/utils/lunar_calendar.dart';
import 'package:do_x/utils/vietnam_holidays.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/surface/surface_scope.dart';
import 'package:do_x/widgets/zodiac_icon.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Everything the Lunar tab says about one solar day: its dates and holidays,
/// what the folk almanac advises, and its good hours.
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
            children: [
              ZodiacIcon(chi: dayChi, size: Dimens.lunarZodiacHeroSize),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weekday[0].toUpperCase() + weekday.substring(1),
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.lunarFullDate(
                        lunar.day,
                        lunar.month,
                        lunar.isLeap ? ' (${l10n.lunarLeapMonth})' : '',
                      ),
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.lunarLunarDate} · '
                      '${l10n.lunarWeekNumber(Almanac.isoWeek(date))}',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final holiday in VietnamHoliday.of(date))
                _Pill(
                  icon: Icons.celebration_rounded,
                  label: holiday.isDayOff(y)
                      ? '${l10n.lunarHolidayName(holiday.name)} · '
                            '${l10n.lunarDayOff}'
                      : l10n.lunarHolidayName(holiday.name),
                  color: holiday.isDayOff(y)
                      ? context.colors.danger
                      : context.colors.info,
                ),
              _Pill(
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
                _Pill(
                  icon: Icons.warning_amber_rounded,
                  label: l10n.lunarTamNuong,
                  color: context.colors.warning,
                ),
              if (Almanac.isNguyetKy(lunar.day))
                _Pill(
                  icon: Icons.warning_amber_rounded,
                  label: l10n.lunarNguyetKy,
                  color: context.colors.warning,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _PillarTile(
                label: l10n.lunarCanChiDay,
                name: LunarCalendar.canChiOfDay(d, m, y),
                chi: dayChi,
              ),
              const SizedBox(width: 8),
              _PillarTile(
                label: l10n.lunarCanChiMonth,
                name: LunarCalendar.canChiOfMonth(lunar.month, lunar.year),
                chi: LunarCalendar.chiOfMonth(lunar.month),
              ),
              const SizedBox(width: 8),
              _PillarTile(
                label: l10n.lunarCanChiYear,
                name: LunarCalendar.canChiOfYear(lunar.year),
                chi: LunarCalendar.chiOfYear(lunar.year),
              ),
            ],
          ),
        ],
      ),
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
            title: l10n.lunarShouldDo,
            activities: officer.good,
          ),
          const SizedBox(height: 14),
          _AdviceRow(
            icon: Icons.cancel_rounded,
            color: context.colors.danger,
            title: l10n.lunarShouldAvoid,
            activities: officer.avoid,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.lunarFolkNote,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
          const Divider(height: 24),
          _FactRow(
            label: l10n.lunarOfficer,
            value: l10n.lunarOfficerName(officer.name),
          ),
          _FactRow(
            label: l10n.lunarConflictAge,
            value: LunarCalendar.chiName(conflict),
            chi: conflict,
          ),
          _FactRow(
            label: l10n.lunarHarmoniousAges,
            value: Almanac.harmoniousChis(dayChi)
                .map(LunarCalendar.chiName)
                .join(', '),
          ),
          _FactRow(
            label: l10n.lunarSolarTerm,
            value: LunarCalendar.solarTerm(d, m, y),
          ),
          _FactRow(
            label: l10n.lunarNextSolarTerm,
            value:
                '${nextTerm.name} · '
                '${DateFormat.yMd(localeName).format(nextTerm.date)}',
          ),
          _FactRow(
            label: l10n.lunarTide,
            value: l10n.lunarTideName(LunarCalendar.tide(lunar.day).name),
          ),
          _FactRow(
            label: l10n.lunarCanChiHour,
            value: LunarCalendar.canChiOfZiHour(d, m, y),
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
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 8.0;
              // Six hours a day: rows of six, three or two all come out even.
              final fit =
                  (constraints.maxWidth + gap) ~/
                  (Dimens.lunarHourTileMinWidth + gap);
              final columns = fit >= 6 ? 6 : (fit >= 3 ? 3 : 2);
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final hour in hours)
                    SizedBox(
                      // Floored so rounding never pushes the last one down.
                      width: width.floorToDouble(),
                      child: _HourTile(chi: hour.chi, range: hour.range),
                    ),
                ],
              );
            },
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

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});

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

/// One of the day, month and year pillars with its animal.
class _PillarTile extends StatelessWidget {
  const _PillarTile({
    required this.label,
    required this.name,
    required this.chi,
  });

  final String label;
  final String name;
  final int chi;

  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: context.tintOnSurface(scheme.primary, amount: 0.08),
          borderRadius: BorderRadius.circular(Dimens.radiusControlSmall),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                ZodiacIcon(chi: chi, size: Dimens.lunarZodiacInlineSize),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdviceRow extends StatelessWidget {
  const _AdviceRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.activities,
  });

  final IconData icon;
  final Color color;
  final String title;
  final List<AlmanacActivity> activities;

  @override
  Widget build(BuildContext context) {
    final names = activities
        .map((a) => context.l10n.lunarActivityName(a.name))
        .join(', ');
    return Row(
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
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value, this.chi});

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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: context.tintOnSurface(scheme.primary, amount: 0.08),
        borderRadius: BorderRadius.circular(Dimens.radiusControlSmall),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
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
