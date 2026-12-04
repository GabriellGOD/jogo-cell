import 'package:material_ui/material_ui.dart';

import '../core/services/services.dart';
import '../core/services/settings_service.dart';
import '../features/onboarding/nickname_screen.dart';
import 'l10n.dart';
import 'shell.dart';
import 'theme.dart';

class HubApp extends StatelessWidget {
  const HubApp({super.key, required this.services});

  final Services services;

  @override
  Widget build(BuildContext context) {
    return ServicesScope(
      services: services,
      child: ListenableBuilder(
        listenable: Listenable.merge([services.settings, services.identity]),
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (c) => c.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: services.settings.themeMode,
          locale: services.settings.locale,
          supportedLocales: [
            for (final code in supportedLanguageCodes) Locale(code),
          ],
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          localeResolutionCallback: resolveLocale,
          // O jogador pode jogar já; o nickname é pedido só uma vez.
          home: services.identity.hasNickname
              ? const AppShell()
              : const NicknameScreen(firstRun: true),
        ),
      ),
    );
  }
}

/// Idioma do aparelho se for suportado; senão, inglês.
Locale resolveLocale(Locale? device, Iterable<Locale> supported) {
  if (device != null) {
    for (final l in supported) {
      if (l.languageCode == device.languageCode) return l;
    }
  }
  return const Locale('en');
}
