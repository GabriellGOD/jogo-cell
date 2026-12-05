import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'pilha.dart';

class _Band {
  const _Band(
    this.w,
    this.h,
    this.tilesFrom,
    this.tilesTo,
    this.layersFrom,
    this.layersTo,
    this.copies,
  );
  final int w, h, tilesFrom, tilesTo, layersFrom, layersTo, copies;
}

const _bands = {
  Difficulty.easy: _Band(4, 4, 8, 16, 1, 2, 1),
  Difficulty.medium: _Band(5, 5, 16, 24, 2, 2, 2),
  Difficulty.hard: _Band(5, 6, 22, 32, 2, 3, 2),
  Difficulty.extreme: _Band(6, 6, 30, 40, 3, 3, 2),
  Difficulty.competitive: _Band(6, 7, 38, 48, 3, 3, 2),
};

PilhaSpec pilhaSpecFor(Difficulty d, double t) {
  final b = _bands[d]!;
  t = t.clamp(0.0, 1.0);
  int lerp(int a, int z) => (a + (z - a) * t).round();
  var tiles = lerp(b.tilesFrom, b.tilesTo);
  if (tiles.isOdd) tiles++;
  return PilhaSpec(
    width: b.w,
    height: b.h,
    tiles: tiles,
    layers: lerp(b.layersFrom, b.layersTo),
    copies: b.copies,
  );
}

int pilhaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x50494C48 ^ (d.index << 8) ^ level).nextUint32();

int pilhaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0xA1 + d.index).nextUint32();
}

PilhaPuzzle pilhaCampaignLevel(Difficulty d, int level) => generatePilha(
  pilhaSpecFor(d, (level - 1) / (levelsPerDifficulty - 1)),
  pilhaCampaignSeed(d, level),
);

PilhaPuzzle pilhaDailyFromSeed(int seed, Difficulty d) => generatePilha(pilhaSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
PilhaPuzzle pilhaEndless(int runSeed, int index) => generatePilha(
  pilhaSpecFor(endlessDifficulty(index), endlessProgress(index)),
  Pcg32(runSeed, index).nextUint32(),
);

/// Desafio diário massivo: mesa grande com quatro camadas.
const pilhaDailySpec = PilhaSpec(width: 8, height: 8, tiles: 64, layers: 4, copies: 2);

PilhaPuzzle pilhaDailyMassive(int seed) => generatePilha(pilhaDailySpec, seed);
