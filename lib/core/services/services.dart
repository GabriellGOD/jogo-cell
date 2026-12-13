import 'package:material_ui/material_ui.dart';

import '../local/local_identity_service.dart';
import '../local/local_leaderboard_service.dart';
import '../local/local_progression_service.dart';
import '../local/local_progress_service.dart';
import '../local/local_rewards_service.dart';
import '../local/local_saved_game_service.dart';
import '../local/local_settings_service.dart';
import '../local/local_wallet_service.dart';
import '../storage/key_value_store.dart';
import 'identity_service.dart';
import 'leaderboard_service.dart';
import 'progress_service.dart';
import 'progression_service.dart';
import 'rewards_service.dart';
import 'saved_game_service.dart';
import 'settings_service.dart';
import 'sound_service.dart';
import 'time_service.dart';
import 'wallet_service.dart';

export '../storage/key_value_store.dart' show KeyValueStore;
export 'progression_service.dart';
export 'rewards_service.dart';
export 'saved_game_service.dart';
export 'time_service.dart';
export 'wallet_service.dart';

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
    required this.wallet,
    required this.ads,
    required this.store,
    required this.saved,
    required this.rewards,
    required this.progression,
    required this.time,
    this.sound = const SilentSound(),
    this.storage,
  });

  final IdentityService identity;
  final ProgressService progress;
  final LeaderboardService leaderboards;
  final SettingsService settings;

  /// Diamantes e itens especiais.
  final WalletService wallet;

  /// Anúncios com recompensa (simulados enquanto não há SDK).
  final AdService ads;

  /// Compras de diamantes (simuladas enquanto não há loja).
  final StoreService store;

  /// Partidas em andamento (para continuar depois de sair).
  final SavedGameService saved;

  /// Conquistas, ícone de perfil, títulos e prêmios de partida.
  final RewardsService rewards;

  /// XP, patentes, calendário de presença e desafios diários/mensais.
  final ProgressionService progression;

  /// Data confirmada pela internet (prêmios do calendário e desafios).
  final TimeService time;

  /// Efeitos sonoros; mudos nos testes.
  final SoundService sound;

  /// Armazenamento local por trás dos serviços (backup/importação).
  final KeyValueStore? storage;

  static Future<Services> local({
    KeyValueStore? store,
    SoundService? sound,
    AdService? ads,
    TimeService? time,
    int Function(String gameId)? trailLengthOf,
  }) async {
    final kv = store ?? await SharedPrefsStore.open();
    final identity = LocalIdentityService.load(kv);
    final wallet = LocalWalletService.load(kv);
    final progress = LocalProgressService.load(kv);
    final clockTime = time ?? NetworkTimeService();
    final progression = LocalProgressionService.load(
      kv,
      wallet: wallet,
      time: clockTime,
      progress: progress,
    );
    final rewards = LocalRewardsService.load(
      kv,
      wallet: wallet,
      progress: progress,
      identity: identity,
      progression: progression,
    );
    if (trailLengthOf != null) rewards.trailLengthOf = trailLengthOf;
    return Services(
      wallet: wallet,
      ads: ads ?? const SimulatedAdService(),
      store: SimulatedStoreService(wallet),
      identity: identity,
      progress: progress,
      rewards: rewards,
      progression: progression,
      time: clockTime,
      leaderboards: LocalLeaderboardService.load(kv, identity),
      settings: LocalSettingsService.load(kv),
      saved: LocalSavedGameService(kv),
      sound: sound ?? const SilentSound(),
      storage: kv,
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
  bool updateShouldNotify(ServicesScope oldWidget) => services != oldWidget.services;
}
