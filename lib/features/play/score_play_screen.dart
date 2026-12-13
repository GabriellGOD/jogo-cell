import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/board_zoom.dart';
import '../../core/play/score_round.dart';
import '../../core/play/score_variant.dart';
import '../../core/scoring/race_time.dart';
import '../../core/scoring/score.dart';
import '../../core/services/leaderboard_service.dart';
import '../../core/services/services.dart';
import '../../core/time/game_day.dart';
import '../library/score_options.dart';
import '../rankings/competition.dart';
import '../shop/items.dart';
import '../shop/daily_reward.dart';
import '../shop/shop_screen.dart';
import 'how_to_dialog.dart';
import 'item_bar.dart';
import '../shop/wallet_chip.dart';

/// Melhor pontuação deste aparelho num jogo/variante/modo.
int bestScoreFor(LeaderboardService boards, String gameId, String variant, GameMode mode) {
  for (final e in boards.query(
    LeaderboardQuery(period: LeaderboardPeriod.allTime, gameId: gameId, mode: mode),
    limit: 1 << 20,
  )) {
    if (e.result.variant == variant) return e.result.score;
  }
  return 0;
}

/// Tela de partida comum aos jogos de pontuação do hub.
class ScorePlayScreen extends StatefulWidget {
  const ScorePlayScreen({
    super.key,
    required this.definition,
    required this.session,
    required this.title,
    this.module,
  });

  /// O jogo, para trocar regra e tamanho nas configurações da partida.
  final ScoreGameModule? module;
  final ScoreDefinition definition;
  final GameSession session;
  final String title;

  @override
  State<ScorePlayScreen> createState() => _ScorePlayScreenState();
}

class _ScorePlayScreenState extends State<ScorePlayScreen> with WidgetsBindingObserver {
  ScoreRound? _round;
  late final DateTime _today = gameNow();
  late int _seed;
  late String _variant;
  final List<String> _boosts = [];
  int _revives = 0;
  GameFeedback _feedback = GameFeedback.none;
  int _best = 0;
  int _loadSerial = 0;

  final _elapsed = ValueNotifier(Duration.zero);
  final _watch = Stopwatch();

  /// Tempo jogado antes de sair (partida retomada).
  Duration _offset = Duration.zero;
  Duration get _time => _offset + _watch.elapsed;
  late final Services _services;
  Timer? _ticker;
  bool _finished = false;
  bool _dailyPractice = false;

  /// Meta do desafio diário (Funde, Encaixe, Sobe); `null` nos outros modos.
  DailyGoal? _goal;
  bool get _hasGoal => _daily && _goal != null;

  /// Item com alvo esperando o jogador escolher onde usar.
  GameItem? _aimItem;

  /// Primeira partida deste jogo: mãozinha nas três primeiras jogadas.
  bool _guide = false;
  static const _guidedMoves = 3;

