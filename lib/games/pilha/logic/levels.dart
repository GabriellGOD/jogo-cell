import '../../../core/games/game_types.dart';
import '../../../core/random/pcg32.dart';
import 'pilha.dart';

/// Curva da Pilha: de 16 peças em 2 camadas até 120 peças em 5 camadas,
/// numa mesa maior e com mais pares do mesmo símbolo (armadilhas).
PilhaSpec pilhaSpecAt(StagePoint p) {
  var tiles = (p.lerpInt(16, 120, curve: 0.85) + 6 * p.wave).clamp(12, 128);
  if (tiles.isOdd) tiles++;
  final side = p.lerpInt(5, 10);
  return PilhaSpec(
    width: side + (p.shape == 1 ? 1 : 0),
    height: side + (p.shape == 2 ? 1 : 0),
    tiles: tiles,
    layers: p.lerpInt(2, 5, curve: 0.8),
    // 2 pares por símbolo é o que mais cria armadilhas.
    copies: 2,
    trap: p.lerp(0.35, 0.95, curve: 0.8),
  );
}

PilhaSpec pilhaSpecFor(Difficulty d, double t) => pilhaSpecAt(difficultyPoint(d, t));

int pilhaCampaignSeed(Difficulty d, int level) =>
    Pcg32(0x50494C48 ^ (d.index << 8) ^ level).nextUint32();

int pilhaDailySeed(DateTime day, Difficulty d) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, 0xA1 + d.index).nextUint32();
}

PilhaPuzzle pilhaCampaignLevel(Difficulty d, int level) =>
    generatePilha(pilhaSpecAt(campaignPoint(d, level)), pilhaCampaignSeed(d, level));

PilhaPuzzle pilhaDailyFromSeed(int seed, Difficulty d) => generatePilha(pilhaSpecFor(d, 0.6), seed);

/// Desafio [index] de uma corrida no infinito; sobe de degrau sozinho.
PilhaPuzzle pilhaEndless(int runSeed, int index) =>
    generatePilha(pilhaSpecAt(endlessPoint(index)), Pcg32(runSeed, index).nextUint32());

/// Desafio diário massivo: mesa grande com quatro camadas.
const pilhaDailySpec = PilhaSpec(width: 9, height: 9, tiles: 96, layers: 4, copies: 2, trap: 0.9);

PilhaPuzzle pilhaDailyMassive(int seed) => generatePilha(pilhaDailySpec, seed);
