import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../../core/time/game_day.dart';
import '../common.dart';
import '../../core/rewards/economy.dart';
import '../profile/avatar_picker_screen.dart';
import '../profile/player_avatar.dart';
import 'items.dart';

/// Loja: diamantes (compra ou anúncio) e itens especiais.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = ServicesScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.shopTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([s.wallet, s.rewards]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.diamond_outlined, size: 36, color: theme.colorScheme.tertiary),
                const SizedBox(width: 8),
                Text('${s.wallet.diamonds}', style: theme.textTheme.displaySmall),
              ],
            ),
            const SizedBox(height: 16),
            if (s.store.isSimulated) ...[
              InfoBanner(text: l.storeTestBanner, icon: Icons.science_outlined),
              const SizedBox(height: 16),
            ],
            Text(l.shopDiamonds, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Builder(
              builder: (context) {
                final left = adsLeftToday(s.wallet, DateTime.now());
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.smart_display_outlined),
                    title: Text(l.shopWatchAd(adDiamonds)),
                    subtitle: Text(left > 0 ? l.shopAdLimit(left) : l.shopAdLimitReached),
                    trailing: const Icon(Icons.play_arrow_rounded),
                    enabled: left > 0,
                    onTap: () async {
                      if (await s.ads.showRewarded(context)) {
                        await s.wallet.addDiamonds(adDiamonds, reason: 'ad');
                      }
                    },
                  ),
                );
              },
            ),
            for (final p in s.store.packs) ...[
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(Icons.diamond_rounded, color: theme.colorScheme.tertiary),
                  title: Text(l.diamondsCount(p.diamonds)),
                  trailing: FilledButton.tonal(
                    onPressed: () => s.store.buy(context, p),
                    child: Text(p.price),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(l.shopAvatars, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: PlayerAvatar(avatar: avatarById(s.rewards.avatarId), size: 40),
                title: Text(l.shopAvatars),
                subtitle: Text(l.shopAvatarsDesc(avatarCatalog.length)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => const AvatarPickerScreen())),
              ),
            ),
            const SizedBox(height: 24),
            Text(l.shopItems, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final item in allItems) ...[
              Card(
                child: ListTile(
                  leading: Badge(label: Text('${s.wallet.items(item.id)}'), child: Icon(item.icon)),
                  title: Text(item.label(l)),
                  subtitle: Text(item.description(l)),
                  trailing: OutlinedButton.icon(
                    onPressed: s.wallet.diamonds >= itemPrice
                        ? () async {
                            if (await s.wallet.spendDiamonds(itemPrice, reason: 'buy-item')) {
                              await s.wallet.addItem(item.id, reason: 'buy');
                            }
                          }
                        : null,
                    icon: const Icon(Icons.diamond_outlined, size: 16),
                    label: Text('$itemPrice'),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

/// Anúncios com prêmio que ainda dá para ver hoje na loja.
int adsLeftToday(WalletService wallet, DateTime now) {
  final today = dayKey(gameClock(now));
  final seen = wallet.ledger
      .where((e) => e.reason == 'ad' && dayKey(gameClock(e.at)) == today)
      .length;
  return (adsPerDay - seen).clamp(0, adsPerDay);
}

/// Pergunta como conseguir mais um [item] quando acabou: anúncio ou
/// diamantes. Retorna `true` se o jogador ganhou o item.
Future<bool> acquireItem(BuildContext context, GameItem item) async {
  final l = context.l10n;
  final s = ServicesScope.read(context);
  final choice = await showModalBottomSheet<String>(
    context: context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(item.icon, size: 32),
                const SizedBox(width: 12),
                Expanded(child: Text(item.label(l), style: Theme.of(c).textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: 8),
            Text(item.description(l)),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.pop(c, 'ad'),
              icon: const Icon(Icons.smart_display_outlined),
              label: Text(l.getWithAd),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: s.wallet.diamonds >= itemPrice ? () => Navigator.pop(c, 'buy') : null,
              icon: const Icon(Icons.diamond_outlined),
              label: Text(l.buyForDiamonds(itemPrice, s.wallet.diamonds)),
            ),
            TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted) return false;
  if (choice == 'ad') {
    if (!await s.ads.showRewarded(context)) return false;
    await s.wallet.addItem(item.id, reason: 'ad');
    return true;
  }
  if (choice == 'buy' && await s.wallet.spendDiamonds(itemPrice, reason: 'buy-item')) {
    await s.wallet.addItem(item.id, reason: 'buy');
    return true;
  }
  return false;
}

/// Como o jogador pagou o reviver (vai para os boosts: `revive:ad` ou
/// `revive:diamonds`).
enum RevivePay { ad, diamonds }

/// Oferece continuar a partida: o 1º reviver sai por um anúncio, os
/// seguintes por diamantes ([reviveCost]: 1, 2, 4, 8…). Retorna como foi
/// pago, ou `null` se não reviveu.
Future<RevivePay?> offerRevive(
  BuildContext context, {
  required int revivesUsed,
  required String title,
}) async {
  final l = context.l10n;
  final s = ServicesScope.read(context);
  final byAd = reviveByAd(revivesUsed);
  final cost = reviveCost(revivesUsed);
  final choice = await showModalBottomSheet<String>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, textAlign: TextAlign.center, style: Theme.of(c).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l.reviveQuestion, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (byAd)
              FilledButton.icon(
                onPressed: () => Navigator.pop(c, 'ad'),
                icon: const Icon(Icons.smart_display_outlined),
                label: Text(l.reviveWithAd),
              )
            else
              FilledButton.icon(
                onPressed: s.wallet.diamonds >= cost ? () => Navigator.pop(c, 'buy') : null,
                icon: const Icon(Icons.diamond_outlined),
                label: Text(l.buyForDiamonds(cost, s.wallet.diamonds)),
              ),
            TextButton(onPressed: () => Navigator.pop(c, 'no'), child: Text(l.reviveNo)),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted) return null;
  if (choice == 'ad') return await s.ads.showRewarded(context) ? RevivePay.ad : null;
  if (choice == 'buy') {
    return await s.wallet.spendDiamonds(cost, reason: 'revive') ? RevivePay.diamonds : null;
  }
  return null;
}

/// Como a próxima dica será paga: grátis, anúncio ou diamantes.
enum HintPay { free, ad, diamonds }

/// No desafio diário a 1ª dica é grátis e a 2ª sai por anúncio; fora
/// dele (e depois disso) cada dica custa [hintPrice] diamantes.
HintPay hintPayFor({required bool daily, required int used}) => daily && used == 0
    ? HintPay.free
    : daily && used == 1
    ? HintPay.ad
    : HintPay.diamonds;

/// Pede (e cobra) uma dica. Retorna como ela foi paga, ou `null` se o
/// jogador desistiu ou não pôde pagar.
Future<HintPay?> payHint(BuildContext context, {required bool daily, required int used}) async {
  final l = context.l10n;
  final s = ServicesScope.read(context);
  final pay = hintPayFor(daily: daily, used: used);
  if (pay == HintPay.free) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.hintFreeUsed)));
    return pay;
  }
  final ok = await showModalBottomSheet<bool>(
    context: context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.tips_and_updates_outlined, size: 32),
                const SizedBox(width: 12),
                Expanded(child: Text(l.hintTitle, style: Theme.of(c).textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: 8),
            Text(l.hintDesc),
            if (daily) ...[
              const SizedBox(height: 4),
              Text(l.hintDailyNote, style: Theme.of(c).textTheme.bodySmall),
            ],
            const SizedBox(height: 20),
            if (pay == HintPay.ad)
              FilledButton.icon(
                onPressed: () => Navigator.pop(c, true),
                icon: const Icon(Icons.smart_display_outlined),
                label: Text(l.hintWatchAd),
              )
            else
              FilledButton.icon(
                onPressed: s.wallet.diamonds >= hintPrice ? () => Navigator.pop(c, true) : null,
                icon: const Icon(Icons.diamond_outlined),
                label: Text(l.buyForDiamonds(hintPrice, s.wallet.diamonds)),
              ),
            TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          ],
        ),
      ),
    ),
  );
  if (ok != true || !context.mounted) return null;
  if (pay == HintPay.ad) return await s.ads.showRewarded(context) ? pay : null;
  return await s.wallet.spendDiamonds(hintPrice, reason: 'hint') ? pay : null;
}

/// Botão "Dica" da partida, com o preço da próxima dica.
class HintButton extends StatelessWidget {
  const HintButton({super.key, required this.daily, required this.used, required this.onPressed});

  final bool daily;
  final int used;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final price = switch (hintPayFor(daily: daily, used: used)) {
      HintPay.free => l.hintFree,
      HintPay.ad => l.hintAdShort,
      HintPay.diamonds => '$hintPrice 💎',
    };
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.tips_and_updates_outlined),
      label: Text('${l.hintButton} · $price', maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
