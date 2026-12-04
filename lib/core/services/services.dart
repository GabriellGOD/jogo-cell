import 'package:material_ui/material_ui.dart';

import '../local/local_identity_service.dart';
import '../local/local_leaderboard_service.dart';
import '../local/local_progress_service.dart';
import '../local/local_settings_service.dart';
import '../storage/key_value_store.dart';
import 'identity_service.dart';
import 'leaderboard_service.dart';
import 'progress_service.dart';
import 'settings_service.dart';
import 'sound_service.dart';

/// Todos os serviços da plataforma, atrás de interfaces.
///
/// Hoje só existe a montagem [Services.local]. Quando houver servidor,
/// uma montagem `Services.online` troca as implementações de identidade e
/// rankings, e nenhuma tela precisa mudar.
class Services {
  const Services({
    required this.identity,
    required this.progress,
    required this.leaderboards,
    required this.settings,
    this.sound = const SilentSound(),
  });

  final IdentityService identity;
  final ProgressService progress;
  final LeaderboardService leaderboards;
  final SettingsService settings;

  /// Efeitos sonoros; mudos nos testes.
  final SoundService sound;

  static Future<Services> local({KeyValueStore? store, SoundService? sound}) async {
    final kv = store ?? await SharedPrefsStore.open();
    final identity = LocalIdentityService.load(kv);
    return Services(
      identity: identity,
      progress: LocalProgressService.load(kv),
      leaderboards: LocalLeaderboardService.load(kv, identity),
      settings: LocalSettingsService.load(kv),
      sound: sound ?? const SilentSound(),
    );
  }
}

/// Dá acesso aos serviços em qualquer tela: `ServicesScope.of(context)`.
class ServicesScope extends InheritedWidget {
  const ServicesScope({super.key, required this.services, required super.child});

  final Services services;

  static Services of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ServicesScope>()!.services;

  /// Para ações (toques, initState), sem se inscrever em reconstruções.
  static Services read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ServicesScope>()!.services;

  @override
  bool updateShouldNotify(ServicesScope oldWidget) =>
      services != oldWidget.services;
}
