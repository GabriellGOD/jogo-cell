import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';

/// Diamantes por completar o desafio diário de cada jogo: 2 no primeiro
/// dia, +1 por dia seguido naquele jogo, até 4 (veja docs/economia.md).
/// Um prêmio por jogo por dia
/// (o extrato guarda "daily:jogo:AAAA-MM-DD"). Dá para dobrar o prêmio
/// vendo um anúncio ("daily-ad:jogo:AAAA-MM-DD").
const dailyRewardBase = 2;
const dailyRewardStep = 1;
const dailyRewardMax = 4;

String _key(String gameId, DateTime day) {
  final d = day.toUtc();
  return 'daily:$gameId:${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Dias seguidos com prêmio neste jogo até [day] (sem contar [day]).
int _streakBefore(WalletService wallet, String gameId, DateTime day) {
  final claimed = {for (final e in wallet.ledger) e.reason};
  var n = 0;
  var d = day.toUtc().subtract(const Duration(days: 1));
  while (claimed.contains(_key(gameId, d))) {
    n++;
    d = d.subtract(const Duration(days: 1));
  }
  return n;
}

bool dailyRewardClaimed(WalletService wallet, String gameId, DateTime day) =>
    wallet.ledger.any((e) => e.reason == _key(gameId, day));

/// Quanto o desafio de [day] deste jogo vale (mesmo se já foi pego).
int dailyRewardAmount(WalletService wallet, String gameId, DateTime day) =>
    min(dailyRewardMax, dailyRewardBase + dailyRewardStep * _streakBefore(wallet, gameId, day));

/// Dá o prêmio do dia deste jogo, uma vez só. Retorna (diamantes, dias
/// seguidos), ou `null` se já tinha sido pego.
Future<({int diamonds, int streak})?> claimDailyReward(
  WalletService wallet,
  String gameId,
  DateTime day,
) async {
  if (dailyRewardClaimed(wallet, gameId, day)) return null;
  final streak = _streakBefore(wallet, gameId, day) + 1;
  final amount = dailyRewardAmount(wallet, gameId, day);
  await wallet.addDiamonds(amount, reason: _key(gameId, day));
  return (diamonds: amount, streak: streak);
}

bool dailyRewardDoubled(WalletService wallet, String gameId, DateTime day) =>
    wallet.ledger.any((e) => e.reason == 'daily-ad:${_key(gameId, day).substring(6)}');

/// Dobra o prêmio do dia deste jogo (o jogador viu um anúncio). Uma vez só;
/// retorna `false` se já tinha dobrado ou se o prêmio não foi pego.
Future<bool> doubleDailyReward(WalletService wallet, String gameId, DateTime day) async {
  if (!dailyRewardClaimed(wallet, gameId, day) || dailyRewardDoubled(wallet, gameId, day)) {
    return false;
  }
  final got = wallet.ledger.lastWhere((e) => e.reason == _key(gameId, day)).diamonds;
  await wallet.addDiamonds(got, reason: 'daily-ad:${_key(gameId, day).substring(6)}');
  return true;
}

/// Faixa do prêmio do dia na tela de resultado, com "Dobrar com anúncio".
class DailyRewardBanner extends StatefulWidget {
  const DailyRewardBanner({
    super.key,
    required this.reward,
    required this.gameId,
    required this.day,
  });

  final ({int diamonds, int streak}) reward;
  final String gameId;
  final DateTime day;

  @override
  State<DailyRewardBanner> createState() => _DailyRewardBannerState();
}

class _DailyRewardBannerState extends State<DailyRewardBanner> {
  bool _busy = false;

  Future<void> _double() async {
    final s = ServicesScope.read(context);
    setState(() => _busy = true);
    if (await s.ads.showRewarded(context)) {
      await doubleDailyReward(s.wallet, widget.gameId, widget.day);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final reward = widget.reward;
    final wallet = ServicesScope.of(context).wallet;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              l.dailyReward(reward.diamonds),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
            if (reward.streak > 1)
              Text(
                l.dailyStreak(reward.streak),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onTertiaryContainer,
                ),
              ),
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: wallet,
              builder: (context, _) => dailyRewardDoubled(wallet, widget.gameId, widget.day)
                  ? Text(
                      l.dailyDoubled,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    )
                  : FilledButton.tonalIcon(
                      onPressed: _busy ? null : _double,
                      icon: const Icon(Icons.smart_display_outlined),
                      label: Text(l.dailyDoubleAd(reward.diamonds)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