  ScoreDefinition get _def => widget.definition;
  bool get _daily => widget.session.mode == GameMode.daily;
  GameMode get _mode => _daily ? GameMode.daily : GameMode.endless;
  String get _slot => '${_def.gameId}:${_mode.name}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final services = _services = ServicesScope.read(context);
    _guide = !services.settings.helpSeen('hint:${_def.gameId}');
    _feedback = GameFeedback(sound: services.sound, settings: services.settings);
    _variant = _daily ? _def.dailyVariant(_today) : widget.session.variant!;
    _seed = _daily ? _def.dailySeed(_today) : _newSeed();
    _best = bestScoreFor(services.leaderboards, _def.gameId, _variant, _mode);
    if (_daily) {
      _dailyPractice = services.leaderboards
          .query(
            LeaderboardQuery(
              period: LeaderboardPeriod.daily,
              gameId: _def.gameId,
              mode: GameMode.daily,
            ),
          )
          .any((e) => e.result.seed == _seed);
    }
    // Partida salva deste modo: continua de onde parou.
    final saved = services.saved.load(_slot);
    final resume =
        saved != null &&
            saved['variant'] == _variant &&
            saved['seed'] is int &&
            (_daily ? saved['seed'] == _seed : widget.session.seed == null)
        ? saved
        : null;
    if (resume != null) _seed = resume['seed'] as int;
    _load(resume: resume);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await maybeShowFirstHowTo(context, gameId: _def.gameId, text: _def.howTo(context.l10n));
    });
  }

  int _newSeed() => widget.session.seed ?? Random.secure().nextInt(0x100000000);

  Future<void> _load({Map<String, Object?>? resume}) async {
    final serial = ++_loadSerial;
    final old = _round;
    setState(() {
      _round = null;
      _finished = false;
    });
    old
      ?..removeListener(_onChange)
      ..dispose();
    _boosts.clear();
    _revives = 0;
    _offset = Duration.zero;
    _aimItem = null;
    if (_daily && _goal == null) {
      // Um robô joga a seed do dia para achar uma meta possível.
      await Future<void>.delayed(Duration.zero);
      _goal = _def.dailyGoal(_today);
    }
    ScoreRound? r;
    if (resume != null) {
      try {
        r = await _def.createRound(
          variant: _variant,
          seed: _seed,
          replay: [for (final v in resume['replay'] as List? ?? const []) v as int],
          feedback: _feedback,
        );
        r.restoreExtra(resume['extra']);
        _offset = Duration(milliseconds: resume['ms'] as int? ?? 0);
        _revives = resume['revives'] as int? ?? 0;
        _boosts.addAll([for (final b in resume['boosts'] as List? ?? const []) '$b']);
      } on Object {
        // Replay que não serve mais (ex.: gerador mudou): partida nova.
        r = null;
        _offset = Duration.zero;
        _revives = 0;
        _boosts.clear();
      }
    }
    if (r == null) {
      unawaited(_services.saved.clear(_slot));
      r = await _def.createRound(variant: _variant, seed: _seed, feedback: _feedback);
    }
    if (!mounted || serial != _loadSerial) {
      r.dispose();
      return;
    }
    r.showHint = _guide && r.moves < _guidedMoves;
    setState(() => _round = r!..addListener(_onChange));
    _watch
      ..reset()
      ..start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _elapsed.value = _time);
    _elapsed.value = _time;
  }

  /// Guarda a partida em andamento para continuar depois.
  void _save() {
    final r = _round;
    if (r == null || _finished || r.moves == 0) return;
    unawaited(
      _services.saved.save(_slot, {
        'variant': _variant,
        'seed': _seed,
        'replay': r.replay,
        'ms': _time.inMilliseconds,
        'boosts': _boosts,
        'revives': _revives,
        'extra': ?r.extraState,
      }),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_round != null && !_finished) _watch.start();
      case AppLifecycleState.inactive:
        break;
      default:
        _watch.stop();
        _save();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _save();
    _ticker?.cancel();
    _round
      ?..removeListener(_onChange)
      ..dispose();
    _elapsed.dispose();
    super.dispose();
  }

  /// Jogadas quando a última dica foi pedida: a mãozinha some na próxima.
  int? _hintAt;
  int get _hints => _boosts.where((b) => b.startsWith('hint')).length;

  Future<void> _useHint() async {
    final r = _round;
    if (r == null || _finished) return;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final pay = await payHint(context, daily: _daily, used: _hints);
    if (pay == null || !mounted || !identical(r, _round) || _finished) return;
    final shown = r.hint();
    _hintAt = r.moves;
    _boosts.add('hint:${pay.name}');
    _feedback(Sfx.link);
    setState(() {});
    _save();
    if (shown != null && shown > 0) {
      messenger.showSnackBar(SnackBar(content: Text(l.hintWrongMarked(shown))));
    } else if (shown == 0 && r is HasWrongMarks) {
      messenger.showSnackBar(SnackBar(content: Text(l.hintAllRight)));
    }
  }

  void _onChange() {
    final r = _round;
    if (r != null && _hintAt != null && r.moves != _hintAt) {
      _hintAt = null;
      if (!_guide) r.showHint = false;
    }
    if (r != null && _guide && r.moves >= _guidedMoves) {
      _guide = false;
      r.showHint = false;
      unawaited(_services.settings.setHelpSeen('hint:${_def.gameId}'));
    }
    if (r != null && _roundOver(r) && !_finished) {
      _onOver(r);
    } else {
      _save();
    }
    if (mounted) setState(() {});
  }

  /// Progresso na meta do dia.
  int _progress(ScoreRound r) => _goal == null ? 0 : r.goalProgress(_goal!.kind);
  bool _goalDone(ScoreRound r) => _hasGoal && _goal!.done(_progress(r));

  /// Acabou: travou, ou (no diário com meta) cumpriu a meta ou gastou as
  /// jogadas.
  bool _roundOver(ScoreRound r) =>
      r.isOver || (_hasGoal && (_goalDone(r) || r.moves >= _goal!.moveLimit));

  /// Pontos que valem no resultado: no diário com meta, a pontuação da meta.
  int _resultScore(ScoreRound r) =>
      _hasGoal ? _goal!.score(progress: _progress(r), moves: r.moves, hints: _hints) : r.score;

  bool _cleared(ScoreRound r) => _hasGoal ? _goalDone(r) : r.isCleared;

  Future<void> _onOver(ScoreRound r) async {
    _finished = true;
    _watch.stop();
    _cancelAim();
    _feedback(_cleared(r) ? Sfx.win : Sfx.fail);
    // No diário com meta não há reviver: todos jogam com as mesmas regras.
    if (!_hasGoal && !r.isCleared && r.canRevive && r.moves > 0) {
      // Deixa ver o tabuleiro travado antes de oferecer o reviver.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      final pay = await offerRevive(
        context,
        revivesUsed: _revives,
        title: context.l10n.gameOverTitle,
      );
      if (!mounted) return;
      if (pay != null && identical(r, _round)) {
        _revives++;
        _boosts.add('revive:${pay.name}');
        r.revive();
        setState(() => _finished = false);
        _watch.start();
        _save();
        return;
      }
    }
    _ticker?.cancel();
    unawaited(_services.saved.clear(_slot));
    final services = _services;
    final result = GameResult(
      gameId: _def.gameId,
      mode: _mode,
      difficulty: _daily ? Difficulty.competitive : Difficulty.medium,
      score: _resultScore(r),
      moves: r.moves,
      duration: msPrecise(_time),
      finishedAt: DateTime.now().toUtc(),
      seed: _seed,
      replay: r.replay,
      variant: _variant,
      boosts: List.of(_boosts),
    );
    final record = result.score > _best && result.score > 0;
    ResultRewards? extras;
    if (!(_daily && _dailyPractice) && r.moves > 0) {
      await services.progress.record(result);
      await services.leaderboards.submit(result);
      extras = await services.rewards.onResult(result);
      if (record) _best = result.score;
    }
    // Prêmio do dia só para quem cumpre a meta (antes bastava uma jogada).
    final earned = _hasGoal ? _goalDone(r) : r.moves > 0;
    final reward = _daily && earned
        ? await claimDailyReward(services.wallet, _def.gameId, _today)
        : null;
    // Deixa o jogador ver o tabuleiro final por um instante.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    await _showResult(result, record, reward: reward, extras: extras);
  }

  Future<void> _showResult(
    GameResult r,
    bool record, {
    ({int diamonds, int streak})? reward,
    ResultRewards? extras,
  }) async {
    final l = context.l10n;
    final theme = Theme.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final label = _def.variantLabel(context, _variant);
    final action = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _hasGoal
                    ? (_round != null && _goalDone(_round!) ? l.dailyGoalDone : l.dailyGoalMissed)
                    : _round?.isCleared ?? false
                    ? l.boardCleared
                    : l.gameOverTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(label, style: theme.textTheme.bodySmall),
              if (_hasGoal && _round != null) ...[
                const SizedBox(height: 8),
                Text(
                  _goalText(l, _goal!),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  _goalDone(_round!)
                      ? l.dailyGoalScoreDone(max(0, _goal!.moveLimit - r.moves))
                      : l.dailyGoalScoreMissed((_goal!.fraction(_progress(_round!)) * 100).floor()),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (record) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emoji_events_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(l.newRecord, style: theme.textTheme.titleMedium),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final w in [
                    _Figure(label: l.scoreLabel, value: '${r.score}'),
                    _Figure(label: l.tramaMoves, value: '${r.moves}'),
                    _Figure(label: l.tramaTime, value: formatRaceTime(r.duration)),
                  ])
                    Expanded(child: w),
                ],
              ),
              if (reward != null)
                DailyRewardBanner(reward: reward, gameId: _def.gameId, day: _today),
              ResultExtras(result: r, rewards: extras),
              if (_dailyPractice && _daily) ...[
                const SizedBox(height: 16),
                Text(
                  l.dailyPracticeNote,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 24),
              if (_daily)
                FilledButton.tonal(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: l.dailyShareText(
                          widget.title,
                          label,
                          r.score,
                          r.moves,
                          formatRaceTime(r.duration),
                        ),
                      ),
                    );
                    messenger.showSnackBar(SnackBar(content: Text(l.copied)));
                  },
                  child: Text(l.copyResult),
                )
              else
                FilledButton(onPressed: () => Navigator.pop(c, 'again'), child: Text(l.playAgain)),
              TextButton(onPressed: () => Navigator.pop(c, 'back'), child: Text(l.back)),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'again') {
      _seed = _newSeed();
      if (widget.session.seed != null) _seed = Random.secure().nextInt(0x100000000);
      await _load();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmNewGame() async {
    final l = context.l10n;
    final r = _round;
    _cancelAim();
    // Diário com meta: a primeira tentativa é a que vale. Recomeçar encerra
    // a tentativa (senão daria para recomeçar até decorar o dia).
    final giveUp = _hasGoal && !_dailyPractice && r != null && r.moves > 0 && !_finished;
    if (r != null && r.moves > 0 && !_finished) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(giveUp ? l.dailyGiveUpConfirm : l.newGameConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.newGame)),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    if (giveUp && identical(r, _round)) {
      await _onOver(r);
      return;
    }
    if (!_daily) _seed = Random.secure().nextInt(0x100000000);
    await _load();
  }

  Future<void> _useItem(GameItem item) async {
    final r = _round;
    if (r == null || _finished) return;
    if (r.itemNeedsTarget(item.id)) {
      // Primeiro escolhe onde; só gasta o item ao confirmar.
      if (_aimItem?.id == item.id) {
        _cancelAim();
        return;
      }
      _cancelAim();
      final aim = ItemAim(
        item.id,
        (cell) => r.itemArea(item.id, cell),
        (cell) => r.itemReach(item.id, cell),
      )..addListener(_aimChanged);
      setState(() {
        _aimItem = item;
        r.aim = aim;
      });
      return;
    }
    final wallet = ServicesScope.read(context).wallet;
    if (wallet.items(item.id) <= 0 && !await acquireItem(context, item)) return;
    if (!mounted || !identical(r, _round) || _finished) return;
    if (!r.useItem(item.id)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.itemNoEffect)));
      return;
    }
    await wallet.useItem(item.id);
    _boosts.add(item.id);
    _feedback(Sfx.link);
  }

  void _aimChanged() {
    if (mounted) setState(() {});
  }

  void _cancelAim() {
    final r = _round;
    final aim = r?.aim;
    if (aim == null && _aimItem == null) return;
    aim?.removeListener(_aimChanged);
    r?.aim = null;
    _aimItem = null;
    if (mounted) setState(() {});
  }

  /// Confirma o item com alvo na casa escolhida.
  Future<void> _confirmAim() async {
    final r = _round;
    final item = _aimItem;
    final aim = r?.aim;
    if (r == null || item == null || aim == null || !aim.ready || _finished) return;
    final cell = aim.cell!;
    final wallet = ServicesScope.read(context).wallet;
    if (wallet.items(item.id) <= 0 && !await acquireItem(context, item)) return;
    if (!mounted || !identical(r, _round) || _finished) return;
    _cancelAim();
    if (!r.useItemAt(item.id, cell)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.itemNoEffect)));
      return;
    }
    await wallet.useItem(item.id);
    _boosts.add(item.id);
    _feedback(Sfx.link);
    _save();
  }

  String _goalText(AppLocalizations l, DailyGoal g) => switch (g.kind) {
    DailyGoalKind.tile => l.dailyGoalTile(_goalValue(g.target), g.moveLimit),
    DailyGoalKind.lines => l.dailyGoalLines(g.target, g.moveLimit),
  };

  String _goalValue(int v) => v >= 10000 ? '${v ~/ 1000}K' : '$v';

  /// Faixa da meta do diário: o que fazer, quanto falta e jogadas que sobram.
  Widget _goalBar(BuildContext context, ScoreRound r, DailyGoal g) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final p = _progress(r);
    final left = max(0, g.moveLimit - r.moves);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.flag_rounded, size: 18, color: theme.colorScheme.onSecondaryContainer),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _goalText(l, g),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: g.fraction(p), minHeight: 6),
            ),
            const SizedBox(height: 4),
            Text(
              l.dailyGoalStatus(
                g.kind == DailyGoalKind.tile ? _goalValue(p) : '$p',
                g.kind == DailyGoalKind.tile ? _goalValue(g.target) : '${g.target}',
                left,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Barra da mira: o que fazer, confirmar e cancelar.
  Widget _aimBar(BuildContext context, ScoreRound r, GameItem item) {
    final l = context.l10n;
    final aim = r.aim;
    final theme = Theme.of(context);
    final ready = aim?.ready ?? false;
    final picked = aim?.cell != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(item.icon, color: theme.colorScheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                picked && !ready ? l.aimNothingHere : l.aimPrompt(item.label(l)),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(onPressed: _cancelAim, child: Text(l.cancel)),
            FilledButton(onPressed: ready ? _confirmAim : null, child: Text(l.aimConfirm)),
          ],
        ),
      ),
    );
  }

  /// Configurações da partida: regra, tamanho e o desafio diário.
  Future<void> _openOptions() async {
    final g = widget.module;
    if (g == null) return;
    _cancelAim();
    final l = context.l10n;
    final current = parseScoreVariant(_variant);
    var rule = current.rule;
    var size = '${current.size}';
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.gameSettings, style: Theme.of(c).textTheme.titleLarge),
                if (g.rules.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(l.ruleLabel, style: Theme.of(c).textTheme.labelLarge),
                  const SizedBox(height: 6),
                  OptionChips(
                    options: g.rules,
                    selected: rule ?? g.rules.first.id,
                    onSelected: (v) => set(() => rule = v),
                  ),
                  if (g.rules.where((o) => o.id == rule).firstOrNull?.description
                      case final d?) ...[
                    const SizedBox(height: 4),
                    Text(d(c), style: Theme.of(c).textTheme.bodySmall),
                  ],
                ],
                const SizedBox(height: 16),
                Text(l.boardSizeLabel, style: Theme.of(c).textTheme.labelLarge),
                const SizedBox(height: 6),
                OptionChips(
                  options: g.sizes,
                  selected: size,
                  onSelected: (v) => set(() => size = v),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(c, scoreVariant(rule, size)),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l.newGame),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(c, 'daily'),
                  icon: const Icon(Icons.today_outlined),
                  label: Text(l.modeDaily),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    if (picked == 'daily') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (c) =>
              g.buildPlay(c, const GameSession(mode: GameMode.daily, difficulty: dailyDifficulty)),
        ),
      );
      return;
    }
    final services = ServicesScope.read(context);
    await services.settings.setGameVariant(_def.gameId, picked);
    if (!mounted) return;
    if (_daily) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (c) => g.buildPlay(
            c,
            GameSession(mode: GameMode.endless, difficulty: Difficulty.medium, variant: picked),
          ),
        ),
      );
      return;
    }
    _variant = picked;
    _best = bestScoreFor(services.leaderboards, _def.gameId, _variant, _mode);
    _seed = Random.secure().nextInt(0x100000000);
    await _load();
  }

  static String _clock(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    final mm = h > 0 ? m.toString().padLeft(2, '0') : '$m';
    return '${h > 0 ? '$h:' : ''}$mm:${s.toString().padLeft(2, '0')}';
  }

  String _seedCode(int seed) =>
      '${_def.seedPrefix}-${seed.toRadixString(36).toUpperCase().padLeft(7, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final r = _round;
    final label = _def.variantLabel(context, _variant);
    final subtitle = _daily ? '${l.modeDaily} · $label' : label;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title),
            Text(subtitle, style: theme.textTheme.bodySmall),
          ],
        ),
        actions: [
          const WalletChip(),
          if (widget.module != null)
            IconButton(
              tooltip: l.gameSettings,
              icon: const Icon(Icons.tune_rounded),
              onPressed: _openOptions,
            ),
          IconButton(
            tooltip: l.howToPlay,
            icon: const Icon(Icons.help_outline),
            onPressed: () => showHowTo(context, gameId: _def.gameId, text: _def.howTo(l)),
          ),
        ],
      ),
      body: SafeArea(
        child: r == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(l.generatingBoard),
                  ],
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        for (final w in <Widget>[
                          // No diário com meta o que vale é a meta (faixa abaixo).
                          if (!_hasGoal) ...[
                            _Figure(label: l.scoreLabel, value: '${r.score}', big: true),
                            _Figure(label: l.bestLabel, value: '${max(_best, r.score)}'),
                          ],
                          for (final s in r.stats(l)) _Figure(label: s.label, value: s.value),
                          ValueListenableBuilder(
                            valueListenable: _elapsed,
                            builder: (_, d, _) => _Figure(label: l.tramaTime, value: _clock(d)),
                          ),
                        ])
                          Expanded(child: w),
                      ],
                    ),
                  ),
                  if (_hasGoal) _goalBar(context, r, _goal!),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: BoardZoom(
                          key: ObjectKey(r),
                          enabled: r.zoomable,
                          child: r.buildBoard(context, enabled: !_finished),
                        ),
                      ),
                    ),
                  ),
                  ?r.buildControls(context, enabled: !_finished),
                  if (_aimItem case final item?)
                    _aimBar(context, r, item)
                  else if (r.itemIds.isNotEmpty && !_hasGoal)
                    ItemBar(itemIds: r.itemIds, enabled: !_finished, onUse: _useItem),
                  if (_hasGoal)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        l.dailyGoalNoItems,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  if (_daily || widget.session.seed != null)
                    Text(l.seedLabel(_seedCode(_seed)), style: theme.textTheme.labelSmall),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: HintButton(
                            daily: _daily,
                            used: _hints,
                            onPressed: !_finished ? _useHint : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _confirmNewGame,
                            icon: const Icon(Icons.refresh),
                            label: Text(
                              _daily ? l.restart : l.newGame,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.big = false});

  final String label;
  final String value;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(child: Text(value, style: big ? t.titleLarge : t.titleMedium, maxLines: 1)),
        Text(label, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
