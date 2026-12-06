/// Tempo de partida com precisão de milissegundos.
///
/// Medição: `Stopwatch` (relógio monotônico do sistema; não muda se o
/// usuário acertar o relógio do celular). Armazenamento: milissegundos
/// inteiros (`durationMs`). Comparação: sempre pelos milissegundos inteiros,
/// para o resultado salvo e o recém-medido ordenarem igual. Exibição: três
/// casas decimais, sem arredondar (trunca), igual ao que foi guardado.
library;

/// Corta o tempo medido para milissegundos inteiros (sem arredondar para
/// cima): é o valor que vai para o resultado, o ranking e a tela.
Duration msPrecise(Duration d) => Duration(milliseconds: d.inMilliseconds);

/// "m:ss.mmm" (ou "h:mm:ss.mmm" acima de uma hora). Ex.: 83 456 ms → "1:23.456".
String formatRaceTime(Duration d) => formatRaceMs(d.inMilliseconds);

String formatRaceMs(int totalMs) {
  final neg = totalMs < 0;
  var ms = totalMs.abs();
  final h = ms ~/ 3600000;
  ms -= h * 3600000;
  final m = ms ~/ 60000;
  ms -= m * 60000;
  final s = ms ~/ 1000;
  ms -= s * 1000;
  String two(int v) => v.toString().padLeft(2, '0');
  final frac = '${two(s)}.${ms.toString().padLeft(3, '0')}';
  final body = h > 0 ? '$h:${two(m)}:$frac' : '$m:$frac';
  return neg ? '-$body' : body;
}
