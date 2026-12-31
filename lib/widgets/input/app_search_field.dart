import 'package:do_x/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// The search box of a page: a magnifier, the words, and a button that clears
/// them for exactly as long as there are any.
///
/// The button follows [controller] itself, not the page around the box: a page
/// that waits for the typing to pause rebuilds late, and a clear button that
/// arrives with it is missing just when it is wanted.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.prefix = const Icon(Icons.search_rounded),
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;

  /// Called for every edit, and with an empty string by the clear button.
  final ValueChanged<String> onChanged;

  /// The keyboard's Search key.
  final ValueChanged<String>? onSubmitted;

  /// Replaces what the Search key does to the focus, for a television page
  /// that sends the remote to its results.
  final VoidCallback? onEditingComplete;

  final Widget prefix;

  void _clear() {
    controller.clear();
    onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onEditingComplete: onEditingComplete,
        textInputAction: TextInputAction.search,
        onTapOutside: (_) => focusNode.unfocus(),
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: prefix,
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: context.l10n.clearSearch,
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: _clear,
                ),
        ),
      ),
    );
  }
}
