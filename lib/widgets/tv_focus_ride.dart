import 'dart:async';

import 'package:do_x/constants/dimens.dart';
import 'package:do_x/utils/device_type.dart';
import 'package:material_ui/material_ui.dart';

/// Parks a grid tile the remote has just reached half way up its viewport.
///
/// Nothing else scrolls the grid for the focus, so a tile reached with an
/// arrow is otherwise left flush against an edge: its lift and its focus ring
/// cut off on the clip boundary, and no sight of the row after it to say the
/// grid carries on. Television only — a phone moves its own grid with a thumb,
/// and a tap must not make the list jump under it.
class TvFocusRide extends StatelessWidget {
  const TvFocusRide({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      // Not a stop of its own on the way round the grid — the tile's own node
      // is that. This one only listens.
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (hasFocus) => _rideIntoView(context, hasFocus),
      child: child,
    );
  }

  void _rideIntoView(BuildContext context, bool hasFocus) {
    if (!hasFocus || !deviceType.isTv) return;
    unawaited(
      Scrollable.ensureVisible(
        context,
        alignment: Dimens.tvFocusScrollAlignment,
        duration: Dimens.tvFocusScrollDuration,
      ),
    );
  }
}
