import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../common.dart';
import '../onboarding/nickname_screen.dart';
import '../progression/rank_badge.dart';
import '../settings/settings_screen.dart';
import 'achievements_screen.dart';
import 'avatar_picker_screen.dart';
import 'player_avatar.dart';
import 'reward_texts.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final services = ServicesScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.profileTitle),
        actions: [
          IconButton(
            tooltip: l.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([services.identity, services.progress, services.rewards]),
        builder: (context, _) {
          final p = services.identity.profile;
          final s = services.progress.stats;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  Tooltip(
                    message: l.avatarChoose,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: (_) => const AvatarPickerScreen())),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          PlayerAvatar(avatar: avatarById(services.rewards.avatarId), size: 72),
                          PositionedDirectional(
                            end: -2,
                            bottom: -2,
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: theme.colorScheme.primary,
                              child: Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.nickname ?? '—', style: theme.textTheme.headlineSmall),
                        InkWell(
                          onTap: () => _chooseTitle(context),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    services.rewards.titleId == null
                                        ? l.titleChoose
                                        : titleText(context, services.rewards.titleId!),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_drop_down_rounded,
                                  color: theme.colorScheme.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Só o começo do ID: o suficiente para suporte, sem expor tudo.
                        Text(
                          '${l.profilePlayerId}: ${p.id.substring(0, 8)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.nicknameChange,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute<void>(builder: (_) => const NicknameScreen())),
                  ),
                ],
              ),
              if (!p.nicknameConfirmedOnline) ...[
                const SizedBox(height: 16),
                InfoBanner(text: l.profileNicknameLocalNote, icon: Icons.phone_android),
              ],
              const SizedBox(height: 16),
              const LevelCard(),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.8,
                children: [
                  _Stat(label: l.statGamesPlayed, value: '${s.gamesPlayed}'),
                  _Stat(label: l.statLevelsCompleted, value: '${s.levelsCompleted}'),
                  _Stat(label: l.statPlayTime, value: l.durationMinutes(s.totalPlayTime.inMinutes)),
                  _Stat(label: l.statBestEndless, value: '${s.bestEndlessScore}'),
                ],
              ),
              const SizedBox(height: 24),
              _AchievementsCard(services: services),
            ],
          );
        },
      ),
    );
  }
}

Future<void> _chooseTitle(BuildContext context) async {
  final l = context.l10n;
  final rewards = ServicesScope.read(context).rewards;
  final titles = rewards.titles.toList()..sort();
  await showModalBottomSheet<void>(
    context: context,
    builder: (c) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          ListTile(title: Text(l.titleChoose, style: Theme.of(c).textTheme.titleLarge)),
          if (titles.isEmpty)
            ListTile(leading: const Icon(Icons.lock_outline_rounded), title: Text(l.titlesEmpty))
          else ...[
            for (final id in [null, ...titles])
              ListTile(
                leading: Icon(
                  rewards.titleId == id
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                ),
                title: Text(id == null ? l.titleNone : titleText(context, id)),
                onTap: () async {
                  await rewards.selectTitle(id);
                  if (c.mounted) Navigator.pop(c);
                },
              ),
          ],
        ],
      ),
    ),
  );
}

/// Resumo das conquistas no perfil; abre a lista completa.
class _AchievementsCard extends StatelessWidget {
  const _AchievementsCard({required this.services});

  final Services services;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final rewards = services.rewards;
    final done = allAchievements.where((a) => rewards.isUnlocked(a.id)).length;
    final claimable = rewards.claimable;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const AchievementsScreen())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Badge(
                isLabelVisible: claimable > 0,
                label: Text('$claimable'),
                child: Icon(
                  Icons.military_tech_rounded,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.achievementsTitle, style: theme.textTheme.titleMedium),
                    Text(
                      l.achSummary(done, allAchievements.length),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (claimable > 0)
                      Text(
                        l.achToClaim(claimable),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: done / allAchievements.length,
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: theme.textTheme.titleLarge),
            Text(
              label,
              style: theme.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
