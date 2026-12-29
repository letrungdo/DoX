import 'package:collection/collection.dart';
import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/utils/chicken_date.dart';
import 'package:material_ui/material_ui.dart';

/// A scrollable list of chicken records grouped by month, newest month first.
///
/// The title of the month being read stays pinned to the top until the next
/// month pushes it out. Months follow the calendar currently displayed, so in
/// lunar mode a leap month is a section of its own. Within a month, [items]
/// keep the order they were given in.
class ChickenMonthList<T> extends StatelessWidget {
  const ChickenMonthList({
    super.key,
    required this.items,
    required this.dateOf,
    required this.useLunar,
    required this.showYear,
    required this.itemBuilder,
    this.controller,
    this.header = const [],
  });

  final List<T> items;

  /// The stored (solar) date that decides which month an item belongs to.
  final DateTime Function(T item) dateOf;
  final bool useLunar;

  /// Whether the month titles name their year. Off when the list is already
  /// filtered to one year, where repeating it says nothing.
  final bool showYear;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final ScrollController? controller;

  /// Widgets that scroll away above the first month.
  final List<Widget> header;

  @override
  Widget build(BuildContext context) {
    final groups = groupBy(
      items,
      (item) => ChickenDate.monthOf(dateOf(item), useLunar: useLunar),
    );
    final months = groups.keys.toList()
      ..sort((a, b) => ChickenDate.compareMonths(b, a));

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (header.isNotEmpty)
          SliverToBoxAdapter(child: Column(children: header)),
        for (final month in months)
          SliverMainAxisGroup(
            key: ValueKey(month),
            slivers: [
              PinnedHeaderSliver(child: _MonthTitle(month, showYear: showYear)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimens.pagePadding,
                ),
                sliver: SliverList.builder(
                  itemCount: groups[month]!.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: Dimens.chickenListSpacing,
                    ),
                    child: itemBuilder(context, groups[month]![index]),
                  ),
                ),
              ),
            ],
          ),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ],
    );
  }
}

/// Opaque, so the cards scroll underneath the pinned title rather than
/// through it.
class _MonthTitle extends StatelessWidget {
  const _MonthTitle(this.month, {required this.showYear});

  final ChickenYearMonth month;
  final bool showYear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = context.colors.sectionTitle;
    return ColoredBox(
      color: context.theme.scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimens.pagePadding,
          vertical: 10,
        ),
        child: Row(
          spacing: 10,
          children: [
            Container(
              width: Dimens.chickenMonthMarkerWidth,
              height: Dimens.chickenMonthMarkerHeight,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(Dimens.radiusTiny),
              ),
            ),
            Expanded(
              child: Text(
                ChickenDate.formatMonth(l10n, month, showYear: showYear),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
