import 'economy.dart';
import 'pars.dart';

/// Conquistas: definições e progresso. Tudo calculado a partir de
/// [RewardStats] (contadores guardados) e do progresso da trilha.
enum AchTier { bronze, silver, gold, diamond }

enum AchKind {
  first,
  plays,
  score,
  dailyTime,
  streak,
  daily,
  stages,
  stagesAll,
  perfect,
  totalPlays,
  explorer,
  dailyDays,
  dailyFull,
  avatars,
  claimed,
  secretOwl,
  secretFlash,
  secretLucky,
  secretPure,
  secretComeback,
  secretBirthday,
}

class AchReward {
  const AchReward({this.diamonds = 0, this.avatarId, this.itemId, this.items = 0, this.titleId});
  final int diamonds;
  final String? avatarId;
  final String? itemId;
  final int items;
  final String? titleId;
}

class Achievement {
  const Achievement({
    required this.id,
    required this.kind,
    required this.tier,
    required this.target,
    required this.reward,
    this.gameId,
    this.secret = false,
  });

  final String id;
  final AchKind kind;
  final AchTier tier;

  /// Valor a alcançar (partidas, pontos, ms…). No tempo, menor é melhor.
  final int target;
  final AchReward reward;

  /// `null` nas conquistas gerais.
  final String? gameId;
  final bool secret;

  bool get lowerIsBetter => kind == AchKind.dailyTime;
}

/// Contadores de um jogo.
class GameStats {
  GameStats([Map<String, Object?>? j])
    : plays = _i(j, 'p'),
      dailies = _i(j, 'd'),
      streak = _i(j, 's'),
      bestStreak = _i(j, 'bs'),
      bestScore = _i(j, 'sc'),
      bestDailyMs = _i(j, 'dt'),
      perfect = _i(j, 'pf');

  int plays, dailies, streak, bestStreak, bestScore, bestDailyMs, perfect;

  static int _i(Map<String, Object?>? j, String k) => (j?[k] as int?) ?? 0;

  Map<String, Object?> toJson() => {
    'p': plays,
    'd': dailies,
    's': streak,
    'bs': bestStreak,
    'sc': bestScore,
    'dt': bestDailyMs,
    'pf': perfect,
  };
}

/// Tudo que as conquistas precisam saber.
class AchContext {
  const AchContext({
    required this.games,
    required this.stagesDone,
    required this.trailLength,
    required this.dailyDays,
    required this.dailyFullDays,
    required this.ownedAvatars,
    required this.claimed,
    required this.flags,
  });

  final Map<String, GameStats> games;
  final int Function(String gameId) stagesDone;
  final int Function(String gameId) trailLength;
  final int dailyDays;
  final int dailyFullDays;
  final int ownedAvatars;
  final int claimed;

  /// Conquistas secretas já cumpridas (ids de [AchKind]).
  final Set<String> flags;

  GameStats game(String id) => games[id] ?? GameStats();

  /// Progresso atual da conquista (no tempo: melhor tempo em ms, 0 = nunca).
  int progress(Achievement a) {
    final g = a.gameId == null ? null : game(a.gameId!);
    return switch (a.kind) {
      AchKind.first || AchKind.plays => g!.plays,
      AchKind.score => g!.bestScore,
      AchKind.dailyTime => g!.bestDailyMs,
      AchKind.streak => a.gameId == null ? _bestStreak : g!.bestStreak,
      AchKind.daily => g!.dailies,
      AchKind.stages => stagesDone(a.gameId!),
      AchKind.stagesAll => stagesDone(a.gameId!),
      AchKind.perfect => g!.perfect,
      AchKind.totalPlays => games.values.fold(0, (s, x) => s + x.plays),
      AchKind.explorer => games.values.where((x) => x.plays > 0).length,
      AchKind.dailyDays => dailyDays,
      AchKind.dailyFull => dailyFullDays,
      AchKind.avatars => ownedAvatars,
      AchKind.claimed => claimed,
      _ => flags.contains(a.kind.name) ? 1 : 0,
    };
  }

  int get _bestStreak => games.values.fold(0, (m, x) => x.bestStreak > m ? x.bestStreak : m);

  int targetOf(Achievement a) => a.kind == AchKind.stagesAll ? trailLength(a.gameId!) : a.target;

  bool done(Achievement a) {
    final p = progress(a);
    if (a.lowerIsBetter) return p > 0 && p <= a.target;
    return p >= targetOf(a);
  }

  /// 0 a 1, para a barra de progresso.
  double fraction(Achievement a) {
    if (done(a)) return 1;
    final p = progress(a);
    if (a.lowerIsBetter) return p == 0 ? 0 : (a.target / p).clamp(0, 0.99);
    final t = targetOf(a);
    return t <= 0 ? 0 : (p / t).clamp(0, 0.99);
  }
}

/// Jogos do hub (ids estáveis). A ordem é a da lista de conquistas.
const achGameIds = [
  'trama',
  'saida',
  'desmonta',
  'pinos',
  'pilha',
  'soma',
  'quadra',
  'funde',
  'encaixe',
  'sobe',
];

/// Ícone exclusivo pelo domínio total de cada jogo de fases.
const _masterAvatar = {
  'trama': 'dragon',
  'saida': 'ninja',
  'desmonta': 'trex',
  'pinos': 'comet',
  'pilha': 'military_tech',
  'soma': 'crown',
};

AchReward _r(AchTier t, {String? avatar, String? item, int items = 0, String? title}) => AchReward(
  diamonds: tierDiamonds[t.index],
  avatarId: avatar,
  itemId: item,
  items: items,
  titleId: title,
);

