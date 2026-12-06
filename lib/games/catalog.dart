import '../core/games/game_module.dart';
import 'desmonta/desmonta_module.dart';
import 'encaixe/encaixe_module.dart';
import 'funde/funde_module.dart';
import 'pilha/pilha_module.dart';
import 'pinos/pinos_module.dart';
import 'quadra/quadra_module.dart';
import 'saida/saida_module.dart';
import 'sobe/sobe_module.dart';
import 'soma/soma_module.dart';
import 'trama/trama_module.dart';

/// Registro de jogos do hub. Para adicionar um jogo: criar o módulo e
/// incluí-lo nesta lista. Nada mais na plataforma muda.
const List<GameModule> gameCatalog = [
  TramaModule(),
  SaidaModule(),
  DesmontaModule(),
  PinosModule(),
  PilhaModule(),
  SomaModule(),
  QuadraModule(),
  FundeModule(),
  EncaixeModule(),
  SobeModule(),
];

GameModule? gameById(String id) {
  for (final g in gameCatalog) {
    if (g.manifest.id == id) return g;
  }
  return null;
}
