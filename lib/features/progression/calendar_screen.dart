import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/rewards/economy.dart';
import '../../core/services/services.dart';
import '../../core/time/game_day.dart';
import '../shop/wallet_chip.dart';
import 'chest.dart';
import 'progression_texts.dart';
import 'rank_badge.dart';

/// Ícone de calendário (com marca quando há prêmio esperando).
class CalendarButton extends StatelessWidget {
  const CalendarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = ServicesScope.of(context).progression;
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) {
        final n = p.pending;
        return IconButton(
          tooltip: l.calendarTooltip,
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const CalendarScreen())),
          icon: Badge(
            isLabelVisible: n > 0,
            label: Text('$n'),
            child: const Icon(Icons.calendar_month_outlined),
          ),
        );
      },
    );
  }
}

/// Calendário de presença (com baús) e desafios do dia e do mês.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _busy = false;

  /// Pega um prêmio (confere a data pela internet) e mostra o resultado.
  Future<void> _claim(
    Future<ClaimResult> Function() action, {
    bool chest = false,
    bool big = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(context.l10n.claimChecking)));
    try {
      final r = await action();
      if (!mounted) return;
      messenger.clearSnackBars();
      if (r.ok && chest) {
        await showChestOpening(context, r, big: big);
      } else {
        showClaimFeedback(context, r);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = ServicesScope.of(context).progression;
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.calendarTitle),
          actions: const [WalletChip()],
          bottom: TabBar(
            tabs: [
              Tab(text: l.calendarTabPresence),
              Tab(text: l.calendarTabChallenges),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: p,
          builder: (context, _) => TabBarView(
            children: [
              _PresenceTab(p: p, busy: _busy, claim: _claim),
              _ChallengesTab(p: p, busy: _busy, claim: _claim),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _Claim = Future<void> Function(
  Future<ClaimResult> Function() action, {
  bool chest,
  bool big,
});

String _lang(BuildContext context) => Localizations.localeOf(context).languageCode;

String _fmt(BuildContext context, String pattern, DateTime d) {
  try {
    return DateFormat(pattern, _lang(context)).format(d);
  } catch (_) {
    return DateFormat(pattern).format(d);
  }
}

class _PresenceTab extends StatelessWidget {
  const _PresenceTab({required this.p, required this.busy, required this.claim});

  final ProgressionService p;
  final bool busy;
  final _Claim claim;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final now = gameNow();
    final today = dayKey(now);
    final present = p.isPresent(today);
    final monday = mondayOf(now);
    final lastMonday = monday.subtract(const Duration(days: 7));
    final month = monthKey(now);
    final prevMonth = monthKey(DateTime.utc(now.year, now.month, 0));
    final nextDay = realInstant(DateTime.utc(now.year, now.month, now.day + 1)).toLocal();
    final dayChange = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(nextDay));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const LevelCard(compact: true),
        const SizedBox(height: 12),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (present)
                  Text(
                    l.checkInDone,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  )
                else
                  FilledButton.icon(
                    onPressed: busy ? null : () => claim(p.checkIn),
                    icon: const Icon(Icons.event_available_rounded),
                    label: Text(l.checkInButton),
                  ),
                const SizedBox(height: 8),
                Text(
                  l.checkInPrize(loginPrize.diamonds, loginPrize.xp),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                if (p.presenceStreak > 0)
                  Text(
                    l.presenceStreak(p.presenceStreak),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                Text(
                  l.newDayAt(dayChange),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l.weekTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: _DayDot(
                          day: monday.add(Duration(days: i)),
                          label: _fmt(context, 'E', monday.add(Duration(days: i))),
                          present: p.isPresent(dayKey(monday.add(Duration(days: i)))),
                          today: today,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _ChestRow(
                  state: _weekState(p, monday),
                  hint: _missedBefore(p, monday, today) ? l.chestMissed : l.weekChestHint,
                  prize: weekChestPrize(dayKey(monday)),
                  onOpen: () => claim(() => p.openWeekChest(monday), chest: true),
                  busy: busy,
                ),
                if (p.weekChestReady(lastMonday) && !p.weekChestOpened(lastMonday))
                  _ChestRow(
                    state: ChestState.ready,
                    hint:
                        '${_fmt(context, 'd MMM', lastMonday)} – '
                        '${_fmt(context, 'd MMM', lastMonday.add(const Duration(days: 6)))}',
                    prize: weekChestPrize(dayKey(lastMonday)),
                    onOpen: () => claim(() => p.openWeekChest(lastMonday), chest: true),
                    busy: busy,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(_fmt(context, 'yMMMM', now), style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _MonthGrid(p: p, now: now, today: today),
                const SizedBox(height: 12),
                _ChestRow(
                  state: _monthState(p, month),
                  hint: _missedBefore(p, DateTime.utc(now.year, now.month), today)
                      ? l.chestMissed
                      : l.monthChestHint,
                  prize: monthChestPrize(month),
                  big: true,
                  onOpen: () => claim(() => p.openMonthChest(month), chest: true, big: true),
                  busy: busy,
                ),
                if (p.monthChestReady(prevMonth) && !p.monthChestOpened(prevMonth))
                  _ChestRow(
                    state: ChestState.ready,
                    hint: _fmt(context, 'yMMMM', DateTime.utc(now.year, now.month, 0)),
                    prize: monthChestPrize(prevMonth),
                    big: true,
                    onOpen: () => claim(() => p.openMonthChest(prevMonth), chest: true, big: true),
                    busy: busy,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static ChestState _weekState(ProgressionService p, DateTime monday) {
    if (p.weekChestOpened(monday)) return ChestState.opened;
    if (p.weekChestReady(monday)) return ChestState.ready;
    return ChestState.locked;
  }

  static ChestState _monthState(ProgressionService p, String month) {
    if (p.monthChestOpened(month)) return ChestState.opened;
    if (p.monthChestReady(month)) return ChestState.ready;
    return ChestState.locked;
  }
}

/// Já passou um dia sem presença neste período?
bool _missedBefore(ProgressionService p, DateTime from, String today) {
  for (var d = from; dayKey(d).compareTo(today) < 0; d = d.add(const Duration(days: 1))) {
    if (!p.isPresent(dayKey(d))) return true;
  }
  return false;
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.day,
    required this.label,
    required this.present,
    required this.today,
  });

  final DateTime day;
  final String label;
  final bool present;
  final String today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final key = dayKey(day);
    final isToday = key == today;
    final past = key.compareTo(today) < 0;
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall, maxLines: 1),
        const SizedBox(height: 4),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: present ? scheme.primary : scheme.surfaceContainerHighest,
            border: isToday ? Border.all(color: scheme.primary, width: 2) : null,
          ),
          child: Icon(
            present
                ? Icons.check_rounded
                : past
                ? Icons.close_rounded
                : null,
            size: 18,
            color: present ? scheme.onPrimary : scheme.outline,
          ),
        ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.p, required this.now, required this.today});

  final ProgressionService p;
  final DateTime now;
  final String today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final first = DateTime.utc(now.year, now.month);
    final days = daysInMonth(now.year, now.month);
    final lead = first.weekday - 1;
    final cells = lead + days;
    final rows = (cells / 7).ceil();
    final monday = mondayOf(first);
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    _fmt(context, 'E', monday.add(Duration(days: i))),
                    style: Theme.of(context).textTheme.labelSmall,
                    maxLines: 1,
                  ),
                ),
              ),
          ],
        ),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final n = r * 7 + c - lead + 1;
                      if (n < 1 || n > days) return const SizedBox(height: 36);
                      final key = dayKey(DateTime.utc(now.year, now.month, n));
                      final present = p.isPresent(key);
                      return Padding(
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: present ? scheme.primary : null,
                            border: key == today
                                ? Border.all(color: scheme.primary, width: 2)
                                : null,
                          ),
                          child: Text(
                            '$n',
                            style: TextStyle(
                              color: present
                                  ? scheme.onPrimary
                                  : key.compareTo(today) < 0
                                  ? scheme.outline
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _ChestRow extends StatelessWidget {
  const _ChestRow({
    required this.state,
    required this.hint,
    required this.prize,
    required this.onOpen,
    required this.busy,
    this.big = false,
  });

  final ChestState state;
  final String hint;
  final Prize prize;
  final VoidCallback onOpen;
  final bool busy;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final ready = state == ChestState.ready;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: ready && !busy ? onOpen : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            ChestIcon(state: state, size: big ? 56 : 48, big: big),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (state) {
                    ChestState.ready => l.chestReady,
                    ChestState.opened => l.chestOpened,
                    ChestState.locked => hint,
                  }, style: ready ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium),
                  if (state != ChestState.opened)
                    Text(
                      prizeLines(context, prize).take(2).join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            if (ready) const Icon(Icons.touch_app_rounded),
          ],
        ),
      ),
    );
  }
}

