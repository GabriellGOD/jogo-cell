import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../services/wallet_service.dart';
import '../storage/key_value_store.dart';

/// Diamantes que todo jogador novo ganha para experimentar os itens.
const welcomeDiamonds = 30;

class LocalWalletService extends ChangeNotifier implements WalletService {
  LocalWalletService._(this._store, this._diamonds, this._items, this._ledger);

  static const _key = 'wallet.v1';

  /// Linhas guardadas no extrato local (as mais antigas saem).
  static const maxLedger = 1000;

  final KeyValueStore _store;
  int _diamonds;
  final Map<String, int> _items;
  final List<WalletEntry> _ledger;

  static LocalWalletService load(KeyValueStore store, {DateTime Function()? clock}) {
    final j = store.getJson(_key);
    if (j is! Map<String, Object?>) {
      return LocalWalletService._(store, welcomeDiamonds, {}, [
        WalletEntry(
          at: (clock ?? DateTime.now)(),
          reason: 'welcome',
          diamonds: welcomeDiamonds,
        ),
      ]);
    }
    return LocalWalletService._(
      store,
      (j['d'] as int?) ?? 0,
      {
        if (j['i'] case final Map<String, Object?> m)
          for (final e in m.entries)
            if (e.value is int) e.key: e.value as int,
      },
      [
        if (j['l'] case final List<Object?> l)
          for (final e in l) ?WalletEntry.fromJson(e),
      ],
    );
  }

  Future<void> _save(WalletEntry entry) async {
    _ledger.add(entry);
    if (_ledger.length > maxLedger) _ledger.removeRange(0, _ledger.length - maxLedger);
    await _store.setJson(_key, {
      'd': _diamonds,
      'i': _items,
      'l': [for (final e in _ledger) e.toJson()],
    });
    notifyListeners();
  }

  @override
  List<WalletEntry> get ledger => List.unmodifiable(_ledger);

  @override
  int get diamonds => _diamonds;
  @override
  int items(String itemId) => _items[itemId] ?? 0;

  @override
  Future<void> addDiamonds(int amount, {required String reason}) {
    _diamonds += amount;
    return _save(WalletEntry(at: DateTime.now(), reason: reason, diamonds: amount));
  }

  @override
  Future<bool> spendDiamonds(int amount, {required String reason}) async {
    if (_diamonds < amount) return false;
    _diamonds -= amount;
    await _save(WalletEntry(at: DateTime.now(), reason: reason, diamonds: -amount));
    return true;
  }

  @override
  Future<void> addItem(String itemId, {int amount = 1, required String reason}) {
    _items[itemId] = items(itemId) + amount;
    return _save(WalletEntry(at: DateTime.now(), reason: reason, item: itemId, items: amount));
  }

  @override
  Future<bool> useItem(String itemId) async {
    final n = items(itemId);
    if (n <= 0) return false;
    _items[itemId] = n - 1;
    await _save(WalletEntry(at: DateTime.now(), reason: 'use', item: itemId, items: -1));
    return true;
  }
}

/// Anúncio de teste: uma tela com contagem regressiva no lugar do anúncio
/// real. Troque por um SDK (ex.: AdMob) implementando [AdService].
class SimulatedAdService implements AdService {
  const SimulatedAdService({this.seconds = 3});

  final int seconds;

  @override
  bool get isSimulated => true;

  @override
  Future<bool> showRewarded(BuildContext context) async {
    if (seconds <= 0) return true;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _FakeAd(seconds: seconds),
    );
    return ok ?? false;
  }
}

class _FakeAd extends StatefulWidget {
  const _FakeAd({required this.seconds});
  final int seconds;

  @override
  State<_FakeAd> createState() => _FakeAdState();
}

class _FakeAdState extends State<_FakeAd> {
  late int _left = widget.seconds;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= 1) _t?.cancel();
      setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      icon: const Icon(Icons.smart_display_outlined, size: 40),
      title: Text(l.adTestTitle),
      content: Text(l.adTestBody, textAlign: TextAlign.center),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          onPressed: _left > 0 ? null : () => Navigator.pop(context, true),
          child: Text(_left > 0 ? '$_left' : l.adCollect),
        ),
      ],
    );
  }
}

/// Loja de teste: confirma e entrega os diamantes sem cobrar nada.
class SimulatedStoreService implements StoreService {
  const SimulatedStoreService(this.wallet);

  final WalletService wallet;

  @override
  bool get isSimulated => true;

  @override
  List<DiamondPack> get packs => const [
    DiamondPack('d100', 100, 'R\$ 4,90'),
    DiamondPack('d550', 550, 'R\$ 19,90'),
    DiamondPack('d1200', 1200, 'R\$ 39,90'),
  ];

  @override
  Future<bool> buy(BuildContext context, DiamondPack pack) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.storeTestTitle),
        content: Text(l.storeTestBody(pack.diamonds)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.storeTestConfirm)),
        ],
      ),
    );
    if (ok != true) return false;
    await wallet.addDiamonds(pack.diamonds, reason: 'purchase:${pack.id}');
    return true;
  }
}
