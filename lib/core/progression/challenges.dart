/// Desafios diários (3 por dia: fácil, médio, difícil) e mensais (4 por
/// mês), iguais para todos: saem da data (UTC). Valores em
/// docs/progressao.md.
library;

import '../random/pcg32.dart';

/// O que um desafio conta. Cada valor é um contador do dia ou do mês.
enum ChallengeKind {
  /// Fases da trilha vencidas (qualquer jogo).
  stages,

  /// Fases da trilha vencidas num jogo ([Challenge.gameId]).
  stagesIn,

  /// Fases vencidas com 3 estrelas.
  stars3,

  /// Fases vencidas sem dica, item nem reviver.
  pure,

  /// Desafios diários de jogos concluídos (um por jogo por dia).
  dailies,

  /// Corridas no modo infinito terminadas.
  endless,

  /// Partidas de jogos de pontuação terminadas.
  score,

  /// Jogos diferentes jogados.
  games,

  /// XP ganho em partidas.
  xp,

  /// Dias com os 3 desafios diários completos (só mensal).
  trios,

  /// Conquistas resgatadas (só mensal).
  achievements,

  /// Dias de presença confirmados no calendário (só mensal).
  logins,
}

/// Prêmio de calendário, desafio ou baú.
class Prize {
  const Prize({this.diamonds = 0, this.xp = 0, this.items = const {}});
  final int diamonds;
  final int xp;

  /// id do item → quantidade.
  final Map<String, int> items;

  int get itemCount => items.values.fold(0, (a, b) => a + b);
}

class Challenge {
  const Challenge({
    required this.kind,
    required this.target,
    required this.tier,
    required this.prize,
    this.gameId,
  });

  final ChallengeKind kind;
  final int target;

  /// 0 fácil, 1 médio, 2 difícil, 3 mensal.
  final int tier;
  final Prize prize;
  final String? gameId;

  /// Nome do contador que este desafio lê.
  String get counter => kind == ChallengeKind.stagesIn ? 'stagesIn:$gameId' : kind.name;
}

/// Jogos de fases (para "vença N fases em X").
const challengePuzzleGames = ['trama', 'saida', 'desmonta', 'pinos', 'pilha', 'soma'];

/// Itens dados por desafios e baús (os que servem em mais jogos).
const challengeItems = ['reveal', 'undo', 'hammer', 'shuffle', 'bomb'];

// --- Prêmios ---
const dailyChallengeXp = [25, 50, 90];

/// Itens dos desafios do dia (fácil, médio, difícil). Antes 1 em cada
/// (~90 itens/mês); agora só o difícil, para comprar itens continuar valendo.
const dailyChallengeItems = [0, 0, 1];
const dailyTrioPrize = Prize(diamonds: 10, xp: 60);
const monthlyChallengeDiamonds = 20;
const monthlyChallengeXp = 300;
const monthlyAllDiamonds = 40;
const monthlyAllXp = 500;
const monthlyAllItems = 2;
const loginPrize = Prize(diamonds: 2, xp: 10);
const weekChestDiamonds = 20;
const weekChestXp = 100;
const weekChestItems = 2;
const monthChestDiamonds = 80;
const monthChestXp = 400;
const monthChestItems = 4;

/// Modelos: (tipo, alvo) por dificuldade.
const _easy = [
  (ChallengeKind.stages, 3),
  (ChallengeKind.games, 2),
  (ChallengeKind.endless, 1),
  (ChallengeKind.score, 2),
  (ChallengeKind.dailies, 1),
];
const _medium = [
  (ChallengeKind.stages, 6),
  (ChallengeKind.stagesIn, 3),
  (ChallengeKind.stars3, 3),
  (ChallengeKind.games, 4),
  (ChallengeKind.dailies, 2),
  (ChallengeKind.xp, 150),
];
const _hard = [
  (ChallengeKind.stages, 12),
  (ChallengeKind.stagesIn, 6),
  (ChallengeKind.pure, 5),
  (ChallengeKind.dailies, 3),
  (ChallengeKind.xp, 400),
  (ChallengeKind.games, 6),
];
const _monthly = [
  (ChallengeKind.stages, 100),
  (ChallengeKind.dailies, 25),
  (ChallengeKind.trios, 12),
  (ChallengeKind.achievements, 8),
  (ChallengeKind.logins, 20),
  (ChallengeKind.xp, 6000),
  (ChallengeKind.games, 10),
  (ChallengeKind.endless, 20),
  (ChallengeKind.stars3, 60),
  (ChallengeKind.score, 30),
];

