/// Tipos compartilhados por todos os jogos e pela plataforma.
library;

import 'dart:math';

/// Os cinco níveis de dificuldade de todo jogo.
enum Difficulty { easy, medium, hard, extreme, competitive }

/// Os três modos de jogo da plataforma.
enum GameMode { campaign, endless, daily }

/// Quantas fases de campanha cada dificuldade tem (1000 na trilha toda).
const int levelsPerDifficulty = 200;

/// Todas as fases da campanha formam uma trilha única: 1 a 200 no fácil,
/// 201 a 400 no médio e assim por diante. O jogador não escolhe dificuldade;
/// ela cresce conforme avança.
const int trailLength = levelsPerDifficulty * 5;

/// Dificuldade da fase [stage] (1..[trailLength]) da trilha.
Difficulty stageDifficulty(int stage) => Difficulty.values[(stage - 1) ~/ levelsPerDifficulty];

/// Posição da fase [stage] dentro da sua dificuldade (1..[levelsPerDifficulty]).
int stageLevel(int stage) => (stage - 1) % levelsPerDifficulty + 1;

/// Número na trilha da fase [level] da dificuldade [d].
int stageOf(Difficulty d, int level) => d.index * levelsPerDifficulty + level;

/// O desafio diário é igual para todos e sempre massivo (tabuleiro
/// grande). Conta como a dificuldade mais alta na pontuação.
const Difficulty dailyDifficulty = Difficulty.competitive;

/// Quantos desafios do modo infinito antes de subir um degrau.
const int endlessStepLength = 6;

/// Dificuldade do desafio [index] (0, 1, 2…) de uma corrida no infinito:
/// começa no fácil e sobe um degrau a cada [endlessStepLength] desafios.
Difficulty endlessDifficulty(int index) =>
    Difficulty.values[(index ~/ endlessStepLength).clamp(0, Difficulty.values.length - 1)];

/// Avanço (0..1) dentro do degrau atual do infinito. No último degrau
/// continua subindo devagar até o máximo.
double endlessProgress(int index) {
  const last = (5 - 1) * endlessStepLength;
  if (index >= last) return ((index - last) / 12).clamp(0.0, 1.0);
  return (index % endlessStepLength) / endlessStepLength;
}

/// Onde uma partida fica na curva de dificuldade de um jogo.
///
/// [t] vai de 0 (primeira fase) a 1 (última fase da trilha). [wave] dá
/// variação de fase para fase, para a trilha não ficar repetitiva: a cada
/// 10 fases a última é uma "fase desafio" (+1) e a seguinte é um respiro
/// (-1). [shape] (0, 1 ou 2) muda o formato (ex.: tabuleiro mais alto).
class StagePoint {
  const StagePoint(this.t, {this.wave = 0, this.shape = 0});
  final double t;
  final int wave;
  final int shape;

  /// Valor entre [a] e [b] nesta posição. [curve] < 1 sobe mais rápido no
  /// começo (as primeiras fases já não são triviais).
  double lerp(num a, num b, {double curve = 1}) => a + (b - a) * _pow(t, curve);

  int lerpInt(num a, num b, {double curve = 1}) => lerp(a, b, curve: curve).round();

  static double _pow(double x, double e) => x <= 0 ? 0 : pow(x, e).toDouble();
}

/// Posição da fase [level] da dificuldade [d] numa trilha de [length] fases.
StagePoint campaignPoint(Difficulty d, int level, {int length = trailLength}) {
  final stage = stageOf(d, level);
  final t = ((stage - 1) / (length - 1)).clamp(0.0, 1.0);
  final k = stage % 10;
  final wave = stage <= 3 ? 0 : (k == 0 ? 1 : (k == 1 ? -1 : 0));
  final shape = ((stage * 2654435761) >>> 7) % 3;
  return StagePoint(t, wave: wave, shape: shape);
}

/// Posição do desafio [index] de uma corrida no infinito.
StagePoint endlessPoint(int index) {
  final d = endlessDifficulty(index);
  final t = ((d.index + endlessProgress(index)) / Difficulty.values.length).clamp(0.0, 1.0);
  return StagePoint(t, shape: index % 3);
}

/// Posição de um desafio avulso numa dificuldade (ex.: diário de antes).
StagePoint difficultyPoint(Difficulty d, [double within = 0.6]) =>
    StagePoint((d.index + within) / Difficulty.values.length);
