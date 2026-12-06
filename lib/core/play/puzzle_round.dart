import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../games/game_types.dart';
import '../scoring/score.dart';
import 'feedback.dart';

export 'feedback.dart';

/// Um número mostrado no topo da partida (ex.: "Pares 3/6").
class RoundStat {
  const RoundStat(this.label, this.value);
  final String label;
  final String value;
}

/// Uma partida de um desafio, do ponto de vista da plataforma.
///
/// Cada jogo implementa isto em volta das suas regras puras. A tela de
/// partida genérica cuida do resto: relógio, modos, pontuação, estrelas,
/// salvamento, ranking e tela de resultado.
abstract class PuzzleRound extends ChangeNotifier {
  int get moves;

  /// Jogadas de uma solução perfeita (para a eficiência na pontuação).
  int get optimalMoves;

  /// Erros cometidos (toques inválidos). Jogos sem erro retornam 0.
  int get mistakes => 0;

  /// Vidas da partida; `null` = ilimitadas.
  int? get lives => null;

  bool get isSolved;
  bool get isFailed => lives != null && mistakes >= lives!;
  bool get canUndo;
  void undo();

  /// Título da folha de derrota.
  String failureTitle(AppLocalizations l) => l.outOfLives;

  /// Tempo de referência para a parte de velocidade da pontuação.
  Duration get referenceTime;

  /// Tempo devolvido ao relógio do infinito ao resolver este desafio.
  Duration get endlessBonus => referenceTime * 0.75;

  /// Jogadas registradas, para validação futura no servidor.
  List<int> get replay;

  /// Estrelas (1 a 3) ao concluir.
  int get stars;

  /// Estatísticas próprias do jogo, além de jogadas e tempo.
  List<RoundStat> stats(AppLocalizations l) => const [];

  Widget buildBoard(BuildContext context, {required bool enabled});

  /// Mostra a mãozinha indicando uma jogada boa (primeiras fases e quando
  /// o jogador fica parado). A tela liga e desliga; o jogo desenha.
  bool showHint = false;

  /// Dica paga. Por padrão liga a mãozinha numa jogada boa até a próxima
  /// jogada; um jogo pode fazer outra coisa (ex.: marcar o que está errado).
  /// Retorna `null` se agora não há dica (nada é cobrado), 0 se mostrou a
  /// mãozinha ou quantas coisas erradas marcou.
  int? hint() {
    showHint = true;
    return 0;
  }

  /// Motivo para recusar a dica agora (nada é cobrado), ou `null`. A tela
  /// pergunta antes de cobrar e de revelar qualquer coisa.
  String? hintBlocked(AppLocalizations l) => null;

  /// Aviso mostrado depois de uma dica, se o jogo tiver um.
  String? hintNote(AppLocalizations l) => null;

  /// Limite de tempo da partida (fora do infinito), ou `null`. Ao passar,
  /// a tela chama [timeUp].
  Duration? get timeLimit => null;
  void timeUp() {}

  /// Mostra o número de jogadas no topo (jogos com contador próprio, não).
  bool get showMoves => true;

  /// Se a tela pode dar zoom de pinça no tabuleiro (jogos com giro 3D
  /// próprio, não).
  bool get zoomable => true;

  /// Itens especiais que este jogo aceita (ids de `GameItem`).
  List<String> get itemIds => const [];

  /// Aplica o item. Retorna `false` se agora não faz efeito (não é gasto).
  bool useItem(String id) => false;

  /// Se dá para continuar depois de perder (ex.: devolver uma vida).
  bool get canRevive => false;
  void revive() {}

  /// Nome do modo especial desta partida (ex.: "Cubo 4×4"), se houver.
  String? modeLabel(AppLocalizations l) => null;

  /// Instrução do modo especial, mostrada no primeiro desafio.
  String? intro(AppLocalizations l) => null;
}

/// Jogo cuja dica marca o que o jogador fez de errado (ex.: Soma, Quadra).
/// Quando não há nada errado, a dica mostra a mãozinha.
abstract interface class HasWrongMarks {}

/// Tudo que a tela genérica precisa saber de um jogo.
abstract interface class PuzzleDefinition {
  String get gameId;

  /// Prefixo do código de seed mostrado ao jogador (ex.: "TR1").
  String get seedPrefix;

  ScoringRule get scoring;

  int campaignSeed(Difficulty d, int level);
  int dailySeed(DateTime day, Difficulty d);

  /// Cria a partida. [index] conta os desafios de uma corrida do infinito.
  /// Com [replay], refaz as jogadas de uma partida salva (lança
  /// `FormatException` se o replay não servir mais).
  PuzzleRound createRound({
    required GameMode mode,
    required Difficulty difficulty,
    required int seed,
    int level,
    int index,
    String? variant,
    List<int>? replay,
    required GameFeedback feedback,
  });

  /// Instrução curta mostrada nas primeiras fases.
  String howTo(AppLocalizations l);
}
