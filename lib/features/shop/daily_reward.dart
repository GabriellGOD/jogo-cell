import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/wallet_service.dart';

/// Diamantes por completar o desafio diário de cada jogo: 3 no primeiro
/// dia, +1 por dia seguido naquele jogo, até 6 (veja docs/economia.md).
/// Um prêmio por jogo por dia
/// (o extrato guarda "daily:jogo:AAAA-MM-DD").
const dailyRewardBase = 3;
const dailyRewardStep = 1;
const dailyRewardMax = 6;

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

/// Faixa do prêmio do dia na tela de resultado.
class DailyRewardBanner extends StatelessWidget {
  const DailyRewardBanner({super.key, required this.reward});

  final ({int diamonds, int streak}) reward;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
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
          ],
        ),
      ),
    );
  }
}
