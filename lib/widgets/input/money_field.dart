import 'package:do_x/constants/app_const.dart';
import 'package:do_x/constants/dimens.dart';
import 'package:do_x/widgets/input/app_text_field.dart';
import 'package:do_x/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:do_x/widgets/input/formatters/thousands_separator_input_formatter.dart';

/// Money input: a currency unit on the right, thousands separators added
/// while typing.
///
/// When [showSuggestions] is true, a bar above the keyboard offers one-tap
/// amounts while the field is focused, capped at 50 million:
/// - empty field: the [presetSuggestions] for this field (e.g. chick prices),
/// - after typing: length-aware completions, e.g. "25" -> 25k / 250k / 2.5tr,
///   suppressed once the typed number already looks full (5+ digits).
class MoneyField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  /// Whether to show the one-tap suggestion bar above the keyboard.
  final bool showSuggestions;

  /// Amounts offered while the field is still empty. Use to seed
  /// context-specific defaults (e.g. chick prices vs. adult-bird prices).
  final List<int>? presetSuggestions;

  /// Maximum amount offered in the suggestion bar. Defaults to 50 million.
  final int maxSuggestion;

  /// The unit shown at the right edge. Defaults to đồng; pass "$" for a field
  /// that holds dollars, which also turns the suggestion bar off — its amounts
  /// are scaled for đồng and mean nothing next to a dollar price.
  final String suffixText;

  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.autofocus = false,
    this.showSuggestions = true,
    this.presetSuggestions,
    this.maxSuggestion = AppConst.moneySuggestionDefault,
    this.suffixText = "đ",
  });

  @override
  State<MoneyField> createState() => _MoneyFieldState();
}

class _MoneyFieldState extends State<MoneyField> {
  final FocusNode _focusNode = FocusNode();
  OverlayEntry? _overlayEntry;

  /// Completions smaller than this are too noisy to offer (e.g. "2.5k").
  static const int _minSuggestion = 10000;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    widget.controller.removeListener(_onControllerChanged);
    _removeOverlay();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _isDong => widget.suffixText == "đ";

  bool get _suggestionsEnabled => widget.showSuggestions && _isDong;

  void _onFocusChanged() {
    if (_focusNode.hasFocus && _suggestionsEnabled) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _onControllerChanged() => _overlayEntry?.markNeedsBuild();

  void _showOverlay() {
    if (_overlayEntry != null) return;
    _overlayEntry = OverlayEntry(builder: _buildSuggestionBar);
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  /// Digits currently in the field (thousands separators stripped).
  String get _rawDigits {
    final text = widget.controller.text;
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (c.compareTo('0') >= 0 && c.compareTo('9') <= 0) buffer.write(c);
    }
    return buffer.toString();
  }

  List<int> _suggestions() {
    final raw = _rawDigits;
    final maxSugg = widget.maxSuggestion;
    // Nothing typed yet: offer this field's preset amounts.
    if (raw.isEmpty) {
      final presets = widget.presetSuggestions;
      if (presets == null) return const [];
      return presets.where((v) => v <= maxSugg).toList();
    }
    final base = int.tryParse(raw);
    if (base == null || base == 0) return const [];
    // Offer round "×10" completions above what's typed, e.g. "25" -> 25k/250k/
    // 2.5tr, "10000" -> 100k/1tr/10tr. Bounded to [10k, maxSugg], so the list
    // stays short (at most a handful of chips) whatever the input length.
    final result = <int>[];
    for (var value = base * 10; value <= maxSugg; value *= 10) {
      if (value >= _minSuggestion) result.add(value);
    }
    return result;
  }

  void _applySuggestion(int value) {
    final formatted = _formatThousands(value.toString());
    widget.controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    widget.onChanged?.call(formatted);
  }

  Widget _buildSuggestionBar(BuildContext overlayContext) {
    final suggestions = _suggestions();
    if (suggestions.isEmpty) return const SizedBox.shrink();

    final mq = MediaQuery.of(overlayContext);
    final theme = Theme.of(context);
    final surfaces = context.surfaces;

    return Positioned(
      left: 0,
      right: 0,
      bottom: mq.viewInsets.bottom,
      // Floats over the page above the keyboard, so it is one of the few
      // surfaces that keeps a shadow; the hairline marks its top edge where
      // the shadow is faint.
      child: DecoratedBox(
        decoration: BoxDecoration(boxShadow: surfaces.floatShadow),
        child: Material(
          color: surfaces.elevated,
          elevation: 0,
          shape: Border(
            top: BorderSide(color: surfaces.hairline, width: Dimens.hairline),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                itemCount: suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final value = suggestions[index];
                  return ActionChip(
                    label: Text(_formatCompact(value)),
                    labelStyle: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                    backgroundColor: theme.colorScheme.surface,
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.6,
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _applySuggestion(value),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      focusNode: _focusNode,
      label: widget.label,
      hint: widget.hint,
      errorText: widget.errorText,
      suffixText: widget.suffixText,
      // Only đồng is always whole; a dollar price needs its cents.
      keyboardType: _isDong
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        ThousandsSeparatorInputFormatter(decimalComma: !_isDong),
      ],
      onChanged: widget.onChanged,
      autofocus: widget.autofocus,
    );
  }
}

/// Compact money label for chips: 25,000 -> "25k", 1,500,000 -> "1.5tr".
String _formatCompact(int value) {
  if (value >= 1000000) return '${_trimZeros(value / 1000000)}tr';
  if (value >= 1000) return '${_trimZeros(value / 1000)}k';
  return value.toString();
}

/// "1.0" -> "1", "1.5" -> "1.5" (drops a trailing ".0").
String _trimZeros(double v) {
  return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

/// Formats an integer string with thousands separators (no decimals).
String _formatThousands(String intText) {
  final buffer = StringBuffer();
  for (var i = 0; i < intText.length; i++) {
    if (i > 0 && (intText.length - i) % 3 == 0) buffer.write(',');
    buffer.write(intText[i]);
  }
  return buffer.toString();
}
