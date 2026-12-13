import 'package:material_ui/material_ui.dart';

import '../progression/challenges.dart';
import '../progression/ranks.dart';
import '../rewards/achievements.dart';
import '../scoring/score.dart';

export '../progression/challenges.dart';
export '../progression/ranks.dart';
export '../progression/xp.dart';

/// Resultado de pegar um prêmio do calendário ou de um desafio.
enum ClaimStatus {
  ok,

  /// Sem internet para confirmar a data.
  offline,

  /// A data do aparelho não bate com a confirmada pela internet.
  wrongDate,

  /// Ainda não cumprido.
  notReady,

  /// Já pego.
  already,
}

/// XP ganho e patentes alcançadas com ele.
class XpGain {
  const XpGain({this.xp = 0, this.levelBefore = 1, this.levelAfter = 1, this.newRanks = const []});

  final int xp;
  final int levelBefore;
  final int levelAfter;

  /// Patentes novas (o prêmio em diamantes já foi creditado).
  final List<RankDef> newRanks;

  int get rankDiamonds => newRanks.fold(0, (a, r) => a + r.diamonds);
  bool get leveledUp => levelAfter > levelBefore;
}

class ClaimResult {
  const ClaimResult(this.status, {this.prize, this.gain = const XpGain()});
  final ClaimStatus status;
  final Prize? prize;
  final XpGain gain;
  bool get ok => status == ClaimStatus.ok;
}

/// Um desafio com o progresso do jogador.
class ChallengeState {
  const ChallengeState(this.challenge, this.progress, this.claimed);
  final Challenge challenge;
  final int progress;
  final bool claimed;
  bool get done => progress >= challenge.target;
}

/// Experiência, patentes, calendário de presença e desafios.
///
/// Hoje tudo fica no aparelho (chave `progression.v1`). Prêmios que
/// dependem da data só saem com a data confirmada pela internet
/// ([TimeService]). Com servidor, uma versão online faz o mesmo lá.
abstract interface class ProgressionService implements Listenable {
  int get xp;
  int get level;
  RankDef get rank;

  /// XP já feito dentro do nível atual e o total do nível.
  ({int into, int needed}) get levelProgress;

  /// Registra uma partida (chamado pelas conquistas, depois de `progress.record`).
  Future<XpGain> onResult(GameResult r, {int stars = 0});

  /// Uma conquista foi resgatada.
  Future<XpGain> onAchievementClaimed(Achievement a);

  // --- Calendário ---

  /// Dias (AAAA-MM-DD, UTC) com presença confirmada.
  bool isPresent(String dayKey);

  /// Dias seguidos com presença até hoje (ou ontem, se hoje ainda falta).
  int get presenceStreak;

  /// Marca presença hoje (precisa de internet).
  Future<ClaimResult> checkIn();

  bool weekChestReady(DateTime monday);
  bool weekChestOpened(DateTime monday);
  Future<ClaimResult> openWeekChest(DateTime monday);

  bool monthChestReady(String month);
  bool monthChestOpened(String month);
  Future<ClaimResult> openMonthChest(String month);

  // --- Desafios ---

  List<ChallengeState> daily();
  bool get dailyTrioClaimed;
  Future<ClaimResult> claimDaily(int index);
  Future<ClaimResult> claimDailyTrio();

  List<ChallengeState> monthly();
  bool get monthlyAllClaimed;
  Future<ClaimResult> claimMonthly(int index);
  Future<ClaimResult> claimMonthlyAll();

  /// Prêmios esperando para serem pegos (marca no ícone do calendário).
  int get pending;
}
