import 'package:do_x/widgets/input/app_input_decoration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Rounded text field styled with [appInputDecoration].
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String? hint;
  final String? prefixText;
  final String? suffixText;
  final Widget? suffixIcon;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool obscureText;
  final TextCapitalization textCapitalization;

  const AppTextField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.label,
    this.hint,
    this.prefixText,
    this.suffixText,
    this.suffixIcon,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.style,
    this.onChanged,
    this.autofocus = false,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      style: style,
      onChanged: onChanged,
      autofocus: autofocus,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      decoration: appInputDecoration(
        context,
        label,
        hint: hint,
        prefixText: prefixText,
        suffixText: suffixText,
        suffixIcon: suffixIcon,
        errorText: errorText,
      ),
    );
  }
}
