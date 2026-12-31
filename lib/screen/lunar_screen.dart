import 'package:auto_route/auto_route.dart';
import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/extensions/widget_extensions.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/router/app_router.gr.dart';
import 'package:do_x/screen/core/tab_reselect.mixin.dart';
import 'package:do_x/utils/lunar_calendar.dart';
import 'package:do_x/utils/vietnam_holidays.dart';
import 'package:do_x/widgets/app_bar/app_bar_base.dart';
import 'package:do_x/widgets/app_scaffold.dart';
import 'package:do_x/widgets/confetti_overlay.dart';
import 'package:do_x/widgets/lunar_calendar_grid.dart';
import 'package:do_x/widgets/lunar_day_details.dart';
import 'package:do_x/widgets/surface/app_button.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/zodiac_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

@RoutePage()
class LunarScreen extends StatefulWidget {
  const LunarScreen({super.key});

  /// Stands in for today, so a test can open the page on a holiday.
  @visibleForTesting
  static DateTime? debugToday;

  @override
  State<LunarScreen> createState() => _LunarScreenState();
}

class _LunarScreenState extends State<LunarScreen> with TabReselect {
  /// Month currently focused in the calendar (drives the header + page).
  late DateTime _focusedDay;
  late DateTime _selected;
  final _scrollController = ScrollController();
  late final AppLifecycleListener _lifecycleListener;

  /// The day the page last took for today, to notice when it has changed.
  late DateTime _today;

  /// The last day greeted by [_greetToday]. Static, so that it outlives the
  /// page and lasts until the app is closed.
  static DateTime? _greetedDay;

  static DateTime get _currentDay =>
      DateUtils.dateOnly(LunarScreen.debugToday ?? DateTime.now());

  static final _firstDay = DateTime(2000);
  static final _lastDay = DateTime(2100, 12, 31);

  @override
  void initState() {
    super.initState();
    _selected = _currentDay;
    _focusedDay = _selected;
    _today = _selected;
    _lifecycleListener = AppLifecycleListener(onResume: _rollOverToday);
    // The overlay cannot take an entry while this page is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _greetToday();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The confetti flies above every tab, so it has to leave with this one.
    if (!Visibility.of(context)) ConfettiOverlay.clear();
  }