/// Arredonda metas de pontos para números "bonitos".
int _nice(double v) {
  if (v < 1000) return (v / 50).round() * 50;
  if (v < 10000) return (v / 500).round() * 500;
  return (v / 1000).round() * 1000;
}

List<Achievement> _forGame(String g) {
  final puzzle = !scoreGameIds.contains(g);
  final par = scorePar(g);
  const b = AchTier.bronze, s = AchTier.silver, o = AchTier.gold, d = AchTier.diamond;
  Achievement a(String suffix, AchKind k, AchTier t, int target, AchReward r) =>
      Achievement(id: '$g:$suffix', kind: k, tier: t, target: target, reward: r, gameId: g);
  return [
    a('first', AchKind.first, b, 1, _r(b)),
    a('plays10', AchKind.plays, b, 10, _r(b)),
    a('plays50', AchKind.plays, s, 50, _r(s, item: 'undo', items: 1)),
    a('plays200', AchKind.plays, o, 200, _r(o, item: 'reveal', items: 2)),
    a('score1', AchKind.score, b, _nice(par * 0.25), _r(b)),
    a('score2', AchKind.score, s, _nice(par * 0.6), _r(s, item: 'shuffle', items: 1)),
    a('score3', AchKind.score, o, _nice(par.toDouble()), _r(o)),
    a('daily1', AchKind.daily, b, 1, _r(b)),
    a('daily7', AchKind.daily, s, 7, _r(s)),
    a('daily30', AchKind.daily, o, 30, _r(o, title: 'dailyHero')),
    if (puzzle) ...[
      a('time1', AchKind.dailyTime, s, dailyParMs(g), _r(s)),
      a(
        'time2',
        AchKind.dailyTime,
        o,
        (dailyParMs(g) * 0.6).round(),
        _r(o, avatar: 'stopwatch', title: 'speedster'),
      ),
      a('streak10', AchKind.streak, s, 10, _r(s)),
      a('streak30', AchKind.streak, o, 30, _r(o, avatar: 'local_fire_department')),
      a('stages50', AchKind.stages, b, 50, _r(b)),
      a('stages200', AchKind.stages, s, 200, _r(s, item: 'hammer', items: 2)),
      a('stages500', AchKind.stages, o, 500, _r(o)),
      a('stagesAll', AchKind.stagesAll, d, 0, _r(d, avatar: _masterAvatar[g], title: 'master:$g')),
      a('perfect25', AchKind.perfect, s, 25, _r(s)),
      a('perfect100', AchKind.perfect, o, 100, _r(o, title: 'perfectionist')),
    ] else
      a('plays500', AchKind.plays, d, 500, _r(d, title: 'master:$g')),
  ];
}

Achievement _global(String id, AchKind k, AchTier t, int target, AchReward r) =>
    Achievement(id: 'all:$id', kind: k, tier: t, target: target, reward: r);

Achievement _secret(AchKind k, String avatar, {String? title}) => Achievement(
  id: 'secret:${k.name}',
  kind: k,
  tier: AchTier.gold,
  target: 1,
  secret: true,
  reward: AchReward(diamonds: secretDiamonds, avatarId: avatar, titleId: title),
);

List<Achievement> _globals() {
  const b = AchTier.bronze, s = AchTier.silver, o = AchTier.gold, d = AchTier.diamond;
  return [
    _global(
      'explorer',
      AchKind.explorer,
      s,
      achGameIds.length,
      _r(s, avatar: 'explore', title: 'explorer'),
    ),
    _global('plays100', AchKind.totalPlays, s, 100, _r(s)),
    _global(
      'plays1000',
      AchKind.totalPlays,
      o,
      1000,
      _r(o, avatar: 'astronaut', title: 'marathon'),
    ),
    _global('plays5000', AchKind.totalPlays, d, 5000, _r(d, avatar: 'art_pixel')),
    _global('days3', AchKind.dailyDays, b, 3, _r(b)),
    _global('days7', AchKind.dailyDays, s, 7, _r(s, avatar: 'calendar')),
    _global('days30', AchKind.dailyDays, o, 30, _r(o, avatar: 'timer')),
    _global('days100', AchKind.dailyDays, d, 100, _r(d, item: 'reveal', items: 5)),
    _global('dailyFull', AchKind.dailyFull, o, 1, _r(o, avatar: 'planet')),
    _global('streak50', AchKind.streak, d, 50, _r(d, title: 'unstoppable')),
    _global('avatars10', AchKind.avatars, s, 10, _r(s)),
    _global('avatars30', AchKind.avatars, o, 30, _r(o, avatar: 'art_spiral', title: 'collector')),
    _global('claimed25', AchKind.claimed, o, 25, _r(o, avatar: 'trophy')),
    _global(
      'claimed100',
      AchKind.claimed,
      d,
      100,
      _r(d, avatar: 'workspace_premium', title: 'legend'),
    ),
    _secret(AchKind.secretOwl, 'wolf', title: 'nightOwl'),
    _secret(AchKind.secretFlash, 'lightning', title: 'lightning'),
    _secret(AchKind.secretLucky, 'mindblown'),
    _secret(AchKind.secretPure, 'medal'),
    _secret(AchKind.secretComeback, 'fire'),
    _secret(AchKind.secretBirthday, 'cake'),
  ];
}

/// Todas as conquistas, na ordem da tela.
final List<Achievement> allAchievements = [
  ..._globals(),
  for (final g in achGameIds) ..._forGame(g),
];

final Map<String, Achievement> _achById = {for (final a in allAchievements) a.id: a};
Achievement? achievementById(String id) => _achById[id];

/// Títulos que o jogador pode mostrar (ids). `master:<jogo>` é por jogo.
Set<String> titleIdsOf(Iterable<Achievement> list) => {
  for (final a in list)
    if (a.reward.titleId != null) a.reward.titleId!,
};
