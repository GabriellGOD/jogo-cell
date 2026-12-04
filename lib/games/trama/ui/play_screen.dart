import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n.dart';
import '../../../core/games/game_module.dart';
import '../../../core/games/game_types.dart';
import '../../../core/scoring/score.dart';
import '../../../core/services/leaderboard_service.dart';
import '../../../core/services/services.dart';
import '../logic/game.dart';
import '../logic/generator.dart';
import '../logic/levels.dart';
import '../logic/puzzle.dart';
import '../logic/scoring.dart';
import 'board.dart';

const tramaGameId = 'trama';

/// Tempo inicial do modo infinito e quanto cada casa resolvida devolve.
const _endlessStart = Duration(seconds: 60);
const _endlessBonusPerCell = Duration(milliseconds: 600);

class TramaPlayScreen extends StatefulWidget {
  const TramaPlayScreen({
    super.key,
    required this.session,
    required this.title,
  });

  final GameSession session;
  final String title;

  @override
  State<TramaPlayScreen> createState() => _TramaPlayScreenState();
}

class _TramaPlayScreenState extends State<TramaPlayScreen> {
  static const _scoring = TramaScoring();

  late TramaController _controller;
  late int _level = widget.session.level ?? 1;
  late final int _runSeed =
      widget.session.seed ?? Random.secure().nextInt(1 << 32);
  late final DateTime _today = DateTime.now().toUtc();

  // Relógio: um tique por segundo, atualiza só o texto do tempo.
  final _elapsed = ValueNotifier(Duration.zero);
  final _watch = Stopwatch();
  Timer? _ticker;

  // Modo infinito.
  int _endlessIndex = 0;
  int _endlessScore = 0;
  int _endlessMoves = 0;
  double _combo = 1;
  Duration _bank = _endlessStart;
  Duration _bankUsedBefore = Duration.zero;
  final List<int> _endlessReplay = [];

  bool _finished = false;
  bool _dailyPractice = false;

  GameMode get _mode => widget.session.mode;
  Difficulty get _difficulty => widget.session.difficulty;

  @override
  void initState() {
    super.initState();
    _controller = TramaController(TramaGame(_buildPuzzle()))
      ..addListener(_onChange);
    _startClock();
    if (_mode == GameMode.daily) _checkDailyDone();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.haptics = ServicesScope.of(context).settings.haptics;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    _elapsed.dispose();
    super.dispose();
  }

  TramaPuzzle _buildPuzzle() => switch (_mode) {
    GameMode.campaign => tramaCampaignLevel(_difficulty, _level),
    GameMode.daily => tramaDaily(_today, _difficulty),
    GameMode.endless => tramaEndless(_runSeed, _difficulty, _endlessIndex),
  };

  int get _seed => switch (_mode) {
    GameMode.campaign => tramaCampaignSeed(_difficulty, _level),
    GameMode.daily => tramaDailySeed(_today, _difficulty),
    GameMode.endless => _runSeed,
  };

  void _checkDailyDone() {
    final boards = ServicesScope.read(context).leaderboards;
    final done = boards
        .query(
          LeaderboardQuery(
            period: LeaderboardPeriod.daily,
            gameId: tramaGameId,
            mode: GameMode.daily,
            difficulty: _difficulty,
          ),
        )
        .any((e) => e.result.seed == _seed);
    _dailyPractice = done;
  }

  void _startClock() {
    _watch
      ..reset()
      ..start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _tick();
  }

  void _tick() {
    if (_mode == GameMode.endless) {
      final left = _bank - (_bankUsedBefore + _watch.elapsed);
      _elapsed.value = left.isNegative ? Duration.zero : left;
      if (left <= Duration.zero && !_finished) _endEndlessRun();
    } else {
      _elapsed.value = _watch.elapsed;
    }
  }

  void _onChange() {
    if (!_finished &&
        _controller.game.isSolved &&
        _controller.game.activeColor == null) {
      _onSolved();
    }
    setState(() {}); // contadores do topo
  }

  Future<void> _onSolved() async {
    final g = _controller.game;
    final p = g.puzzle;
    final took = _watch.elapsed;
    final ref = TramaScoring.referenceTime(p.cellCount);
    final services = ServicesScope.read(context);

    if (_mode == GameMode.endless) {
      final pts = _scoring.score(
        difficulty: _difficulty,
        moves: g.moves,
        optimalMoves: p.colorCount,
        duration: took,
        referenceTime: ref,
        comboMultiplier: _combo,
      );
      _endlessScore += pts;
      _endlessMoves += g.moves;
      _endlessReplay
        ..add(-1) // separador entre desafios
        ..addAll(g.replay);
      _combo = took <= ref ? min(2.0, _combo + 0.1) : 1.0;
      _bankUsedBefore += took;
      _bank += _endlessBonusPerCell * p.cellCount;
      _endlessIndex++;
      _controller.replace(TramaGame(_buildPuzzle()));
      _watch
        ..reset()
        ..start();
      return;
    }

    _finished = true;
    _watch.stop();
    final score = _scoring.score(
      difficulty: _difficulty,
      moves: g.moves,
      optimalMoves: p.colorCount,
      duration: took,
      referenceTime: ref,
    );
    final stars = TramaScoring.stars(moves: g.moves, colors: p.colorCount);
    final result = GameResult(
      gameId: tramaGameId,
      mode: _mode,
      difficulty: _difficulty,
      score: score,
      moves: g.moves,
      duration: took,
      finishedAt: DateTime.now().toUtc(),
      level: _mode == GameMode.campaign ? _level : null,
      seed: _seed,
      replay: g.replay,
    );
    if (!(_mode == GameMode.daily && _dailyPractice)) {
      await services.progress.record(result, stars: stars);
      await services.leaderboards.submit(result);
    }
    if (!mounted) return;
    await _showResult(result, stars);
  }

