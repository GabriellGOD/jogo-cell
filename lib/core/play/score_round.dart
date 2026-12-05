import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import 'puzzle_round.dart';

export 'puzzle_round.dart' show RoundStat, GameFeedback, Sfx;

/// Uma partida de um jogo de pontuação (sem fases): joga até acabar.
abstract class ScoreRound extends ChangeNotifier {
  int get score;
  int get moves;
  bool get isOver;

  /// `true` quando acabou por completar o tabuleiro (e não por travar).
  bool get isCleared => false;

  List<int> get replay;

  /// Estatísticas próprias do jogo, além de pontos e tempo.
  List<RoundStat> stats(AppLocalizations l) => const [];

  Widget buildBoard(BuildContext context, {required bool enabled});

  /// Controles extras abaixo do tabuleiro (ex.: teclado de números).
  Widget? buildControls(BuildContext context, {required bool enabled}) => null;

  /// Itens especiais que este jogo aceita (ids de `GameItem`).
  List<String> get itemIds => const [];

  /// Aplica o item. Retorna `false` se agora não faz efeito (o item não é
  /// gasto).
  bool useItem(String id) => false;

  /// Se dá para continuar depois de perder.
  bool get canRevive => false;
  void revive() {}
}

/// Tudo que a tela de pontuação precisa saber de um jogo.
abstract interface class ScoreDefinition {
  String get gameId;

  /// Prefixo do código de seed mostrado ao jogador (ex.: "FU1").
  String get seedPrefix;

  /// Cria a partida. Pode demorar (tabuleiros massivos): a tela espera.
  Future<ScoreRound> createRound({
    required String variant,
    required int seed,
    required GameFeedback feedback,
  });

  /// Variante (regra e tamanho) do desafio diário massivo do dia.
  String dailyVariant(DateTime day);
  int dailySeed(DateTime day);

  /// Nome curto da variante (ex.: "Dobro · 8×8").
  String variantLabel(BuildContext context, String variant);

  String howTo(AppLocalizations l);
}
