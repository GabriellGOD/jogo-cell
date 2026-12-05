import 'package:material_ui/material_ui.dart';

/// Diamantes e itens especiais do jogador.
///
/// Hoje tudo fica no aparelho. Quando houver loja e servidor, a carteira
/// passa a ser validada lá; as telas não mudam.
abstract interface class WalletService implements Listenable {
  int get diamonds;

  /// Quantos itens [itemId] o jogador tem.
  int items(String itemId);

  Future<void> addDiamonds(int amount, {required String reason});

  /// Gasta diamantes; `false` se não houver o bastante.
  Future<bool> spendDiamonds(int amount, {required String reason});

  Future<void> addItem(String itemId, {int amount = 1, required String reason});

  /// Usa um item; `false` se não houver.
  Future<bool> useItem(String itemId);

  /// Extrato de tudo que entrou e saiu, do mais antigo ao mais novo.
  /// Um servidor futuro confere com ele se o jogador tinha diamantes e
  /// itens para o que usou (detecção de trapaça).
  List<WalletEntry> get ledger;
}

/// Uma linha do extrato da carteira.
class WalletEntry {
  const WalletEntry({
    required this.at,
    required this.reason,
    this.diamonds = 0,
    this.item,
    this.items = 0,
  });

  final DateTime at;

  /// Origem: `welcome`, `ad`, `purchase:pacote`, `buy-item`, `revive`, `use`…
  final String reason;
  final int diamonds;
  final String? item;
  final int items;

  Map<String, Object?> toJson() => {
    't': at.toUtc().toIso8601String(),
    'r': reason,
    if (diamonds != 0) 'd': diamonds,
    if (item != null) 'i': item,
    if (items != 0) 'n': items,
  };

  static WalletEntry? fromJson(Object? j) {
    if (j is! Map<String, Object?>) return null;
    final t = DateTime.tryParse(j['t'] as String? ?? '');
    if (t == null) return null;
    return WalletEntry(
      at: t,
      reason: j['r'] as String? ?? '',
      diamonds: j['d'] as int? ?? 0,
      item: j['i'] as String?,
      items: j['n'] as int? ?? 0,
    );
  }
}

/// Anúncios com recompensa (o jogador escolhe assistir).
abstract interface class AdService {
  /// `true` enquanto não há SDK de anúncios (mostra um anúncio de teste).
  bool get isSimulated;

  /// Mostra um anúncio e retorna `true` se o jogador assistiu até o fim.
  Future<bool> showRewarded(BuildContext context);
}

/// Pacote de diamantes à venda.
class DiamondPack {
  const DiamondPack(this.id, this.diamonds, this.price);
  final String id;
  final int diamonds;

  /// Preço mostrado (texto da loja; aqui um valor de referência).
  final String price;
}

/// Compras dentro do app.
abstract interface class StoreService {
  /// `true` enquanto a loja real não está ligada (compras de teste).
  bool get isSimulated;
  List<DiamondPack> get packs;
  Future<bool> buy(BuildContext context, DiamondPack pack);
}
