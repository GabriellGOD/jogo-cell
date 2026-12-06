import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';

/// Preço de cada item especial em diamantes.
const itemPrice = 15;

/// Preço de uma dica em diamantes (fora das dicas grátis do diário).
const hintPrice = 10;

/// Diamantes ganhos por um anúncio assistido na loja.
const adDiamonds = 5;

/// Preço do reviver em diamantes: dobra a cada uso na mesma partida.
/// O primeiro reviver de cada partida sai por um anúncio.
int reviveCost(int revivesUsed) => 20 * (1 << (revivesUsed - 1).clamp(0, 4));

/// Item especial usado dentro de uma partida.
class GameItem {
  const GameItem(this.id, this.icon);
  final String id;
  final IconData icon;

  String label(AppLocalizations l) => switch (id) {
    'reveal' => l.itemReveal,
    'undo' => l.itemUndo,
    'hammer' => l.itemHammer,
    'shuffle' => l.itemShuffle,
    'bomb' => l.itemBomb,
    'pick' => l.itemPick,
    'mix' => l.itemMix,
    _ => id,
  };

  String description(AppLocalizations l) => switch (id) {
    'reveal' => l.itemRevealDesc,
    'undo' => l.itemUndoDesc,
    'hammer' => l.itemHammerDesc,
    'shuffle' => l.itemShuffleDesc,
    'bomb' => l.itemBombDesc,
    'pick' => l.itemPickDesc,
    'mix' => l.itemMixDesc,
    _ => '',
  };
}

const itemReveal = GameItem('reveal', Icons.lightbulb_outline_rounded);
const itemUndo = GameItem('undo', Icons.undo_rounded);
const itemHammer = GameItem('hammer', Icons.gavel_rounded);
const itemShuffle = GameItem('shuffle', Icons.shuffle_rounded);
const itemBomb = GameItem('bomb', Icons.flare_rounded);

const itemPick = GameItem('pick', Icons.back_hand_outlined);
const itemMix = GameItem('mix', Icons.autorenew_rounded);

const allItems = [itemReveal, itemUndo, itemHammer, itemShuffle, itemBomb, itemPick, itemMix];
