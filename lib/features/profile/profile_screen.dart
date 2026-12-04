import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../common.dart';
import '../onboarding/nickname_screen.dart';
import '../settings/settings_screen.dart';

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
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([services.identity, services.progress]),
        builder: (context, _) {
          final p = services.identity.profile;
          final s = services.progress.stats;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    child: Text(
                      (p.nickname ?? '?').characters.first.toUpperCase(),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.nickname ?? '—', style: theme.textTheme.headlineSmall),
                        // Só o começo do ID: o suficiente para suporte, sem expor tudo.
                        Text('${l.profilePlayerId}: ${p.id.substring(0, 8)}',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.nicknameChange,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const NicknameScreen())),
                  ),
                ],
              ),
              if (!p.nicknameConfirmedOnline) ...[
                const SizedBox(height: 16),
                InfoBanner(text: l.profileNicknameLocalNote, icon: Icons.phone_android),
              ],
              const SizedBox(height: 24),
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
                  _Stat(label: l.statPlayTime,
                      value: l.durationMinutes(s.totalPlayTime.inMinutes)),
                  _Stat(label: l.statBestEndless, value: '${s.bestEndlessScore}'),
                ],
              ),
              const SizedBox(height: 24),
              Text(l.achievementsTitle, style: theme.textTheme.titleMedium),
              EmptyState(icon: Icons.military_tech_outlined, text: l.achievementsEmpty),
            ],
          );
        },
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
            Text(label, style: theme.textTheme.bodySmall,
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
