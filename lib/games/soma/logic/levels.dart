import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'soma.dart';

class _Band {
  const _Band(this.sizeFrom, this.sizeTo, this.maxValue, this.fillFrom, this.fillTo);
  final int sizeFrom, sizeTo, maxValue;
  final double fillFrom, fillTo;
}

const _bands = {
  Difficulty.easy: _Band(3, 4, 5, 0.6, 0.55),
  Difficulty.medium: _Band(4, 5, 9, 0.55, 0.5),
  Difficulty.hard: _Band(5, 6, 9, 0.5, 0.5),
  Difficulty.extreme: _Band(6, 7, 9, 0.5, 0.45),
  Difficulty.competitive: _Band(7, 8, 9, 0.45, 0.45),
};

SomaSpec somaSpecFor(Difficulty d, double t) {
  final b = _bands[d]!;
  t = t.clamp(0.0, 1.0);
  return SomaSpec(
    size: (b.sizeFrom + (b.sizeTo - b.sizeFrom) * t).round(),
    maxValue: b.maxValue,
    fillShare: b.fillFrom + (b.fillTo - b.fillFrom) * t,
  );
}

int somaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x534F4D41 ^ (d.index << 8) ^ level).nextUint32();

int somaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0xB1 + d.index).nextUint32();
}

SomaPuzzle somaCampaignLevel(Difficulty d, int level) => generateSoma(
  somaSpecFor(d, (level - 1) / (levelsPerDifficulty - 1)),
  somaCampaignSeed(d, level),
);

SomaPuzzle somaDailyFromSeed(int seed, Difficulty d) => generateSoma(somaSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
SomaPuzzle somaEndless(int runSeed, int index) => generateSoma(
  somaSpecFor(endlessDifficulty(index), endlessProgress(index)),
  Pcg32(runSeed, index).nextUint32(),
);

/// Desafio diário massivo: grade 10×10.
const somaDailySpec = SomaSpec(size: 10, maxValue: 9, fillShare: 0.45);

SomaPuzzle somaDailyMassive(int seed) => generateSoma(somaDailySpec, seed);
