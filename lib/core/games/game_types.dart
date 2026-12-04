/// Tipos compartilhados por todos os jogos e pela plataforma.
library;

/// Os cinco níveis de dificuldade de todo jogo.
enum Difficulty { easy, medium, hard, extreme, competitive }

/// Os três modos de jogo da plataforma.
enum GameMode { campaign, endless, daily }

/// Quantas fases de campanha cada dificuldade tem.
const int levelsPerDifficulty = 50;
