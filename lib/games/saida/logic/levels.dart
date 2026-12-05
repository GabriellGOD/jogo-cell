import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'saida.dart';

/// Faixas da trilha: tamanho, blocos empilhados (de até), giratórios e vidas.
/// O tabuleiro sempre começa cheio.
class _Band {
  const _Band(this.sizeFrom, this.sizeTo, this.stackFrom, this.stackTo, this.rot, this.lives);
  final int sizeFrom, sizeTo;
  final double stackFrom, stackTo, rot;
  final int? lives;
}

const _bands = {
  Difficulty.easy: _Band(3, 5, 0, 0.1, 0, null),
  Difficulty.medium: _Band(5, 6, 0.1, 0.2, 0, 5),
  Difficulty.hard: _Band(6, 7, 0.15, 0.25, 0.1, 3),
  Difficulty.extreme: _Band(7, 8, 0.2, 0.3, 0.15, 3),
  Difficulty.competitive: _Band(8, 9, 0.25, 0.35, 0.2, 2),
};

int? saidaLives(Difficulty d) => _bands[d]!.lives;

SaidaSpec saidaSpecFor(Difficulty d, double t) {
  final b = _bands[d]!;
  t = t.clamp(0.0, 1.0);
  final size = (b.sizeFrom + (b.sizeTo - b.sizeFrom) * t).round();
  return SaidaSpec(
    width: size,
    height: size,
    stackShare: b.stackFrom + (b.stackTo - b.stackFrom) * t,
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
const saidaDailySpec = SaidaSpec(width: 15, height: 15, stackShare: 0.25, rotatingShare: 0.15);
const int saidaDailyLives = 3;

SaidaPuzzle saidaDailyMassive(int seed) => generateSaida(saidaDailySpec, seed);
