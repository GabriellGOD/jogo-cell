import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'saida.dart';

class _Band {
  const _Band(this.sizeFrom, this.sizeTo, this.densFrom, this.densTo, this.rot, this.lives);
  final int sizeFrom, sizeTo;
  final double densFrom, densTo, rot;
  final int? lives;
}

const _bands = {
  Difficulty.easy: _Band(4, 5, 0.5, 0.7, 0, null),
  Difficulty.medium: _Band(5, 6, 0.65, 0.8, 0, 5),
  Difficulty.hard: _Band(6, 7, 0.75, 0.85, 0.1, 3),
  Difficulty.extreme: _Band(7, 8, 0.8, 0.9, 0.2, 3),
  Difficulty.competitive: _Band(8, 9, 0.85, 0.95, 0.3, 2),
};

int? saidaLives(Difficulty d) => _bands[d]!.lives;

SaidaSpec saidaSpecFor(Difficulty d, double t) {
  final b = _bands[d]!;
  t = t.clamp(0.0, 1.0);
  final size = (b.sizeFrom + (b.sizeTo - b.sizeFrom) * t).round();
  return SaidaSpec(
    width: size,
    height: size,
    density: b.densFrom + (b.densTo - b.densFrom) * t,
    rotatingShare: b.rot,
  );
}

int saidaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x53414944 ^ (d.index << 8) ^ level).nextUint32();

int saidaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0x5D + d.index).nextUint32();
}

SaidaPuzzle saidaCampaignLevel(Difficulty d, int level) => generateSaida(
  saidaSpecFor(d, (level - 1) / (levelsPerDifficulty - 1)),
  saidaCampaignSeed(d, level),
);

SaidaPuzzle saidaDailyFromSeed(int seed, Difficulty d) => generateSaida(saidaSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
SaidaPuzzle saidaEndless(int runSeed, int index) => generateSaida(
  saidaSpecFor(endlessDifficulty(index), endlessProgress(index)),
  Pcg32(runSeed, index).nextUint32(),
);

/// Especificação do desafio diário massivo.
const saidaDailySpec = SaidaSpec(width: 15, height: 15, density: 0.85, rotatingShare: 0.15);
const int saidaDailyLives = 3;

SaidaPuzzle saidaDailyMassive(int seed) => generateSaida(saidaDailySpec, seed);

/// Camadas do modo cubo com aresta [n]: ao limpar uma, o cubo encolhe
/// para a de dentro (n, n-2, …, até 2 ou 3) e depois recomeça, mais difícil.
List<int> cubeShells(int n) => [for (var k = n; k >= (n.isOdd ? 3 : 2); k -= 2) k];

/// Camada (0 = a de fora) do desafio [index] e quantas camadas há.
(int layer, int count) cubeLayerOf(int index, int n) {
  final shells = cubeShells(n);
  return (index % shells.length, shells.length);
}

/// Cubo [index] de uma corrida no modo cubo com aresta externa [n]. Cada
/// volta pelas camadas fica mais difícil (blocos giratórios aos poucos).
SaidaPuzzle saidaCube(int runSeed, int index, int n) {
  final shells = cubeShells(n);
  final round = index ~/ shells.length;
  final width = shells[index % shells.length];
  return generateSaida(
    SaidaSpec(
      width: width,
      height: width,
      faces: 6,
      density: 0.85,
      rotatingShare: (round * 0.08 + (index % shells.length) * 0.03).clamp(0.0, 0.25),
    ),
    Pcg32(runSeed ^ 0xC0BE, index).nextUint32(),
  );
}
