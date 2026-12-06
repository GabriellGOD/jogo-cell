import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'pinos.dart';

/// Curva do Pinos: de 6 pranchas e 3 cores até 30 pranchas e 8 cores,
/// com mais sobreposição, cores mais misturadas e bandeja menor.
PinosSpec pinosSpecAt(StagePoint p) {
  final planks = (p.lerpInt(6, 30, curve: 0.8) + 2 * p.wave).clamp(4, 32);
  return PinosSpec(
    width: p.lerpInt(5, 8).clamp(4, 9) + (p.shape == 2 ? 1 : 0),
    height: p.lerpInt(6, 10).clamp(5, 11),
    planks: planks,
    colors: p.lerpInt(3, 8, curve: 0.8),
    traySize: p.lerpInt(6, 5),
    overlap: p.lerp(0.5, 0.92),
    mixing: p.lerp(0.25, 0.95, curve: 0.8),
  );
}

PinosSpec pinosSpecFor(Difficulty d, double t) => pinosSpecAt(difficultyPoint(d, t));

int pinosCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x50494E53 ^ (d.index << 8) ^ level).nextUint32();

int pinosDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0x91 + d.index).nextUint32();
}

PinosPuzzle pinosCampaignLevel(Difficulty d, int level) =>
    generatePinos(pinosSpecAt(campaignPoint(d, level)), pinosCampaignSeed(d, level));

PinosPuzzle pinosDailyFromSeed(int seed, Difficulty d) => generatePinos(pinosSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
PinosPuzzle pinosEndless(int runSeed, int index) =>
    generatePinos(pinosSpecAt(endlessPoint(index)), Pcg32(runSeed, index).nextUint32());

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
