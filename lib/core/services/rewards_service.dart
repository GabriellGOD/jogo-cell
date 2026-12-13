import 'package:material_ui/material_ui.dart';

import '../rewards/achievements.dart';
import '../rewards/avatars.dart';
import '../scoring/score.dart';
import 'progression_service.dart';

export '../rewards/achievements.dart';
export '../rewards/avatars.dart';

/// O que uma partida rendeu além dos pontos.
class ResultRewards {
  const ResultRewards({
    this.unlocked = const [],
    this.recordDiamonds = 0,
    this.milestoneDiamonds = 0,
    this.milestoneStage,
    this.gain,
  });

  /// XP da partida e patentes novas.
  final XpGain? gain;

  /// Conquistas desbloqueadas agora (o prêmio é resgatado no perfil).
  final List<Achievement> unlocked;

  /// Diamantes por novo recorde pessoal (já creditados).
  final int recordDiamonds;

  /// Diamantes por chegar a uma fase múltipla de 10 (já creditados).
  final int milestoneDiamonds;
  final int? milestoneStage;

  bool get isEmpty =>
      unlocked.isEmpty && recordDiamonds == 0 && milestoneDiamonds == 0 && (gain?.xp ?? 0) == 0;
}

/// Conquistas, ícone de perfil, títulos e prêmios de partida.
///
/// Hoje tudo fica no aparelho (chave `rewards.v1`). Com servidor, uma
/// versão online confere o mesmo a partir dos resultados validados.
abstract interface class RewardsService implements Listenable {
  /// Registra uma partida concluída (chame depois de `progress.record`).
  Future<ResultRewards> onResult(GameResult result, {int stars = 0});

  /// O jogador perdeu uma fase da trilha (zera a sequência de vitórias).
  Future<void> onFailure(String gameId);

  AchContext get context;
  bool isUnlocked(String achievementId);
  bool isClaimed(String achievementId);

  /// Conquistas desbloqueadas e ainda não resgatadas.
  int get claimable;

  /// Entrega o prêmio; `null` se não dá para resgatar.
  Future<AchReward?> claim(String achievementId);

  // Ícone de perfil.
  String get avatarId;
  bool ownsAvatar(String id);
  int get ownedAvatarCount;
  Future<void> selectAvatar(String id);

  /// Compra um ícone da loja; `false` se faltar diamante ou não estiver à venda.
  Future<bool> buyAvatar(AvatarDef avatar);

  // Títulos.
  String? get titleId;
  Set<String> get titles;
  Future<void> selectTitle(String? id);
}