class _ChallengesTab extends StatelessWidget {
  const _ChallengesTab({required this.p, required this.busy, required this.claim});

  final ProgressionService p;
  final bool busy;
  final _Claim claim;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final daily = p.daily();
    final monthly = p.monthly();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(l.challengesDaily, style: theme.textTheme.titleMedium),
        Text(l.challengesDailyNote, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        for (final (i, s) in daily.indexed)
          _ChallengeTile(state: s, busy: busy, onClaim: () => claim(() => p.claimDaily(i))),
        _BonusTile(
          text: l.dailyTrioBonus(dailyTrioPrize.diamonds),
          progress: daily.where((s) => s.claimed).length,
          total: daily.length,
          claimed: p.dailyTrioClaimed,
          busy: busy,
          onClaim: () => claim(p.claimDailyTrio),
        ),
        const SizedBox(height: 20),
        Text(l.challengesMonthly, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final (i, s) in monthly.indexed)
          _ChallengeTile(state: s, busy: busy, onClaim: () => claim(() => p.claimMonthly(i))),
        _BonusTile(
          text: l.monthlyAllBonus(monthlyAllDiamonds),
          progress: monthly.where((s) => s.claimed).length,
          total: monthly.length,
          claimed: p.monthlyAllClaimed,
          busy: busy,
          onClaim: () => claim(p.claimMonthlyAll),
        ),
      ],
    );
  }
}

