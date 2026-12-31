import 'package:do_x/gen/assets.gen.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Confetti thrown once over the whole screen, bars included.
///
/// It lives in the root overlay rather than in the page that asked for it, lets
/// every touch through, and removes itself when the last piece has landed.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay._({super.key, required this.onDone});

  final VoidCallback onDone;

  static OverlayEntry? _current;

  /// Throws the confetti, starting over if some is still in the air. Does
  /// nothing for a user who asked the system for less motion.
  static void show(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    clear();
    // One key per throw, made outside the builder: the overlay rebuilds its
    // entries on every navigation, and a new key there would start over.
    final key = UniqueKey();
    final entry = OverlayEntry(
      builder: (_) => ConfettiOverlay._(key: key, onDone: clear),
    );
    _current = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  /// Takes down whatever is still in the air.
  static void clear() {
    final entry = _current;
    _current = null;
    if (entry == null) return;
    entry.remove();
    entry.dispose();
  }

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status.isCompleted) widget.onDone();
    });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: Lottie.asset(
              Assets.animation.confetti,
              controller: _controller,
              // The cannons sit in the bottom corners, so a wide screen gives
              // up the top of the drawing, never the bottom.
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              frameRate: FrameRate.max,
              onLoaded: (composition) => _controller
                ..duration = composition.duration
                ..forward(),
              // Decoration only: without it the page is still whole.
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
