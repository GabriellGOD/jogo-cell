import 'package:material_ui/material_ui.dart';

/// Mira de um item com alvo (Martelo, Bomba…): o jogador toca no tabuleiro,
/// vê a área que será atingida e confirma ou cancela.
///
/// O tabuleiro desenha a prévia de [reach] (alcance) e [area] (o que será
/// atingido) e manda os toques para [pick]. Casas usam o índice do próprio
/// jogo.
class ItemAim extends ChangeNotifier {
  ItemAim(this.itemId, this._areaOf, this._reachOf);

  final String itemId;
  final Set<int> Function(int cell) _areaOf;
  final Set<int> Function(int cell) _reachOf;

  int? cell;
  Set<int> area = const {};
  Set<int> reach = const {};

  /// Se dá para confirmar (a área atinge alguma coisa).
  bool get ready => cell != null && area.isNotEmpty;

  void pick(int c) {
    cell = c;
    area = _areaOf(c);
    reach = _reachOf(c);
    notifyListeners();
  }
}

/// Cor da prévia: alcance claro, alvo forte.
Color aimColor(ColorScheme s) => s.error;
