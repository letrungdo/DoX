import 'package:do_x/constants/app_const.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/theme/color_theme.dart';
import 'package:do_x/theme/surface_theme.dart';
import 'package:do_x/theme/text_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

extension ContextExtensions on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  ThemeData get theme => Theme.of(this);
  ColorTheme get colors => theme.extension<ColorTheme>()!;
  DoTextTheme get textTheme => theme.extension<DoTextTheme>()!;
  SurfaceTheme get surfaces => theme.extension<SurfaceTheme>()!;

  String get loadingId => "${AppConst.loadingIdPrefix}$hashCode";

  void showToast(String message, {bool isError = false}) {
    toastification.show(
      context: this,
      type: isError ? ToastificationType.error : ToastificationType.success,
      style: ToastificationStyle.flat,
      autoCloseDuration: const Duration(seconds: 4),
      title: Text(message),
      alignment: Alignment.topCenter,
      showProgressBar: false,
    );
  }

  /// Error snack bar tinted from the color scheme. A raw `Colors.red` bar keeps
  /// the theme's light-on-dark content color, which is unreadable in light mode.
  SnackBar errorSnackBar(String message) {
    final scheme = theme.colorScheme;
    return SnackBar(
      content: Text(
        message,
        style: TextStyle(
          color: scheme.onErrorContainer,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: scheme.errorContainer,
    );
  }
}
