import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';

/// Preço de cada item especial em diamantes.
const itemPrice = 15;

/// Preço de uma dica em diamantes (fora das dicas grátis do diário).
const hintPrice = 10;

/// Diamantes ganhos por um anúncio assistido na loja.
const adDiamonds = 5;

/// Reviver (regra do Gabriel, 13/12): o 1º de cada partida sai por um
/// anúncio; os seguintes custam diamantes, dobrando a cada uso:
/// 1, 2, 4, 8, 16… sem limite de revivers (docs/economia.md).
int reviveCost(int revivesUsed) => 1 << (revivesUsed - 1).clamp(0, 30);

/// O reviver [revivesUsed]+1 desta partida sai por anúncio?
bool reviveByAd(int revivesUsed) => revivesUsed == 0;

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
    'upgrade' => l.itemUpgrade,
    'line' => l.itemLine,
    'reshuffle' => l.itemReshuffle,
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
    'upgrade' => l.itemUpgradeDesc,
    'line' => l.itemLineDesc,
    'reshuffle' => l.itemReshuffleDesc,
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

/// Itens novos (MEL-003): Evoluir sobe uma peça de nível; Raio limpa a linha
/// e a coluna escolhidas; Embaralhar troca as peças de lugar.
const itemUpgrade = GameItem('upgrade', Icons.keyboard_double_arrow_up_rounded);
const itemLine = GameItem('line', Icons.bolt_rounded);
const itemReshuffle = GameItem('reshuffle', Icons.shuffle_on_outlined);

const allItems = [
  itemReveal,
  itemUndo,
  itemHammer,
  itemShuffle,
  itemBomb,
  itemPick,
  itemMix,
  itemUpgrade,
  itemLine,
  itemReshuffle,
];