int _seedOf(String key) {
  var h = 0x811C9DC5;
  for (final c in key.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

Map<String, int> _items(Pcg32 rng, int n) {
  final out = <String, int>{};
  for (var i = 0; i < n; i++) {
    final id = challengeItems[rng.nextInt(challengeItems.length)];
    out[id] = (out[id] ?? 0) + 1;
  }
  return out;
}

/// Os 3 desafios do dia [dayKey] ("AAAA-MM-DD"), sem repetir o tipo.
List<Challenge> dailyChallengesFor(String dayKey) {
  final rng = Pcg32(_seedOf('daily:$dayKey'), 0x0C4A11);
  final used = <ChallengeKind>{};
  final out = <Challenge>[];
  for (final (tier, pool) in [(0, _easy), (1, _medium), (2, _hard)]) {
    var pick = pool[rng.nextInt(pool.length)];
    while (used.contains(pick.$1)) {
      pick = pool[rng.nextInt(pool.length)];
    }
    used.add(pick.$1);
    out.add(
      Challenge(
        kind: pick.$1,
        target: pick.$2,
        tier: tier,
        gameId: pick.$1 == ChallengeKind.stagesIn
            ? challengePuzzleGames[rng.nextInt(challengePuzzleGames.length)]
            : null,
        // Sorteia sempre 1 item (mantém a sequência do sorteio e os mesmos
        // desafios do dia de antes); só entrega onde dailyChallengeItems manda.
        prize: Prize(
          xp: dailyChallengeXp[tier],
          items: switch (_items(rng, 1)) {
            final it when dailyChallengeItems[tier] > 0 => it,
            _ => const {},
          },
        ),
      ),
    );
  }
  return out;
}

/// Os 4 desafios do mês [monthKey] ("AAAA-MM").
List<Challenge> monthlyChallengesFor(String monthKey) {
  final rng = Pcg32(_seedOf('month:$monthKey'), 0x30D7);
  final pool = List.of(_monthly);
  rng.shuffle(pool);
  return [
    for (final p in pool.take(4))
      Challenge(
        kind: p.$1,
        target: p.$2,
        tier: 3,
        prize: const Prize(diamonds: monthlyChallengeDiamonds, xp: monthlyChallengeXp),
      ),
  ];
}

/// Prêmio do bônus de completar os 4 mensais.
Prize monthlyAllPrize(String monthKey) => Prize(
  diamonds: monthlyAllDiamonds,
  xp: monthlyAllXp,
  items: _items(Pcg32(_seedOf('monthAll:$monthKey'), 7), monthlyAllItems),
);

/// Conteúdo do baú da semana que começa em [mondayKey].
Prize weekChestPrize(String mondayKey) => Prize(
  diamonds: weekChestDiamonds,
  xp: weekChestXp,
  items: _items(Pcg32(_seedOf('week:$mondayKey'), 3), weekChestItems),
);

/// Conteúdo do baú do mês [monthKey].
Prize monthChestPrize(String monthKey) => Prize(
  diamonds: monthChestDiamonds,
  xp: monthChestXp,
  items: _items(Pcg32(_seedOf('monthChest:$monthKey'), 5), monthChestItems),
);

// --- Datas: recebem o relógio do jogo (core/time/game_day.dart) ---

String monthKey(DateTime d) {
  final u = d.toUtc();
  return '${u.year}-${u.month.toString().padLeft(2, '0')}';
}

/// Segunda-feira (UTC) da semana de [d].
DateTime mondayOf(DateTime d) {
  final u = d.toUtc();
  final day = DateTime.utc(u.year, u.month, u.day);
  return day.subtract(Duration(days: day.weekday - 1));
}

int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;
