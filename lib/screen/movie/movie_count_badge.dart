import 'dart:async';

import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// How many films of the list have been loaded, over the corner of the grid.
///
/// Shown while the list moves and gone shortly after it stops: it is about how
/// far down the viewer is, and left up it would cover the poster in the corner
/// for as long as they look at the page.
class MovieCountBadge extends StatefulWidget {
  const MovieCountBadge({
    super.key,
    required this.scrollController,
    required this.loaded,
    required this.total,
  });

  final ScrollController scrollController;
  final int loaded;

  /// 0 while the server has not said.
  final int total;

  @override
  State<MovieCountBadge> createState() => _MovieCountBadgeState();
}

class _MovieCountBadgeState extends State<MovieCountBadge> {
  static const _lingerDuration = Duration(milliseconds: 1200);
  static const _fadeDuration = Duration(milliseconds: 200);

  bool _isVisible = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(MovieCountBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController == widget.scrollController) return;
    oldWidget.scrollController.removeListener(_onScroll);
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_lingerDuration, () {
      if (mounted) setState(() => _isVisible = false);
    });
    if (!_isVisible) setState(() => _isVisible = true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _isVisible ? 1 : 0,
        duration: _fadeDuration,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(Dimens.radiusControlSmall),
          ),
          child: Text(
            context.l10n.movieCountStatus(
              widget.loaded,
              widget.total > 0 ? widget.total.toString() : '...',
            ),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
