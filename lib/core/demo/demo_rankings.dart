import 'dart:math';

import '../random/pcg32.dart';
import '../rewards/avatars.dart';
import '../rewards/pars.dart';
import '../time/game_day.dart';

/// RANKINGS DE DEMONSTRAÇÃO (PROVISÓRIOS).
///
/// Jogadores e resultados fictícios, gerados no aparelho, só para dar a
/// sensação de competição enquanto não há servidor. Regras:
/// * nada daqui é salvo nem entra no [LeaderboardService] (resultados reais);
/// * a tela sempre marca estes rankings como demonstração;
/// * o resultado real do jogador só é *comparado* com eles na tela.
///
/// Quando o ranking online existir, apague a pasta `core/demo` e as telas
/// que usam [demoBoard] passam a ler o `LeaderboardService` online.
class DemoPlayer {
  const DemoPlayer(this.nickname, this.avatarId, this.skill);
  final String nickname;
  final String avatarId;

  /// 0 (iniciante) a 1 (o melhor).
  final double skill;
}

/// Tipo de quadro: desafio diário de hoje ou recordes de todos os tempos.
enum DemoBoardKind { daily, records }

class DemoEntry {
  const DemoEntry(this.player, this.value);
  final DemoPlayer player;

  /// Pontos, ou milissegundos quando o quadro é de tempo.
  final int value;
}

class DemoBoard {
  const DemoBoard({required this.entries, required this.byTime});

  /// Já ordenado do melhor para o pior.
  final List<DemoEntry> entries;

  /// `true`: menor valor (tempo em ms) é melhor.
  final bool byTime;

  bool better(int a, int b) => byTime ? a < b : a > b;

  /// Posição (1 = primeiro) que [value] teria neste quadro. Empate fica
  /// atrás de quem já estava.
  int rankOf(int value) {
    var r = 1;
    for (final e in entries) {
      if (better(value, e.value)) break;
      r++;
    }
    return r;
  }

  /// O jogador logo à frente de quem tem [value] (a próxima meta), ou
  /// `null` se [value] já é o primeiro.
  DemoEntry? nextTarget(int? value) {
    if (value == null) return entries.isEmpty ? null : entries.last;
    final r = rankOf(value);
    return r <= 1 ? null : entries[r - 2];
  }
}

const demoPlayerCount = 240;

final List<DemoPlayer> demoPlayers = _makePlayers();

List<DemoPlayer> _makePlayers() {
  final rng = Pcg32(0xDE30);
  final names = <String>{};
  final avatars = [for (final a in avatarCatalog) a.id];
  final out = <DemoPlayer>[];
  while (out.length < demoPlayerCount) {
    final n = _nickname(rng);
    if (n.length < 3 || n.length > 16 || !names.add(n.toLowerCase())) continue;
    // Habilidade com poucos muito bons e muitos medianos.
    final u = (rng.nextUint32() + 1) / 4294967297.0;
    out.add(DemoPlayer(n, avatars[rng.nextInt(avatars.length)], pow(u, 1.8).toDouble()));
  }
  return out;
}

const _names = [
  'Luna',
  'Zeca',
  'Kiko',
  'Nina',
  'Rafa',
  'Duda',
  'Tati',
  'Leo',
  'Bia',
  'Gabi',
  'Juju',
  'Theo',
  'Malu',
  'Caio',
  'Lia',
  'Yuki',
  'Hana',
  'Mei',
  'Jin',
  'Ana',
  'Sol',
  'Max',
  'Tom',
  'Iris',
  'Noah',
  'Liv',
  'Sam',
  'Ravi',
  'Ayla',
  'Enzo',
  'Pepe',
  'Lola',
  'Hugo',
  'Ines',
  'Mika',
  'Sora',
  'Kai',
  'Nico',
  'Vivi',
  'Lulu',
  'Dani',
  'Feli',
  'Gus',
  'Otto',
  'Pia',
  'Rui',
  'Tess',
  'Ugo',
  'Vera',
  'Wes',
  'Yan',
  'Zoe',
  'Bento',
  'Cora',
  'Dora',
  'Elis',
  'Fabi',
  'Guto',
  'Jade',
  'Kira',
  'Lino',
];
const _words = [
  'Raposa',
  'Coruja',
  'Pixel',
  'Cubo',
  'Mestre',
  'Ninja',
  'Turbo',
  'Trovao',
  'Cometa',
  'Logica',
  'Enigma',
  'Brisa',
  'Foguete',
  'Mago',
  'Panda',
  'Tigre',
  'Sombra',
  'Fenix',
  'Neon',
  'Atlas',
  'Zen',
  'Byte',
  'Nova',
  'Fox',
  'Owl',
  'Brain',
  'Puzzle',
  'Quantum',
  'Rapido',
  'Astro',
  'Lobo',
  'Polvo',
  'Gato',
  'Kraken',
  'Vortex',
  'Prisma',
  'Delta',
  'Sigma',
  'Orion',
  'Lince',
  'Dragao',
  'Cerebro',
  'Blitz',
  'Mochi',
  'Tofu',
  'Bolt',
  'Echo',
  'Gizmo',
  'Nimbus',
  'Rubi',
  'Jade',
];

