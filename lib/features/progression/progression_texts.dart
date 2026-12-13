import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../profile/reward_texts.dart';
import '../shop/items.dart';

/// Textos de patentes, desafios e prêmios.
String rankLabel(BuildContext context, RankDef r) =>
    rankName(r, Localizations.localeOf(context).languageCode);

String challengeText(BuildContext context, Challenge c) {
  final l = context.l10n;
  final n = c.target;
  return switch (c.kind) {
    ChallengeKind.stages => l.chStages(n),
    ChallengeKind.stagesIn => l.chStagesIn(n, gameNameOf(context, c.gameId ?? '')),
    ChallengeKind.stars3 => l.chStars3(n),
    ChallengeKind.pure => l.chPure(n),
    ChallengeKind.dailies => l.chDailies(n),
    ChallengeKind.endless => l.chEndless(n, l.modeEndless),
    ChallengeKind.score => l.chScore(n),
    ChallengeKind.games => l.chGames(n),
    ChallengeKind.xp => l.chXp(n),
    ChallengeKind.trios => l.chTrios(n),
    ChallengeKind.achievements => l.chAchievements(n),
    ChallengeKind.logins => l.chLogins(n),
  };
}

String itemName(AppLocalizations l, String id) {
  for (final i in allItems) {
    if (i.id == id) return i.label(l);
  }
  return id;
}

/// "+20 💎", "+100 XP", "2× Martelo".
List<String> prizeLines(BuildContext context, Prize p) {
  final l = context.l10n;
  return [
    if (p.diamonds > 0) l.prizeDiamonds(p.diamonds),
    if (p.xp > 0) l.xpGained(p.xp),
    for (final e in p.items.entries) l.prizeItem(e.value, itemName(l, e.key)),
  ];
}

/// Linhas de subida de nível e patente.
List<String> gainLines(BuildContext context, XpGain g) {
  final l = context.l10n;
  return [
    if (g.leveledUp) l.levelUp(g.levelAfter),
    for (final r in g.newRanks) l.rankUp(rankLabel(context, r), r.diamonds),
  ];
}

/// Mensagem curta para um prêmio pego (ou o motivo de não ter saído).
void showClaimFeedback(BuildContext context, ClaimResult r) {
  final l = context.l10n;
  final text = switch (r.status) {
    ClaimStatus.ok => [
      l.prizeTitle,
      ...prizeLines(context, r.prize ?? const Prize()),
      ...gainLines(context, r.gain),
    ].join(' · '),
    ClaimStatus.offline => l.claimOffline,
    ClaimStatus.wrongDate => l.claimWrongDate,
    ClaimStatus.notReady || ClaimStatus.already => null,
  };
  if (text == null) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));
}
