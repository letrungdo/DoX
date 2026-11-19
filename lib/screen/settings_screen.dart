import 'package:auto_route/auto_route.dart';
import 'package:do_x/constants/dimens.dart';
import 'package:do_x/extensions/widget_extensions.dart';
import 'package:do_x/l10n/app_localizations.dart';
import 'package:do_x/screen/settings/page_layout_editor.dart';
import 'package:do_x/utils/device_type.dart';
import 'package:do_x/view_model/app_view_model.dart';
import 'package:do_x/widgets/app_bar/app_bar_base.dart';
import 'package:do_x/widgets/app_scaffold.dart';
import 'package:do_x/widgets/surface/app_card.dart';
import 'package:do_x/widgets/setting_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

@RoutePage()
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appVm = context.watch<AppViewModel>();

    return AppScaffold(
      appBar: DoAppBar(title: l10n.settings),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          SettingCard(
            icon: Icons.language_rounded,
            color: Colors.blue,
            title: Text(l10n.language),
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<Locale>(
                // The same fallback the app itself renders with, or the row
                // reports English while everything around it is in Vietnamese.
                value: appVm.locale ?? AppViewModel.defaultLocale,
                isDense: true,
                borderRadius: BorderRadius.circular(Dimens.radiusControl),
                onChanged: (newLocale) {
                  if (newLocale != null) appVm.setLocale(newLocale);
                },
                items: [
                  DropdownMenuItem(
                    value: const Locale('en'),
                    child: Text(l10n.english),
                  ),
                  DropdownMenuItem(
                    value: const Locale('vi'),
                    child: Text(l10n.vietnamese),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SettingCard(
            icon: Icons.palette_outlined,
            color: Theme.of(context).colorScheme.primary,
            title: Text(l10n.themeMode),
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<ThemeMode>(
                value: appVm.themeMode,
                isDense: true,
                borderRadius: BorderRadius.circular(Dimens.radiusControl),
                onChanged: (newMode) {
                  if (newMode != null) appVm.setThemeMode(newMode);
                },
                items: [
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text(l10n.system),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text(l10n.light),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text(l10n.dark),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildLayoutCard(context, l10n, appVm),
        ],
      ),
    );
  }

  /// Lets the user decide what the app looks like: drag to reorder within a
  /// section, or use the move button to send a page from the bottom bar to the
  /// menu and back.
  Widget _buildLayoutCard(
    BuildContext context,
    AppLocalizations l10n,
    AppViewModel appVm,
  ) {
    return AppCard(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(
                      Dimens.radiusControlSmall,
                    ),
                  ),
                  child: const Icon(
                    Icons.swap_vert_rounded,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.pageLayout,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        l10n.menuTabAlwaysPinned,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (deviceType.isTv)
                        Text(
                          l10n.pageLayoutTvHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const PageLayoutEditor(),
          const SizedBox(height: 8),
        ],
      ).contentConstrainedBox(),
    );
  }
}