/// Cores por dificuldade do desafio: fácil, médio, difícil, mensal.
const _tierColors = [Color(0xFF2E9E7A), Color(0xFF3B6FD8), Color(0xFFD9534F), Color(0xFF8E5BD8)];
const _tierIcons = [
  Icons.looks_one_rounded,
  Icons.looks_two_rounded,
  Icons.looks_3_rounded,
  Icons.calendar_month_rounded,
];

class _ChallengeTile extends StatelessWidget {
  const _ChallengeTile({required this.state, required this.busy, required this.onClaim});

  final ChallengeState state;
  final bool busy;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final c = state.challenge;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(_tierIcons[c.tier], color: _tierColors[c.tier], size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(challengeText(context, c), style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: state.progress / c.target,
                      minHeight: 6,
                      color: _tierColors[c.tier],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${state.progress}/${c.target} · ${prizeLines(context, c.prize).join(' · ')}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (state.claimed)
              Icon(Icons.check_circle_rounded, color: _tierColors[c.tier])
            else if (state.done)
              FilledButton(onPressed: busy ? null : onClaim, child: Text(l.claimButton)),
          ],
        ),
      ),
    );
  }
}

class _BonusTile extends StatelessWidget {
  const _BonusTile({
    required this.text,
    required this.progress,
    required this.total,
    required this.claimed,
    required this.busy,
    required this.onClaim,
  });

  final String text;
  final int progress;
  final int total;
  final bool claimed;
  final bool busy;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final ready = !claimed && progress >= total;
    return Card(
      color: theme.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.redeem_rounded, color: theme.colorScheme.onTertiaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$text  ($progress/$total)',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onTertiaryContainer,
                ),
              ),
            ),
            if (claimed)
              Icon(Icons.check_circle_rounded, color: theme.colorScheme.onTertiaryContainer)
            else if (ready)
              FilledButton(onPressed: busy ? null : onClaim, child: Text(l.claimButton)),
          ],
        ),
      ),
    );
  }
}