  @override
  void dispose() {
    ConfettiOverlay.clear();
    _lifecycleListener.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  String get tabRouteName => LunarRoute.name;

  @override
  ScrollController get tabScrollController => _scrollController;

  /// This page has nothing to fetch, so "reload" means jumping the calendar
  /// back to today.
  @override
  Future<void> onTabRefresh() async {
    _moveTo(_currentDay);
    _greetToday();
  }

  /// The app is often reopened days later with this page still alive. A page
  /// resting on today follows it; a day the user picked stays picked.
  void _rollOverToday() {
    final today = _currentDay;
    if (today == _today) return;
    setState(() {
      if (_selected == _today) {
        _selected = today;
        _focusedDay = today;
      }
      _today = today;
    });
  }

  void _moveTo(DateTime day, {DateTime? focused}) {
    setState(() {
      _selected = day;
      _focusedDay = focused ?? day;
    });
  }

  /// Opens a day the user asked for, which is celebrated every time.
  void _select(DateTime day, {DateTime? focused}) {
    _moveTo(day, focused: focused);
    _celebrate(day);
  }

  /// Celebrates today without being asked, so only once: every switch into the
  /// tab lands on today again.
  void _greetToday() {
    final today = _currentDay;
    if (_greetedDay == today) return;
    _greetedDay = today;
    _celebrate(today);
  }

  /// Throws confetti when [day] is a holiday worth celebrating.
  void _celebrate(DateTime day) {
    if (VietnamHoliday.of(day).any((h) => h.isFestive)) {
      ConfettiOverlay.show(context);
    }
  }

  /// Opens a day picked from outside the calendar, bringing the calendar and
  /// its details back into view.
  void _showDay(DateTime day) {
    _select(day);
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _shiftMonth(int delta) {
    final target = DateTime(_focusedDay.year, _focusedDay.month + delta);
    setState(() {
      _focusedDay = target.isBefore(_firstDay)
          ? _firstDay
          : (target.isAfter(_lastDay) ? _lastDay : target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      appBar: DoAppBar(
        title: l10n.lunarCalendar,
        actions: [
          // Labelled, because the icon alone does not say that it jumps
          // back to today.
          AppButton(
            accent: context.surfaces.primarySoft,
            foreground: context.theme.colorScheme.primary,
            radius: Dimens.radiusControlSmall,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: () => _showDay(_currentDay),
            child: SizedBox(
              height: Dimens.appBarActionSize,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  const Icon(Icons.today_rounded, size: 18),
                  Text(l10n.lunarToday),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        // Padding inside the cap, never around it: that is what keeps a card
        // here the same width as a card on any other page.
        child: Padding(
          // The page runs to the bottom edge; the inset goes after the last
          // card so it can still be scrolled clear of the home indicator.
          padding: Dimens.screenPadding.copyWith(
            bottom: Dimens.pagePadding + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            children: [
              _buildCalendarCard(context),
              const SizedBox(height: Dimens.cardSpacing),
              LunarDayDetails(date: _selected),
              const SizedBox(height: Dimens.cardSpacing),
              _buildUpcomingCard(context),
            ],
          ),
        ).contentConstrainedBox(),
      ),
    );
  }

  Widget _buildCalendarCard(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        child: Column(
          children: [
            _buildMonthHeader(context),
            const SizedBox(height: 8),
            _buildTableCalendar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthHeader(BuildContext context) {
    final localeName = Localizations.localeOf(context).toString();
    final title = DateFormat.yMMMM(localeName).format(_focusedDay);

    // The lunar year turns in the middle of a January or February, so such a
    // month carries both years and the day the new one starts.
    int lunarYearOn(int month, int day) =>
        LunarCalendar.solarToLunar(day, month, _focusedDay.year).year;
    final month = _focusedDay.month;
    final year = lunarYearOn(month, 1);
    final nextYear = lunarYearOn(
      month,
      DateUtils.getDaysInMonth(_focusedDay.year, month),
    );
    final l10n = context.l10n;

    return Row(
      children: [
        AppIconButton(
          icon: Icons.chevron_left_rounded,
          onPressed: () => _shiftMonth(-1),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                _capitalize(title),
                style: context.theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                children: [
                  _buildYearLabel(
                    context,
                    year,
                    l10n.lunarYearOf(LunarCalendar.canChiOfYear(year)),
                  ),
                  if (nextYear != year)
                    _buildYearLabel(
                      context,
                      nextYear,
                      l10n.lunarYearFrom(
                        LunarCalendar.canChiOfYear(nextYear),
                        DateFormat.Md(localeName)
                            .format(LunarCalendar.lunarToSolar(1, 1, nextYear)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        AppIconButton(
          icon: Icons.chevron_right_rounded,
          onPressed: () => _shiftMonth(1),
        ),
      ],
    );
  }

  Widget _buildYearLabel(BuildContext context, int lunarYear, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: ZodiacIcon(
            chi: LunarCalendar.chiOfYear(lunarYear),
            size: Dimens.lunarZodiacInlineSize,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: context.theme.textTheme.bodyMedium?.copyWith(
              color: context.theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTableCalendar(BuildContext context) {
    return LunarCalendarGrid(
      firstDay: _firstDay,
      lastDay: _lastDay,
      focusedDay: _focusedDay,
      selectedDay: _selected,
      showHolidays: true,
      onDaySelected: (selected, focused) => _select(
        DateTime(selected.year, selected.month, selected.day),
        focused: focused,
      ),
      onPageChanged: (focused) => setState(() => _focusedDay = focused),
    );
  }

  Widget _buildUpcomingCard(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.theme.colorScheme;
    final localeName = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);

    return AppCard(
      margin: EdgeInsets.zero,
      padding: Dimens.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LunarSectionTitle(
            icon: Icons.celebration_rounded,
            title: l10n.lunarUpcoming,
          ),
          for (final (:date, :holiday) in VietnamHoliday.upcoming(now)) ...[
            const SizedBox(height: Dimens.rowSpacing),
            AppCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
              radius: Dimens.radiusControlSmall,
              onTap: () => _showDay(date),
              child: Row(
                children: [
                  _buildDateLeaf(
                    context,
                    date,
                    isDayOff: holiday.isDayOff(date.year),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.lunarHolidayName(holiday.name),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: holiday.isDayOff(date.year)
                                ? context.colors.danger
                                : null,
                          ),
                        ),
                        Text(
                          _capitalize(DateFormat.yMEd(localeName).format(date)),
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    // Counted in UTC, where every day is 24 hours long.
                    l10n.lunarInDays(
                      DateTime.utc(
                        date.year,
                        date.month,
                        date.day,
                      ).difference(today).inDays,
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The day and month of a holiday as a small calendar leaf, red on a day off.
  Widget _buildDateLeaf(
    BuildContext context,
    DateTime date, {
    required bool isDayOff,
  }) {
    final localeName = Localizations.localeOf(context).toString();
    final color = isDayOff
        ? context.colors.danger
        : context.theme.colorScheme.primary;
    return ExcludeSemantics(
      child: Container(
        width: Dimens.lunarDateLeafWidth,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: isDayOff
              ? context.colors.dangerSoft
              : context.surfaces.primarySoft,
          borderRadius: BorderRadius.circular(Dimens.radiusSmall),
        ),
        child: Column(
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 20,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            // Shrinks rather than wraps: "Tháng 12" in large text.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                DateFormat.MMM(localeName).format(date),
                style: TextStyle(fontSize: 12, height: 1.2, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
