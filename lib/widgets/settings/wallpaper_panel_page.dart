import 'package:flutter/cupertino.dart' show CupertinoIcons;
/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:flauncher/liquid/upload_page.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flauncher/widgets/settings/gradient_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';

import 'package:flauncher/widgets/rounded_switch_list_tile.dart';

class WallpaperPanelPage extends StatelessWidget {
  static const String routeName = "wallpaper_panel";

  @override
  Widget build(BuildContext context) {
    AppLocalizations localizations = AppLocalizations.of(context)!;

    return Column(
        children: [
          Text(localizations.wallpaper, style: Theme.of(context).textTheme.titleLarge),
          Divider(),
          FocusableSettingsTile(
            autofocus: true,
            leading: const Icon(CupertinoIcons.device_phone_portrait),
            title: Text('Subir desde el movil', style: Theme.of(context).textTheme.bodyMedium),
            onPressed: () => showDialog(context: context, builder: (_) => const UploadDialog()),
          ),
          FocusableSettingsTile(
            leading: const Icon(CupertinoIcons.photo),
            title: Text('Paisaje de Cristal', style: Theme.of(context).textTheme.bodyMedium),
            onPressed: () => context.read<WallpaperService>().useCristal(),
          ),
          Consumer<SettingsService>(
            builder: (_, settings, __) {
              return RoundedSwitchListTile(
                title: Text(localizations.timeBasedWallpaper),
                secondary: Icon(CupertinoIcons.clock),
                value: settings.timeBasedWallpaperEnabled,
                onChanged: (value) => settings.setTimeBasedWallpaperEnabled(value),
              );
            }
          ),
          Consumer<SettingsService>(
            builder: (_, settings, __) {
              if (settings.timeBasedWallpaperEnabled) {
                return Column(
                  children: [
                    FocusableSettingsTile(
                      leading: Icon(Icons.wb_sunny),
                      title: Text(localizations.pickDayWallpaper),
                      onPressed: () => _pickWallpaper(context, (s) => s.pickWallpaperDay(), localizations),
                    ),
                    FocusableSettingsTile(
                      leading: Icon(Icons.nights_stay),
                      title: Text(localizations.pickNightWallpaper),
                      onPressed: () => _pickWallpaper(context, (s) => s.pickWallpaperNight(), localizations),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    FocusableSettingsTile(
                      leading: Icon(CupertinoIcons.color_filter),
                      title: Text(localizations.gradient, style: Theme.of(context).textTheme.bodyMedium),
                      onPressed: () => Navigator.of(context).pushNamed(GradientPanelPage.routeName),
                    ),
                    FocusableSettingsTile(
                      leading: Icon(CupertinoIcons.doc),
                      title: Text(localizations.picture, style: Theme.of(context).textTheme.bodyMedium),
                      onPressed: () => _pickWallpaper(context, (s) => s.pickWallpaper(), localizations),
                    ),
                  ],
                );
              }
            }
          ),
        ],
    );
  }

  Future<void> _pickWallpaper(BuildContext context, Future<void> Function(WallpaperService) action, AppLocalizations localizations) async {
    try {
      await action(context.read<WallpaperService>());
    } on NoFileExplorerException {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: Duration(seconds: 8),
          content: Row(
            children: [
              Icon(CupertinoIcons.exclamationmark_circle, color: Colors.red),
              SizedBox(width: 8),
              Text(localizations.dialogTextNoFileExplorer)
            ],
          ),
        ),
      );
    }
  }
}