  Future<void> _endEndlessRun() async {
    _finished = true;
    _watch.stop();
    _ticker?.cancel();
    final result = GameResult(
      gameId: tramaGameId,
      mode: GameMode.endless,
      difficulty: _difficulty,
      score: _endlessScore,
      moves: _endlessMoves,
      duration: _bankUsedBefore + _watch.elapsed,
      finishedAt: DateTime.now().toUtc(),
      seed: _runSeed,
      replay: _endlessReplay,
    );
    final services = ServicesScope.read(context);
    if (_endlessIndex > 0) {
      await services.progress.record(result);
      await services.leaderboards.submit(result);
    }
    if (!mounted) return;
    setState(() {});
    await _showResult(result, null);
  }

  Future<void> _showResult(GameResult r, int? stars) async {
    final l = context.l10n;
    final theme = Theme.of(context);
    final canNext = _mode == GameMode.campaign && _level < levelsPerDifficulty;
    final action = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _mode == GameMode.endless ? l.endlessRunOver : l.levelComplete,
                style: theme.textTheme.headlineSmall,
              ),
              if (stars != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  label: l.starsLabel(stars),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 40,
                          color: theme.colorScheme.primary,
                        ),
                    ],
                  ),
                ),
              ],
              if (_mode == GameMode.endless) ...[
                const SizedBox(height: 8),
                Text(l.endlessSolved(_endlessIndex)),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Figure(label: l.scoreLabel, value: '${r.score}'),
                  _Figure(label: l.tramaMoves, value: '${r.moves}'),
                  _Figure(label: l.tramaTime, value: _clock(r.duration)),
                ],
              ),
              if (_dailyPractice && _mode == GameMode.daily) ...[
                const SizedBox(height: 16),
                Text(
                  l.dailyPracticeNote,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 24),
              if (canNext)
                FilledButton(
                  onPressed: () => Navigator.pop(c, 'next'),
                  child: Text(l.nextLevel),
                ),
              if (_mode == GameMode.daily)
                FilledButton.tonal(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      ClipboardData(
                        text: l.dailyShareText(
                          widget.title,
                          _difficulty.label(l),
                          r.score,
                          r.moves,
                          _clock(r.duration),
                        ),
                      ),
                    );
                    messenger.showSnackBar(SnackBar(content: Text(l.copied)));
                  },
                  child: Text(l.copyResult),
                ),
              if (_mode == GameMode.endless)
                FilledButton(
                  onPressed: () => Navigator.pop(c, 'again'),
                  child: Text(l.playAgain),
                ),
              TextButton(
                onPressed: () => Navigator.pop(c, 'back'),
                child: Text(l.back),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'next':
        setState(() {
          _level++;
          _finished = false;
          _controller.replace(TramaGame(_buildPuzzle()));
        });
        _startClock();
      case 'again':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => TramaPlayScreen(
              session: GameSession(
                mode: GameMode.endless,
                difficulty: _difficulty,
              ),
              title: widget.title,
            ),
          ),
        );
      default:
        Navigator.of(context).pop();
    }
  }

  void _restart() {
    setState(() => _controller.replace(TramaGame(_controller.game.puzzle)));
  }

  static String _clock(Duration d) {
    final m = d.inMinutes, s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String _seedCode(int seed) =>
      'TR$tramaGeneratorVersion-${seed.toRadixString(36).toUpperCase().padLeft(7, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final g = _controller.game;
    final p = g.puzzle;
    final subtitle = switch (_mode) {
      GameMode.campaign => '${_difficulty.label(l)} · ${l.levelTitle(_level)}',
      GameMode.daily => '${l.modeDaily} · ${_difficulty.label(l)}',
      GameMode.endless => '${l.modeEndless} · ${_difficulty.label(l)}',
    };
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title),
            Text(subtitle, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  for (final w in <Widget>[
                    _Figure(
                      label: l.tramaPairs,
                      value: '${g.connectedCount}/${p.colorCount}',
                    ),
                    _Figure(label: l.tramaMoves, value: '${g.moves}'),
                    _Figure(
                      label: l.tramaFilled,
                      value: '${(g.filledCells * 100 / p.cellCount).floor()}%',
                    ),
                    if (_mode == GameMode.endless)
                      _Figure(label: l.scoreLabel, value: '$_endlessScore'),
                    ValueListenableBuilder(
                      valueListenable: _elapsed,
                      builder: (_, d, _) =>
                          _Figure(label: l.tramaTime, value: _clock(d)),
                    ),
                  ])
                    Expanded(child: w),
                ],
              ),
            ),
            if (_mode == GameMode.endless)
              Text(
                '${l.comboLabel} ×${_combo.toStringAsFixed(1)}',
                style: theme.textTheme.labelLarge,
              ),
            if (_mode == GameMode.campaign &&
                _difficulty == Difficulty.easy &&
                _level <= 3)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 4,
                ),
                child: Text(
                  l.tramaHowTo,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: TramaBoard(
                    controller: _controller,
                    enabled: !_finished,
                  ),
                ),
              ),
            ),
            if (_mode != GameMode.campaign)
              Text(
                l.seedLabel(_seedCode(_seed)),
                style: theme.textTheme.labelSmall,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: g.canUndo && !_finished
                          ? _controller.undo
                          : null,
                      icon: const Icon(Icons.undo),
                      label: Text(
                        l.undo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: !_finished ? _restart : null,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        l.restart,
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
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: t.titleMedium, maxLines: 1),
        Text(
          label,
          style: t.labelSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
