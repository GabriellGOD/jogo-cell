import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'desmonta.dart';

/// Tamanho (largura, altura, profundidade) do começo e do fim de cada faixa.
class _Band {
  const _Band(this.from, this.to, this.slack);
  final (int, int, int) from, to;
  final double slack;
}

const _bands = {
  Difficulty.easy: _Band((2, 2, 2), (3, 3, 3), 0.5),
  Difficulty.medium: _Band((3, 3, 3), (3, 4, 3), 0.35),
  Difficulty.hard: _Band((3, 4, 3), (4, 5, 4), 0.25),
  Difficulty.extreme: _Band((4, 5, 4), (4, 6, 5), 0.2),
  Difficulty.competitive: _Band((5, 6, 5), (5, 7, 5), 0.15),
};

DesmontaSpec desmontaSpecFor(Difficulty d, double t) {
  final b = _bands[d]!;
  t = t.clamp(0.0, 1.0);
  int at(int a, int z) => (a + (z - a) * t).round();
  return DesmontaSpec(
    w: at(b.from.$1, b.to.$1),
    h: at(b.from.$2, b.to.$2),
    d: at(b.from.$3, b.to.$3),
    slack: b.slack,
  );
}

int desmontaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0xDE5A ^ (d.index << 8) ^ level).nextUint32();

int desmontaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0xDE + d.index).nextUint32();
}

DesmontaPuzzle desmontaCampaignLevel(Difficulty d, int level) => generateDesmonta(
  desmontaSpecFor(d, (level - 1) / (levelsPerDifficulty - 1)),
  desmontaCampaignSeed(d, level),
);

DesmontaPuzzle desmontaEndless(int runSeed, int index) => generateDesmonta(
  desmontaSpecFor(endlessDifficulty(index), endlessProgress(index)),
  Pcg32(runSeed, index).nextUint32(),
);

/// Desafio diário massivo: um bloco alto de 6×9×6.
const desmontaDailySpec = DesmontaSpec(w: 6, h: 9, d: 6, slack: 0.15);

DesmontaPuzzle desmontaDailyMassive(int seed) => generateDesmonta(desmontaDailySpec, seed);
