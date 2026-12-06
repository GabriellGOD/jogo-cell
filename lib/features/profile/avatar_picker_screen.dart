import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../shop/wallet_chip.dart';
import 'player_avatar.dart';
import 'reward_texts.dart';

/// Escolha do ícone de perfil: grátis, da loja (diamantes) ou de conquistas.
class AvatarPickerScreen extends StatefulWidget {
  const AvatarPickerScreen({super.key});

  @override
  State<AvatarPickerScreen> createState() => _AvatarPickerScreenState();
}

class _AvatarPickerScreenState extends State<AvatarPickerScreen> {
  AvatarGroup? _group;

  Future<void> _open(AvatarDef a) async {
    final l = context.l10n;
    final s = ServicesScope.read(context);
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (c) => ListenableBuilder(
        listenable: Listenable.merge([s.rewards, s.wallet]),
        builder: (c, _) {
          final owned = s.rewards.ownsAvatar(a.id);
          final inUse = s.rewards.avatarId == a.id;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlayerAvatar(avatar: a, size: 112),
                  const SizedBox(height: 12),
                  Text(avatarGroupLabel(l, a.group), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 20),
                  if (inUse)
                    FilledButton.tonalIcon(
                      onPressed: null,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l.avatarInUse),
                    )
                  else if (owned)
                    FilledButton(
                      onPressed: () async {
                        await s.rewards.selectAvatar(a.id);
                        if (c.mounted) Navigator.pop(c);
                      },
                      child: Text(l.avatarUse),
                    )
                  else if (a.source == AvatarSource.shop)
                    FilledButton.icon(
                      onPressed: s.wallet.diamonds >= a.price
                          ? () async {
                              if (await s.rewards.buyAvatar(a)) await s.rewards.selectAvatar(a.id);
                              if (c.mounted) Navigator.pop(c);
                            }
                          : null,
                      icon: const Icon(Icons.diamond_rounded),
                      label: Text(l.buyForDiamonds(a.price, s.wallet.diamonds)),
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.military_tech_rounded),
                        const SizedBox(width: 8),
                        Flexible(child: Text(l.avatarByAchievement)),
                      ],
                    ),
                  TextButton(onPressed: () => Navigator.pop(c), child: Text(l.back)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = ServicesScope.of(context);
    final theme = Theme.of(context);
    final list = [
      for (final a in avatarCatalog)
        if (_group == null || a.group == _group) a,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.avatarChoose), actions: const [WalletChip()]),
      body: ListenableBuilder(
        listenable: Listenable.merge([s.rewards, s.wallet]),
        builder: (context, _) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  l.avatarOwnedCount(s.rewards.ownedAvatarCount, avatarCatalog.length),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    for (final g in [null, ...AvatarGroup.values])
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(g == null ? l.avatarFilterAll : avatarGroupLabel(l, g)),
                          selected: _group == g,
                          onSelected: (_) => setState(() => _group = g),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 84,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.95,
                ),
                itemCount: list.length,
                itemBuilder: (context, i) => _AvatarCell(
                  avatar: list[i],
                  owned: s.rewards.ownsAvatar(list[i].id),
                  inUse: s.rewards.avatarId == list[i].id,
                  onTap: () => _open(list[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarCell extends StatelessWidget {
  const _AvatarCell({
    required this.avatar,
    required this.owned,
    required this.inUse,
    required this.onTap,
  });

  final AvatarDef avatar;
  final bool owned;
  final bool inUse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget foot = inUse
        ? Icon(Icons.check_circle_rounded, size: 16, color: theme.colorScheme.primary)
        : owned
        ? const SizedBox(height: 16)
        : avatar.source == AvatarSource.shop
        ? Text('💎 ${avatar.price}', style: theme.textTheme.labelSmall)
        : Icon(Icons.lock_rounded, size: 14, color: theme.colorScheme.outline);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: owned ? 1 : 0.55,
            child: PlayerAvatar(
              avatar: avatar,
              size: 60,
              ring: inUse ? theme.colorScheme.primary : null,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(height: 18, child: Center(child: foot)),
        ],
      ),
    );
  }
}