String _nickname(Pcg32 rng) {
  String pick(List<String> l) => l[rng.nextInt(l.length)];
  final num = rng.nextInt(1000);
  return switch (rng.nextInt(8)) {
    0 => '${pick(_names)}$num',
    1 => '${pick(_words)}_${pick(_names)}',
    2 => '${pick(_names)}${pick(_words)}',
    3 => '${pick(_words).toLowerCase()}.${pick(_names).toLowerCase()}',
    4 => 'x${pick(_words)}x',
    5 => '${pick(_names)}_${1990 + rng.nextInt(20)}',
    6 => '${pick(_words)}${rng.nextInt(100)}',
    _ => '${pick(_names).toLowerCase()}_${pick(_words).toLowerCase()}',
  };
}

int _hash(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

String _dayKey(DateTime d) {
  final u = gameClock(d);
  return '${u.year}-${u.month}-${u.day}';
}

/// Quadro de demonstração de um jogo.
///
/// * [DemoBoardKind.daily]: resultados do desafio de hoje. Jogos de fases:
///   tempo (ms); jogos de pontuação: pontos na variante do dia.
/// * [DemoBoardKind.records]: recordes. Jogos de fases: pontos no
///   infinito; jogos de pontuação: pontos na [variant] escolhida.
///
/// O quadro diário muda a cada dia e cresce ao longo do dia (mais gente
/// "jogou"); o de recordes é fixo por jogo e variante.
DemoBoard demoBoard({
  required String gameId,
  required DemoBoardKind kind,
  String? variant,
  required DateTime now,
}) {
  final byTime = kind == DemoBoardKind.daily && hasTimeBoard(gameId);
  final key =
      '$gameId|${kind.name}|${variant ?? ''}|'
      '${kind == DemoBoardKind.daily ? _dayKey(now) : ''}';
  final rng = Pcg32(_hash(key));
  // Quem participa: no diário, uma parte dos jogadores, mais com o passar do dia.
  final hour = now.toUtc().hour + now.toUtc().minute / 60;
  final share = kind == DemoBoardKind.daily ? 0.12 + 0.30 * (hour / 24) : 0.8;
  final par = byTime ? dailyParMs(gameId) : scorePar(gameId, variant: variant);
  final entries = <DemoEntry>[];
  for (final p in demoPlayers) {
    final roll = rng.nextInt(10000) / 10000;
    // Os melhores jogam mais (e aparecem em mais quadros).
    if (roll > share + 0.35 * p.skill) continue;
    final noise = 0.85 + rng.nextInt(3000) / 10000; // 0,85 a 1,15
    final int value;
    if (byTime) {
      final f = 0.55 + 1.9 * pow(1 - p.skill, 1.3);
      value = (par * f * noise).round() + rng.nextInt(1000); // ms "quebrados"
    } else {
      final f = 0.04 + 0.96 * pow(p.skill, 1.6);
      value = max(10, (par * f * noise).round());
    }
    entries.add(DemoEntry(p, value));
  }
  entries.sort((a, b) => byTime ? a.value.compareTo(b.value) : b.value.compareTo(a.value));
  return DemoBoard(entries: entries, byTime: byTime);
}
