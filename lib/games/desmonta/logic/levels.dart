import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'desmonta.dart';

/// Curva do Desmonta: começa em 3×3×3 já com setas cruzadas e cresce até
/// 7×9×7, com setas cada vez mais embaralhadas e menos jogadas de folga.
DesmontaSpec desmontaSpecAt(StagePoint p) {
  final side = (p.lerpInt(3, 7, curve: 0.85) + (p.wave > 0 ? 1 : 0)).clamp(3, 8);
  return DesmontaSpec(
    w: side,
    h: (side + p.shape).clamp(3, 9),
    d: side,
    slack: p.lerp(0.45, 0.12),
    tangle: p.lerp(0.45, 0.95, curve: 0.7),
  );
}

DesmontaSpec desmontaSpecFor(Difficulty d, double t) => desmontaSpecAt(difficultyPoint(d, t));

int desmontaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0xDE5A ^ (d.index << 8) ^ level).nextUint32();

int desmontaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0xDE + d.index).nextUint32();
}

DesmontaPuzzle desmontaCampaignLevel(Difficulty d, int level) =>
    generateDesmonta(desmontaSpecAt(campaignPoint(d, level)), desmontaCampaignSeed(d, level));

DesmontaPuzzle desmontaEndless(int runSeed, int index) =>
    generateDesmonta(desmontaSpecAt(endlessPoint(index)), Pcg32(runSeed, index).nextUint32());

/// Desafio diário massivo: um bloco alto de 6×9×6, com setas embaralhadas
/// (antes quase todas apontavam para fora e ficava fácil).
const desmontaDailySpec = DesmontaSpec(w: 6, h: 9, d: 6, slack: 0.15, tangle: 0.85);

DesmontaPuzzle desmontaDailyMassive(int seed) => generateDesmonta(desmontaDailySpec, seed);
