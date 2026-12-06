import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/rewards/pars.dart';
import '../../core/scoring/race_time.dart';
import '../../core/services/rewards_service.dart';
import '../../games/catalog.dart';
import '../shop/items.dart';

/// Textos e cores das conquistas, títulos e ícones.
String gameNameOf(BuildContext context, String id) => gameById(id)?.name(context) ?? id;

/// Pontos com separador de milhar ("12.500").
String groupedNumber(BuildContext context, int v) {
  final lang = Localizations.localeOf(context).languageCode;
  try {
    return NumberFormat.decimalPattern(lang).format(v);
  } catch (_) {
    return '$v';
  }
}

String achievementText(BuildContext context, Achievement a, int target) {
  final l = context.l10n;
  return switch (a.kind) {
    AchKind.first => l.achFirst,
    AchKind.plays => l.achPlays(target),
    AchKind.score =>
      scoreGameIds.contains(a.gameId)
          ? l.achScore(groupedNumber(context, target))
          : l.achScoreEndless(groupedNumber(context, target)),
    AchKind.dailyTime => l.achDailyTime(formatRaceMs(target).replaceAll('.000', '')),
    AchKind.streak => l.achStreak(target),
    AchKind.daily => l.achDaily(target),
    AchKind.stages => l.achStages(target),
    AchKind.stagesAll => l.achStagesAll(target),
    AchKind.perfect => l.achPerfect(target),
    AchKind.totalPlays => l.achTotalPlays(target),
    AchKind.explorer => l.achExplorer(target),
    AchKind.dailyDays => l.achDailyDays(target),
    AchKind.dailyFull => l.achDailyFull,
    AchKind.avatars => l.achAvatars(target),
    AchKind.claimed => l.achClaimed(target),
    AchKind.secretOwl => l.achSecretOwl,
    AchKind.secretFlash => l.achSecretFlash,
    AchKind.secretLucky => l.achSecretLucky,
    AchKind.secretPure => l.achSecretPure,
    AchKind.secretComeback => l.achSecretComeback,
    AchKind.secretBirthday => l.achSecretBirthday,
  };
}

/// Nome curto de uma conquista (com o jogo, quando é de um jogo).
String achievementName(BuildContext context, Achievement a, AchContext ctx) {
  final text = achievementText(context, a, ctx.targetOf(a));
  return a.gameId == null ? text : '${gameNameOf(context, a.gameId!)}: $text';
}

String tierLabel(AppLocalizations l, AchTier t) => switch (t) {
  AchTier.bronze => l.tierBronze,
  AchTier.silver => l.tierSilver,
  AchTier.gold => l.tierGold,
  AchTier.diamond => l.tierDiamond,
};

Color tierColor(AchTier t) => switch (t) {
  AchTier.bronze => const Color(0xFFB0703C),
  AchTier.silver => const Color(0xFF8E9AA6),
  AchTier.gold => const Color(0xFFE0A100),
  AchTier.diamond => const Color(0xFF29B6F6),
};

String titleText(BuildContext context, String id) {
  final l = context.l10n;
  if (id.startsWith('master:')) return l.titleMaster(gameNameOf(context, id.substring(7)));
  return switch (id) {
    'explorer' => l.titleExplorer,
    'marathon' => l.titleMarathon,
    'dailyHero' => l.titleDailyHero,
    'speedster' => l.titleSpeedster,
    'perfectionist' => l.titlePerfectionist,
    'unstoppable' => l.titleUnstoppable,
    'collector' => l.titleCollector,
    'legend' => l.titleLegend,
    'nightOwl' => l.titleNightOwl,
    'lightning' => l.titleLightning,
    _ => id,
  };
}

/// Linhas do prêmio de uma conquista ("+25 💎", "Ícone exclusivo"…).
List<String> rewardLines(BuildContext context, AchReward r) {
  final l = context.l10n;
  return [
    if (r.diamonds > 0) '+${r.diamonds} 💎',
    if (r.itemId != null && r.items > 0)
      l.rewardItems(r.items, allItems.firstWhere((i) => i.id == r.itemId).label(l)),
    if (r.avatarId != null) l.rewardAvatar,
    if (r.titleId != null) l.rewardTitle(titleText(context, r.titleId!)),
  ];
}

String avatarGroupLabel(AppLocalizations l, AvatarGroup g) => switch (g) {
  AvatarGroup.animals => l.avatarGroupAnimals,
  AvatarGroup.characters => l.avatarGroupCharacters,
  AvatarGroup.objects => l.avatarGroupObjects,
  AvatarGroup.food => l.avatarGroupFood,
  AvatarGroup.nature => l.avatarGroupNature,
  AvatarGroup.sports => l.avatarGroupSports,
  AvatarGroup.symbols => l.avatarGroupSymbols,
  AvatarGroup.drawings => l.avatarGroupDrawings,
};
