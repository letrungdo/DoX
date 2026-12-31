import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// What a page shows in place of its content when there is none: an icon, a
/// line saying why, and — where there is one — the way out.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actions = const [],
  });

  final IconData icon;
  final String message;

  /// Buttons under the message, the most likely one first.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: Dimens.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Dimens.modalItemSpacing,
          children: [
            Icon(
              icon,
              size: Dimens.emptyStateIconSize,
              color: context.theme.disabledColor,
            ),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (actions.isNotEmpty)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: Dimens.modalItemSpacing,
                runSpacing: Dimens.modalItemSpacing,
                children: actions,
              ),
          ],
        ),
      ),
    );
  }
}
