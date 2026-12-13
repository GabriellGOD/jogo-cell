import 'package:material_ui/material_ui.dart';

import '../core/local/local_rewards_service.dart';
import '../core/services/services.dart';
import '../core/services/settings_service.dart';
import '../features/onboarding/nickname_screen.dart';
import 'l10n.dart';
import 'shell.dart';
import 'theme.dart';

class HubApp extends StatefulWidget {
  const HubApp({super.key, required this.services});

  final Services services;

  /// Recarrega todos os serviços do armazenamento (depois de importar um
  /// arquivo de progresso) e volta para a tela inicial.
  /// [message] aparece numa barra depois de recarregar.
  static Future<void> reload(BuildContext context, {String? message}) =>
      context.findAncestorStateOfType<_HubAppState>()!._reload(message);

  @override
  State<HubApp> createState() => _HubAppState();
}

class _HubAppState extends State<HubApp> {
  late Services services = widget.services;
  int _generation = 0;
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  Future<void> _reload(String? message) async {
    final storage = services.storage;
    if (storage == null) return;
    final rewards = services.rewards;
    final fresh = await Services.local(
      store: storage,
      sound: services.sound,
      ads: services.ads,
      time: services.time,
      trailLengthOf: rewards is LocalRewardsService ? rewards.trailLengthOf : null,
    );
    if (!mounted) return;
    setState(() {
      services = fresh;
      _generation++;
    });
    if (message != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _messenger.currentState?.showSnackBar(SnackBar(content: Text(message))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ServicesScope(
      key: ValueKey(_generation),
      services: services,
      child: ListenableBuilder(
        listenable: Listenable.merge([services.settings, services.identity]),
        builder: (context, _) => MaterialApp(
          scaffoldMessengerKey: _messenger,
          onGenerateTitle: (c) => c.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: services.settings.themeMode,
          locale: services.settings.locale,
          supportedLocales: [for (final code in supportedLanguageCodes) Locale(code)],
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
