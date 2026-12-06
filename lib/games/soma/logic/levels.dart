import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'soma.dart';

/// A Soma já é difícil: trilha de [somaTrailLength] fases, de 4×4 a 9×9.
const somaTrailLength = 300;

SomaSpec somaSpecAt(StagePoint p) => SomaSpec(
  size: (p.lerpInt(4, 9, curve: 0.9) + (p.wave > 0 ? 1 : 0)).clamp(3, 10),
  maxValue: p.t < 0.05 ? 6 : 9,
  fillShare: p.lerp(0.55, 0.45),
);

SomaSpec somaSpecFor(Difficulty d, double t) => somaSpecAt(difficultyPoint(d, t));

int somaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x534F4D41 ^ (d.index << 8) ^ level).nextUint32();

int somaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0xB1 + d.index).nextUint32();
}

SomaPuzzle somaCampaignLevel(Difficulty d, int level) => generateSoma(
  somaSpecAt(campaignPoint(d, level, length: somaTrailLength)),
  somaCampaignSeed(d, level),
);

SomaPuzzle somaDailyFromSeed(int seed, Difficulty d) => generateSoma(somaSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
SomaPuzzle somaEndless(int runSeed, int index) =>
    generateSoma(somaSpecAt(endlessPoint(index)), Pcg32(runSeed, index).nextUint32());

/// Desafio diário massivo: grade 10×10.
const somaDailySpec = SomaSpec(size: 10, maxValue: 9, fillShare: 0.45);

SomaPuzzle somaDailyMassive(int seed) => generateSoma(somaDailySpec, seed);
