/// Tipos compartilhados por todos os jogos e pela plataforma.
library;

/// Os cinco níveis de dificuldade de todo jogo.
enum Difficulty { easy, medium, hard, extreme, competitive }

/// Os três modos de jogo da plataforma.
enum GameMode { campaign, endless, daily }

/// Quantas fases de campanha cada dificuldade tem.
const int levelsPerDifficulty = 50;

/// Todas as fases da campanha formam uma trilha única: 1 a 50 no fácil,
/// 51 a 100 no médio e assim por diante. O jogador não escolhe dificuldade;
/// ela cresce conforme avança.
const int trailLength = levelsPerDifficulty * 5;

/// Dificuldade da fase [stage] (1..[trailLength]) da trilha.
Difficulty stageDifficulty(int stage) => Difficulty.values[(stage - 1) ~/ levelsPerDifficulty];

/// Posição da fase [stage] dentro da sua dificuldade (1..50).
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
