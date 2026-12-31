import 'package:material_ui/material_ui.dart';

/// Pins a page's filter rows under the app bar at a fixed height, on an opaque
/// background so the grid scrolls underneath rather than through them.
class PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  const PinnedHeaderDelegate({
    required this.height,
    required this.color,
    required this.child,
  });

  final double height;
  final Color color;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: height,
      child: ColoredBox(color: color, child: child),
    );
  }

  @override
  bool shouldRebuild(PinnedHeaderDelegate oldDelegate) {
    return oldDelegate.height != height ||
        oldDelegate.color != color ||
        oldDelegate.child != child;
  }
}
