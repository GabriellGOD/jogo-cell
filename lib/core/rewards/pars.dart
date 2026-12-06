/// Referências de desempenho por jogo ("par"): quanto um jogador muito bom
/// faz. Servem para os rankings de demonstração e para as metas das
/// conquistas de recorde e de tempo. Ajuste aqui quando a pontuação de um
/// jogo mudar; nada mais precisa mudar.
library;

/// Jogos de fases: recorde do infinito e tempo do desafio diário.
const _puzzlePar = <String, ({int endlessTop, int dailyMs})>{
  'trama': (endlessTop: 15000, dailyMs: 240000),
  'saida': (endlessTop: 12000, dailyMs: 180000),
  'desmonta': (endlessTop: 10000, dailyMs: 150000),
  'pinos': (endlessTop: 12000, dailyMs: 200000),
  'pilha': (endlessTop: 12000, dailyMs: 240000),
  'soma': (endlessTop: 9000, dailyMs: 300000),
};

/// Jogos de pontuação: pontos de um jogador muito bom por tamanho.
int _scoreTop(String gameId, int n) => switch (gameId) {
  'funde' => 1500 * n * n,
  'quadra' => 40 * n * n,
  'encaixe' => 100 * n * n,
  'sobe' => 2500 * n,
  _ => 1000 * n * n,
};

/// Jogos de pontuação (sem fases nem tempo no ranking).
const scoreGameIds = {'funde', 'quadra', 'encaixe', 'sobe'};

/// Tamanho do desafio diário de cada jogo de pontuação.
const dailySizes = {'funde': 5, 'quadra': 12, 'encaixe': 8, 'sobe': 5};

/// Tamanho padrão de cada jogo de pontuação (para metas de conquistas).
const _defaultSize = {'funde': 4, 'quadra': 9, 'encaixe': 8, 'sobe': 5};

bool hasTimeBoard(String gameId) => _puzzlePar.containsKey(gameId);

/// Tempo de referência do desafio diário (só jogos de fases).
int dailyParMs(String gameId) => _puzzlePar[gameId]?.dailyMs ?? 180000;

/// Tamanho dentro do texto de variante ("regra:tamanho" ou "tamanho").
int variantSize(String? variant, String gameId) {
  final last = variant?.split(':').last;
  return int.tryParse(last ?? '') ?? _defaultSize[gameId] ?? 5;
}

/// Pontos de um jogador muito bom: no infinito (jogos de fases) ou numa
/// variante (jogos de pontuação).
int scorePar(String gameId, {String? variant}) {
  final p = _puzzlePar[gameId];
  if (p != null) return p.endlessTop;
  return _scoreTop(gameId, variantSize(variant, gameId));
}
