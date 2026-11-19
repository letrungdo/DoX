import 'package:do_x/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
