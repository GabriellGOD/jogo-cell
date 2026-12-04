import '../../../core/random/pcg32.dart';
import 'puzzle.dart';

/// Versão do gerador. Mudou o algoritmo? Suba a versão e mantenha a antiga,
/// para seeds e replays antigos continuarem reproduzíveis.
const int tramaGeneratorVersion = 1;

class TramaSpec {
  const TramaSpec({
    required this.width,
    required this.height,
    required this.colors,
    this.minPathLength = 3,
  });

  final int width;
  final int height;
  final int colors;
  final int minPathLength;
}

/// Gera uma fase a partir da solução, então toda fase tem solução.
///
/// 1. Monta um caminho que passa por todas as células (zigue-zague).
/// 2. Embaralha esse caminho com movimentos "backbite", que mantêm a
///    propriedade de passar por todas as células.
/// 3. Corta o caminho em [TramaSpec.colors] pedaços; as pontas de cada
///    pedaço viram um par de cores.
TramaPuzzle generateTrama(TramaSpec spec, int seed) {
  final w = spec.width, h = spec.height, n = w * h;
  if (spec.colors * spec.minPathLength > n) {
    throw ArgumentError('cores demais para o tabuleiro');
  }
  final rng = Pcg32(seed, 0x7A3A);

  // 1. Zigue-zague.
  final path = <int>[];
  for (var y = 0; y < h; y++) {
    for (var i = 0; i < w; i++) {
      final x = y.isEven ? i : w - 1 - i;
      path.add(y * w + x);
    }
  }

  // 2. Backbite.
  final pos = List<int>.filled(n, 0);
  void reindex() {
    for (var i = 0; i < n; i++) {
      pos[path[i]] = i;
    }
  }

  reindex();
  final steps = n * 40;
  for (var s = 0; s < steps; s++) {
    final fromStart = rng.nextInt(2) == 0;
    if (!fromStart) {
      _reverse(path, 0, n - 1);
      reindex();
    }
    final end = path[0];
    final ex = end % w, ey = end ~/ w;
    final options = <int>[
      if (ex > 0) end - 1,
      if (ex < w - 1) end + 1,
      if (ey > 0) end - w,
      if (ey < h - 1) end + w,
    ];
    final nb = options[rng.nextInt(options.length)];
    final i = pos[nb];
    if (i <= 1) continue; // já é o vizinho no caminho
    // Liga a ponta ao vizinho: inverte o trecho path[0..i-1].
    _reverse(path, 0, i - 1);
    for (var k = 0; k < i; k++) {
      pos[path[k]] = k;
    }
  }

  // 3. Cortes: tamanhos aleatórios com mínimo garantido.
  final k = spec.colors;
  final lengths = List<int>.filled(k, spec.minPathLength);
  var remaining = n - k * spec.minPathLength;
  while (remaining > 0) {
    lengths[rng.nextInt(k)]++;
    remaining--;
  }
  final pairs = <TramaPair>[];
  final solution = <List<int>>[];
  var start = 0;
  for (final len in lengths) {
    final seg = path.sublist(start, start + len);
    pairs.add(TramaPair(seg.first, seg.last));
    solution.add(seg);
    start += len;
  }

  // Ordem das cores embaralhada, para a cor 0 não ser sempre a do canto.
  final order = List<int>.generate(k, (i) => i);
  rng.shuffle(order);
  return TramaPuzzle(
    width: w,
    height: h,
    pairs: [for (final i in order) pairs[i]],
    solution: [for (final i in order) solution[i]],
  );
}

void _reverse(List<int> a, int i, int j) {
  while (i < j) {
    final t = a[i];
    a[i] = a[j];
    a[j] = t;
    i++;
    j--;
  }
}

/// Mede o quanto a fase se resolve "sozinha" por jogadas óbvias.
///
/// Repete: se a cabeça de algum caminho tem só uma célula livre possível,
/// avança. Quanto menos células se resolvem assim, mais a fase exige
/// planejamento. Retorna de 0 (tudo óbvio) a 1 (nada óbvio).
double tramaPlanningScore(TramaPuzzle p) {
  final owner = List<int>.filled(p.cellCount, -1);
  final heads = <List<int>>[];
  for (var c = 0; c < p.colorCount; c++) {
    owner[p.pairs[c].a] = c;
    owner[p.pairs[c].b] = c;
    heads.add([p.pairs[c].a, p.pairs[c].b]);
  }
  final done = List<bool>.filled(p.colorCount, false);
  var forced = 0;
  var changed = true;
  while (changed) {
    changed = false;
    for (var c = 0; c < p.colorCount; c++) {
      if (done[c]) continue;
      for (var side = 0; side < 2; side++) {
        final head = heads[c][side];
        final other = heads[c][1 - side];
        if (p.adjacent(head, other)) {
          done[c] = true;
          changed = true;
          break;
        }
        final free = p.neighbors(head).where((x) => owner[x] < 0).toList();
        if (free.length == 1) {
          owner[free.first] = c;
          heads[c][side] = free.first;
          forced++;
          changed = true;
        }
      }
    }
  }
  final interior = p.cellCount - 2 * p.colorCount;
  if (interior <= 0) return 0;
  return 1 - forced / interior;
}

/// Gera e filtra: descarta fases com pares encostados (solução óbvia e
/// estranha) ou fora da faixa de planejamento pedida. As tentativas seguem
/// uma sequência fixa de sub-seeds, então o resultado continua reproduzível.
TramaPuzzle generateTramaFiltered(
  TramaSpec spec,
  int seed, {
  double minPlanning = 0,
  double maxPlanning = 1,
  int maxAttempts = 400,
}) {
  TramaPuzzle? best;
  var bestDistance = double.infinity;
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    final sub = (seed + attempt * 0x9E3779B1) & 0xFFFFFFFF;
    final p = generateTrama(spec, sub);
    if (p.pairs.any((pair) => p.adjacent(pair.a, pair.b))) continue;
    final score = tramaPlanningScore(p);
    if (score >= minPlanning && score <= maxPlanning) return p;
    final d = score < minPlanning ? minPlanning - score : score - maxPlanning;
    if (d < bestDistance) {
      bestDistance = d;
      best = p;
    }
  }
  // Nenhuma tentativa caiu na faixa: usa a mais próxima.
  return best ?? generateTrama(spec, seed);
}
