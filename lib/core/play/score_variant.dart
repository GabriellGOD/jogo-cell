import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../games/game_module.dart';
import '../random/pcg32.dart';

/// Dia (UTC) desde 01/01/2026, para rodízios do desafio diário.
int dayNumber(DateTime day) {
  final u = day.toUtc();
  return DateTime.utc(u.year, u.month, u.day).difference(DateTime.utc(2026)).inDays;
}

/// Seed do desafio diário de um jogo: igual para todos no mesmo dia (UTC).
int scoreDailySeed(DateTime day, int salt) {
  final u = day.toUtc();
  return Pcg32(u.year * 10000 + u.month * 100 + u.day, salt).nextUint32();
}

/// Separa "regra:tamanho" (ou só "tamanho").
({String? rule, int size}) parseScoreVariant(String v) {
  final i = v.indexOf(':');
  return i < 0
      ? (rule: null, size: int.parse(v))
      : (rule: v.substring(0, i), size: int.parse(v.substring(i + 1)));
}

/// Opções de tamanho quadrado; os de [massiveFrom] para cima são "massivos".
List<ScoreOption> squareSizes(List<int> sizes, {required int massiveFrom}) => [
  for (final n in sizes)
    ScoreOption(
      '$n',
      (c) => n >= massiveFrom ? '$n×$n · ${c.l10n.sizeMassive}' : '$n×$n',
      massive: n >= massiveFrom,
    ),
];

String sizeText(BuildContext c, int n, {required bool massive}) =>
    massive ? '$n×$n · ${c.l10n.sizeMassive}' : '$n×$n';
