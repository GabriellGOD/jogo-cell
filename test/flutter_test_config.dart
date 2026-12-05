import 'dart:async';

import 'package:jogo_cell/core/play/hint_hand.dart';
import 'package:jogo_cell/features/play/how_to_dialog.dart';

/// Vale para todos os testes: sem o "Como jogar" automático da 1ª vez.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  firstTimeHelpEnabled = false;
  tutorialHintsEnabled = false;
  await testMain();
}
