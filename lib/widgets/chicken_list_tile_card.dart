import 'package:do_x/widgets/surface/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// A shared rounded card for chicken feature lists.
///
/// Taps are handled by the surrounding [AppCard] rather than the [ListTile], so
/// the whole panel takes the press layer while held instead of only the tile
/// showing an ink highlight.
class ChickenListTileCard extends StatelessWidget {
  const ChickenListTileCard({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.margin,
    this.contentPadding,
    this.onTap,
    this.onLongPress,
    this.color,
  });

  final Widget title;
  final Widget? leading;
  final Widget? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? contentPadding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Tint that carries the row's state. Cards have no border, so the fill is
  /// the only place that signal can live.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: margin,
      color: color,
      radius: 16,
      onTap: onTap,
      onLongPress: onLongPress,
      child: ListTile(
        contentPadding: contentPadding,
        minVerticalPadding: 4,
        visualDensity: const VisualDensity(vertical: -1),
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: trailing,
      ),
    );
  }
}
