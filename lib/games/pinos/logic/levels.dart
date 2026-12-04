import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'pinos.dart';

class _Band {
  const _Band(
    this.w,
    this.h,
    this.planksFrom,
    this.planksTo,
    this.colorsFrom,
    this.colorsTo,
    this.tray,
    this.overlap,
    this.mixFrom,
    this.mixTo,
  );
  final int w, h, planksFrom, planksTo, colorsFrom, colorsTo, tray;
  final double overlap, mixFrom, mixTo;
}

const _bands = {
  Difficulty.easy: _Band(4, 5, 3, 6, 2, 3, 7, 0.4, 0.0, 0.2),
  Difficulty.medium: _Band(5, 6, 6, 9, 3, 4, 6, 0.6, 0.2, 0.4),
  Difficulty.hard: _Band(5, 7, 8, 12, 4, 5, 6, 0.7, 0.35, 0.55),
  Difficulty.extreme: _Band(6, 7, 11, 15, 5, 6, 5, 0.8, 0.5, 0.7),
  Difficulty.competitive: _Band(6, 8, 14, 18, 6, 7, 5, 0.85, 0.65, 0.85),
};

PinosSpec pinosSpecFor(Difficulty d, double t) {
  final b = _bands[d]!;
  t = t.clamp(0.0, 1.0);
  int lerp(int a, int z) => (a + (z - a) * t).round();
  return PinosSpec(
    width: b.w,
    height: b.h,
    planks: lerp(b.planksFrom, b.planksTo),
    colors: lerp(b.colorsFrom, b.colorsTo),
    traySize: b.tray,
    overlap: b.overlap,
    mixing: b.mixFrom + (b.mixTo - b.mixFrom) * t,
  );
}

int pinosCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x50494E53 ^ (d.index << 8) ^ level).nextUint32();

int pinosDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0x91 + d.index).nextUint32();
}

PinosPuzzle pinosCampaignLevel(Difficulty d, int level) => generatePinos(
  pinosSpecFor(d, (level - 1) / (levelsPerDifficulty - 1)),
  pinosCampaignSeed(d, level),
);

PinosPuzzle pinosDailyFromSeed(int seed, Difficulty d) => generatePinos(pinosSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
PinosPuzzle pinosEndless(int runSeed, int index) => generatePinos(
  pinosSpecFor(endlessDifficulty(index), endlessProgress(index)),
  Pcg32(runSeed, index).nextUint32(),
);

/// Desafio diário massivo: muitas pranchas empilhadas.
const pinosDailySpec = PinosSpec(
  width: 7,
  height: 9,
  planks: 24,
  colors: 7,
  traySize: 5,
  overlap: 0.85,
  mixing: 0.75,
);

PinosPuzzle pinosDailyMassive(int seed) => generatePinos(pinosDailySpec, seed);
