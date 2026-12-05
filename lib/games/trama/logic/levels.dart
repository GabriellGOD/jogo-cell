import '../../../core/games/game_types.dart';
import 'generator.dart';
import 'puzzle.dart';

/// Parâmetros de dificuldade do Trama.
///
/// Cada dificuldade varia o tamanho do tabuleiro, a quantidade de células
/// por cor (caminhos mais longos exigem mais planejamento) e a faixa de
/// "planejamento" medida em [tramaPlanningScore].
class _Band {
  const _Band(this.sizeFrom, this.sizeTo, this.cpcFrom, this.cpcTo, this.planFrom, this.planTo);
  final int sizeFrom, sizeTo;
  final double cpcFrom, cpcTo;
  final double planFrom, planTo;
}

const _bands = {
  Difficulty.easy: _Band(5, 6, 4.5, 5.5, 0.0, 0.35),
  Difficulty.medium: _Band(6, 7, 5.5, 6.5, 0.2, 0.5),
  Difficulty.hard: _Band(7, 8, 6.5, 7.5, 0.35, 0.65),
  Difficulty.extreme: _Band(8, 9, 7.5, 9.0, 0.5, 0.8),
  Difficulty.competitive: _Band(9, 10, 8.5, 10.0, 0.6, 1.0),
};

/// Especificação para a posição [t] (0 = início, 1 = fim) de uma dificuldade.
({TramaSpec spec, double minPlan, double maxPlan}) tramaSpecFor(Difficulty d, double t) {
  final b = _bands[d]!;
  t = t.clamp(0.0, 1.0);
  final size = (b.sizeFrom + (b.sizeTo - b.sizeFrom) * t).round();
  final cpc = b.cpcFrom + (b.cpcTo - b.cpcFrom) * t;
  final colors = (size * size / cpc).round().clamp(2, 16);
  final plan = b.planFrom + (b.planTo - b.planFrom) * t;
  return (
    spec: TramaSpec(width: size, height: size, colors: colors),
    minPlan: (plan - 0.15).clamp(0.0, 1.0),
    maxPlan: (plan + 0.15).clamp(0.0, 1.0),
  );
}

/// Seed fixa de cada fase da campanha (nunca muda depois do lançamento).
int tramaCampaignSeed(Difficulty d, int level) => _mix(0x5452414D ^ (d.index << 8) ^ level);

/// Fase [level] (1..50) da campanha.
TramaPuzzle tramaCampaignLevel(Difficulty d, int level) {
  final t = (level - 1) / (levelsPerDifficulty - 1);
  final s = tramaSpecFor(d, t);
  return generateTramaFiltered(
    s.spec,
    tramaCampaignSeed(d, level),
    minPlanning: s.minPlan,
    maxPlanning: s.maxPlan,
  );
}

/// Seed do desafio diário: a mesma para todos no mesmo dia (UTC).
int tramaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return _mix(u.year * 10000 + u.month * 100 + u.day + d.index * 100000000);
}

TramaPuzzle tramaDaily(DateTime day, Difficulty d) => tramaDailyFromSeed(tramaDailySeed(day, d), d);

TramaPuzzle tramaDailyFromSeed(int seed, Difficulty d) {
  final s = tramaSpecFor(d, 0.6);
  return generateTramaFiltered(s.spec, seed, minPlanning: s.minPlan, maxPlanning: s.maxPlan);
}

/// Desafio [index] (0, 1, 2…) de uma corrida no modo infinito. A dificuldade
/// vem de [endlessDifficulty] e sobe dentro do degrau com [endlessProgress].
TramaPuzzle tramaEndless(int runSeed, int index) {
  final s = tramaSpecFor(endlessDifficulty(index), endlessProgress(index));
  return generateTramaFiltered(
    s.spec,
    _mix(runSeed ^ (index * 0x632BE5AB)),
    minPlanning: s.minPlan,
    maxPlanning: s.maxPlan,
  );
}

/// Embaralhador de 32 bits (finalizador do murmur3).
int _mix(int x) {
  x &= 0xFFFFFFFF;
  x ^= x >>> 16;
  x = _mul32(x, 0x85EBCA6B);
  x ^= x >>> 13;
  x = _mul32(x, 0xC2B2AE35);
  x ^= x >>> 16;
  return x;
}

int _mul32(int a, int b) {
  final lo = (a & 0xFFFF) * b;
  final hi = ((a >>> 16) * b) & 0xFFFF;
  return (lo + (hi << 16)) & 0xFFFFFFFF;
}

/// Desafio diário massivo: tabuleiro grande, com muitas cores.
TramaPuzzle tramaDailyMassive(int seed) => generateTramaFiltered(
  const TramaSpec(width: 12, height: 12, colors: 16),
  seed,
  minPlanning: 0.45,
  maxPlanning: 1.0,
);
