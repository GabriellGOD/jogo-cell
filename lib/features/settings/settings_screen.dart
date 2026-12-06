import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../../core/services/settings_service.dart';
import '../backup/backup_screen.dart';

const appVersion = '0.1.0';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = ServicesScope.of(context).settings;
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(l.settingsLanguage),
              subtitle: Text(settings.locale == null
                  ? l.settingsLanguageSystem
                  : languageAutonyms[settings.locale!.languageCode]!),
              onTap: () => _pickLanguage(context),
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: Text(l.settingsTheme),
              trailing: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto),
                      tooltip: l.themeSystem),
                  ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_outlined),
                      tooltip: l.themeLight),
                  ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_outlined),
                      tooltip: l.themeDark),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (s) => settings.setThemeMode(s.first),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.volume_up_outlined),
              title: Text(l.settingsSound),
              value: settings.sound,
              onChanged: settings.setSound,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.vibration),
              title: Text(l.settingsHaptics),
              value: settings.haptics,
              onChanged: settings.setHaptics,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: Text(l.settingsBackup),
              subtitle: Text(l.settingsBackupSoon),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const BackupScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(l.settingsPrivacy),
              subtitle: Text(l.settingsPrivacyText),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l.settingsAbout),
              subtitle: Text(l.settingsVersion(appVersion)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final settings = ServicesScope.read(context).settings;
    final l = context.l10n;
    final current = settings.locale?.languageCode;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            RadioGroup<String>(
              groupValue: current ?? '',
              onChanged: (v) => Navigator.of(c).pop(v),
              child: Column(
                children: [
                  RadioListTile<String>(value: '', title: Text(l.settingsLanguageSystem)),
                  for (final code in supportedLanguageCodes)
                    RadioListTile<String>(value: code, title: Text(languageAutonyms[code]!)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    await settings.setLocale(picked.isEmpty ? null : Locale(picked));
  }
}
