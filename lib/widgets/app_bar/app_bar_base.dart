import 'package:do_x/constants/dimens.dart';
import 'package:do_x/utils/device_type.dart';
import 'package:do_x/widgets/focusable_tap.dart';
import 'package:material_ui/material_ui.dart';

class DoAppBar extends StatefulWidget implements PreferredSizeWidget {
  const DoAppBar({
    super.key,
    this.title, //
    this.titleStyle,
    this.titleSuffix,
    this.titleSuffixSpacing = 8,
    this.onTitleTap,
    this.subtitle,
    this.titleMaxLines = 1,
    this.height = Dimens.appBarHeight,
    this.leading,
    this.leadingWidth,
    this.actions,
    this.backgroundColor,
    this.bottom,
  });
  final String? title;

  /// Overrides the default app bar title style, e.g. a smaller font so a long
  /// title still fits [titleMaxLines].
  final TextStyle? titleStyle;

  /// `null` shows the whole title, wrapping over as many lines as needed.
  final int? titleMaxLines;

  /// Sits right after [title], e.g. an `AppBarSyncIcon` that spins while data
  /// is being fetched.
  final Widget? titleSuffix;

  /// Gap between [title] and [titleSuffix]. Tighten it when the suffix opens
  /// with a caret, which reads as part of the title rather than beside it.
  final double titleSuffixSpacing;

  /// Makes the title block tappable, for a screen whose title doubles as the
  /// entry point to a picker.
  final VoidCallback? onTitleTap;

  /// Displayed below the [title].
  final Widget? subtitle;

  final double height;
  final Widget? leading;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final PreferredSizeWidget? bottom;

  /// Default 56
  final double? leadingWidth;

  @override
  State<DoAppBar> createState() => _DoAppBarState();

  @override
  Size get preferredSize =>
      Size.fromHeight(height + (bottom?.preferredSize.height ?? 0));
}

class _DoAppBarState extends State<DoAppBar> {
  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final titleSuffix = widget.titleSuffix;
    final subtitle = widget.subtitle;

    Widget? titleWidget;
    if (title != null) {
      titleWidget = Text(
        title,
        style: widget.titleStyle,
        maxLines: widget.titleMaxLines,
        overflow: widget.titleMaxLines == null
            ? TextOverflow.clip
            : TextOverflow.ellipsis,
      );

      if (titleSuffix != null) {
        titleWidget = Row(
          spacing: widget.titleSuffixSpacing,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: titleWidget),
            titleSuffix,
          ],
        );
      }

      if (subtitle != null) {
        titleWidget = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [titleWidget, subtitle],
        );
      }

      if (widget.onTitleTap != null) {
        // Focusable, not a bare detector: on a page whose title *is* a control
        // — the movie browser hangs its server picker off it — a detector
        // leaves the remote no way to reach it at all, and the D-pad walks
        // straight past the title from the body to the tab rail.
        titleWidget = FocusableTap(
          onTap: widget.onTitleTap,
          child: titleWidget,
        );
      }
    }

    return AppBar(
      backgroundColor: widget.backgroundColor,
      title: titleWidget,
      leading: widget.leading,
      // No back arrow on a television: the remote has a Back key of its own,
      // and an arrow on screen was one more stop for the D-pad to walk past.
      automaticallyImplyLeading: !deviceType.isTv,
      leadingWidth: widget.leadingWidth,
      // AppBar stretches actions to the full toolbar height; centring keeps a
      // square button square, with room above and below it in the bar.
      actions: widget.actions?.map((action) => Center(child: action)).toList(),
      toolbarHeight: widget.height,
      actionsPadding: const EdgeInsets.only(right: 10),
      bottom: widget.bottom,
    );
  }
}
