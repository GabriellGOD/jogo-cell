import '../../../core/games/game_types.dart';
import 'generator.dart';
import 'puzzle.dart';

/// Curva de dificuldade do Trama ao longo da trilha de 1000 fases: o
/// tabuleiro cresce de 6×6 até 16×18, os caminhos ficam mais longos e o
/// "planejamento" exigido sobe. Fases desafio (a cada 10) são maiores e o
/// formato varia (quadrado ou mais alto), para não repetir.
({TramaSpec spec, double minPlan, double maxPlan}) tramaSpecAt(StagePoint p) {
  final w = (p.lerpInt(6, 15, curve: 0.8) + p.wave).clamp(5, 16);
  final h = (w + p.shape).clamp(5, 18);
  final cpc = p.lerp(5, 11);
  final colors = (w * h / cpc).round().clamp(3, 16);
  final plan = p.lerp(0.3, 0.95, curve: 0.8);
  return (
    spec: TramaSpec(width: w, height: h, colors: colors),
    minPlan: (plan - 0.15).clamp(0.0, 1.0),
    maxPlan: (plan + 0.15).clamp(0.0, 1.0),
  );
}

/// Especificação para a posição [t] (0..1) de uma dificuldade.
({TramaSpec spec, double minPlan, double maxPlan}) tramaSpecFor(Difficulty d, double t) =>
    tramaSpecAt(difficultyPoint(d, t.clamp(0.0, 1.0)));

/// Seed fixa de cada fase da campanha (nunca muda depois do lançamento).
int tramaCampaignSeed(Difficulty d, int level) => _mix(0x5452414D ^ (d.index << 8) ^ level);

/// Fase [level] (1..[levelsPerDifficulty]) da dificuldade [d] na trilha.
TramaPuzzle tramaCampaignLevel(Difficulty d, int level) {
  final s = tramaSpecAt(campaignPoint(d, level));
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
  final s = tramaSpecAt(endlessPoint(index));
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
