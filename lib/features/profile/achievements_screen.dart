import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/scoring/race_time.dart';
import '../../core/services/services.dart';
import '../shop/wallet_chip.dart';
import 'reward_texts.dart';

/// Lista de conquistas: gerais (com as secretas) e por jogo.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static Future<void> claimWithFeedback(BuildContext context, String id) async {
    final s = ServicesScope.read(context);
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final r = await s.rewards.claim(id);
    if (r == null || !context.mounted) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${l.rewardGot} ${[...rewardLines(context, r), if (achievementById(id) case final a?) l.xpGained(achievementXp(a))].join(' · ')}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = ServicesScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.achievementsTitle), actions: const [WalletChip()]),
      body: ListenableBuilder(
        listenable: Listenable.merge([s.rewards, s.progress]),
        builder: (context, _) {
          final ctx = s.rewards.context;
          final done = allAchievements.where((a) => s.rewards.isUnlocked(a.id)).length;
          final claimable = s.rewards.claimable;
          final groups = <String?, List<Achievement>>{};
          for (final a in allAchievements) {
            groups.putIfAbsent(a.gameId, () => []).add(a);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.achSummary(done, allAchievements.length),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (claimable > 0)
                    FilledButton.icon(
                      onPressed: () async {
                        for (final a in allAchievements) {
                          if (s.rewards.isUnlocked(a.id) && !s.rewards.isClaimed(a.id)) {
                            await s.rewards.claim(a.id);
                          }
                        }
                      },
                      icon: const Icon(Icons.redeem_rounded),
                      label: Text(l.achClaimAll(claimable)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: done / allAchievements.length, minHeight: 6),
              ),
              for (final e in groups.entries) ...[
                const SizedBox(height: 20),
                Text(
                  e.key == null ? l.achGeneral : gameNameOf(context, e.key!),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final a in e.value) AchievementTile(achievement: a, ctx: ctx),
              ],
            ],
          );
        },
      ),
    );
  }
}

class AchievementTile extends StatelessWidget {
  const AchievementTile({super.key, required this.achievement, required this.ctx});

  final Achievement achievement;
  final AchContext ctx;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = ServicesScope.of(context);
    final theme = Theme.of(context);
    final a = achievement;
    final unlocked = s.rewards.isUnlocked(a.id);
    final claimed = s.rewards.isClaimed(a.id);
    final hidden = a.secret && !unlocked;
    final color = tierColor(a.tier);
    final progress = ctx.progress(a);
    final target = ctx.targetOf(a);
    final String count;
    if (a.lowerIsBetter) {
      count = progress == 0 ? '—' : formatRaceMs(progress);
    } else if (a.secret || target <= 1) {
      count = '';
    } else {
      count =
          '${groupedNumber(context, progress.clamp(0, target))} / ${groupedNumber(context, target)}';
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: unlocked ? color : color.withValues(alpha: 0.18),
              child: Icon(
                hidden ? Icons.help_outline_rounded : Icons.military_tech_rounded,
                color: unlocked ? Colors.white : color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hidden ? l.achSecretName : achievementText(context, a, target),
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (hidden)
                    Text(l.achSecretHint, style: theme.textTheme.bodySmall)
                  else
                    Text(
                      [tierLabel(l, a.tier), ...rewardLines(context, a.reward)].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                  if (!unlocked && !hidden) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: ctx.fraction(a),
                              minHeight: 5,
                              color: color,
                              backgroundColor: color.withValues(alpha: 0.15),
                            ),
                          ),
                        ),
                        if (count.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(count, style: theme.textTheme.labelSmall),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (unlocked && !claimed) ...[
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => AchievementsScreen.claimWithFeedback(context, a.id),
                child: Text(l.achClaim),
              ),
            ] else if (claimed)
              Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
