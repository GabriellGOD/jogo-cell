import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/score_round.dart';
import '../../core/scoring/score.dart';
import '../../core/services/leaderboard_service.dart';
import '../../core/services/services.dart';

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
  });

  final ScoreDefinition definition;
  final GameSession session;
  final String title;

  @override
  State<ScorePlayScreen> createState() => _ScorePlayScreenState();
}

class _ScorePlayScreenState extends State<ScorePlayScreen> {
  ScoreRound? _round;
  late final DateTime _today = DateTime.now().toUtc();
  late int _seed;
  late final String _variant;
  GameFeedback _feedback = GameFeedback.none;
  int _best = 0;
  int _loadSerial = 0;

  final _elapsed = ValueNotifier(Duration.zero);
  final _watch = Stopwatch();
  Timer? _ticker;
  bool _finished = false;
  bool _dailyPractice = false;

  ScoreDefinition get _def => widget.definition;
  bool get _daily => widget.session.mode == GameMode.daily;
  GameMode get _mode => _daily ? GameMode.daily : GameMode.endless;

  @override
  void initState() {
    super.initState();
    final services = ServicesScope.read(context);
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
    _load();
  }

  int _newSeed() => widget.session.seed ?? Random.secure().nextInt(0x100000000);

  Future<void> _load() async {
    final serial = ++_loadSerial;
    final old = _round;
    setState(() {
      _round = null;
      _finished = false;
    });
    old
      ?..removeListener(_onChange)
      ..dispose();
    final r = await _def.createRound(variant: _variant, seed: _seed, feedback: _feedback);
    if (!mounted || serial != _loadSerial) {
      r.dispose();
      return;
    }
    setState(() => _round = r..addListener(_onChange));
    _watch
      ..reset()
      ..start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _elapsed.value = _watch.elapsed);
    _elapsed.value = Duration.zero;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _round
      ?..removeListener(_onChange)
      ..dispose();
    _elapsed.dispose();
    super.dispose();
  }

  void _onChange() {
    final r = _round;
    if (r != null && r.isOver && !_finished) _onOver(r);
    if (mounted) setState(() {});
  }

  Future<void> _onOver(ScoreRound r) async {
    _finished = true;
    _watch.stop();
    _ticker?.cancel();
    _feedback(r.isCleared ? Sfx.win : Sfx.fail);
    final services = ServicesScope.read(context);
    final result = GameResult(
      gameId: _def.gameId,
      mode: _mode,
      difficulty: _daily ? Difficulty.competitive : Difficulty.medium,
      score: r.score,
      moves: r.moves,
      duration: _watch.elapsed,
      finishedAt: DateTime.now().toUtc(),
      seed: _seed,
      replay: r.replay,
      variant: _variant,
    );
    final record = r.score > _best && r.score > 0;
    if (!(_daily && _dailyPractice) && r.moves > 0) {
      await services.progress.record(result);
      await services.leaderboards.submit(result);
      if (record) _best = r.score;
    }
    // Deixa o jogador ver o tabuleiro final por um instante.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    await _showResult(result, record);
  }

  Future<void> _showResult(GameResult r, bool record) async {
    final l = context.l10n;
    final theme = Theme.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final label = _def.variantLabel(context, _variant);
    final action = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _round?.isCleared ?? false ? l.boardCleared : l.gameOverTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(label, style: theme.textTheme.bodySmall),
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
                    _Figure(label: l.tramaTime, value: _clock(r.duration)),
                  ])
                    Expanded(child: w),
                ],
              ),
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
                          _clock(r.duration),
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
    if (r != null && r.moves > 0 && !_finished) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(l.newGameConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.newGame)),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    if (!_daily) _seed = Random.secure().nextInt(0x100000000);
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
          IconButton(
            tooltip: l.howToPlay,
            icon: const Icon(Icons.help_outline),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (c) => AlertDialog(
                title: Text(l.howToPlay),
                content: Text(_def.howTo(l)),
                actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l.back))],
              ),
            ),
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
                          _Figure(label: l.scoreLabel, value: '${r.score}', big: true),
                          _Figure(label: l.bestLabel, value: '${max(_best, r.score)}'),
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
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: KeyedSubtree(
                          key: ObjectKey(r),
                          child: r.buildBoard(context, enabled: !_finished),
                        ),
                      ),
                    ),
                  ),
                  ?r.buildControls(context, enabled: !_finished),
                  if (_daily || widget.session.seed != null)
                    Text(l.seedLabel(_seedCode(_seed)), style: theme.textTheme.labelSmall),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _confirmNewGame,
                        icon: const Icon(Icons.refresh),
                        label: Text(_daily ? l.restart : l.newGame),
                      ),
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
