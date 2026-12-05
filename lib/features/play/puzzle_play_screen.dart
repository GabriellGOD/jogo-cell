import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/score.dart';
import '../../core/services/leaderboard_service.dart';
import '../../core/services/services.dart';
import '../shop/shop_screen.dart';

/// Tempo inicial do modo infinito e quanto cada desafio resolvido devolve
/// (proporcional ao tempo de referência do desafio).
const _endlessStart = Duration(seconds: 60);
const _endlessBonusShare = 0.75;

/// Tela de partida comum a todos os jogos de quebra-cabeça do hub.
class PuzzlePlayScreen extends StatefulWidget {
  const PuzzlePlayScreen({
    super.key,
    required this.definition,
    required this.session,
    required this.title,
  });

  final PuzzleDefinition definition;
  final GameSession session;
  final String title;

  @override
  State<PuzzlePlayScreen> createState() => _PuzzlePlayScreenState();
}

class _PuzzlePlayScreenState extends State<PuzzlePlayScreen> {
  late PuzzleRound _round;
  late int _level = widget.session.level ?? 1;
  late Difficulty _difficulty = widget.session.difficulty;
  late final int _runSeed = widget.session.seed ?? Random.secure().nextInt(0x100000000);
  late final DateTime _today = DateTime.now().toUtc();
  GameFeedback _feedback = GameFeedback.none;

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
  final List<String> _boosts = [];
  int _revives = 0;

  /// Oferece continuar (anúncio na 1ª vez, depois diamantes).
  Future<bool> _tryRevive(String title) async {
    if (!mounted) return false;
    final byAd = _revives == 0;
    final ok = await offerRevive(context, revivesUsed: _revives, title: title);
    if (!ok || !mounted) return false;
    _revives++;
    _boosts.add(byAd ? 'revive:ad' : 'revive:diamonds');
    return true;
  }

  PuzzleDefinition get _def => widget.definition;
  GameMode get _mode => widget.session.mode;

  /// Dificuldade do desafio em jogo: no infinito ela sobe durante a corrida.
  Difficulty get _roundDifficulty =>
      _mode == GameMode.endless ? endlessDifficulty(_endlessIndex) : _difficulty;

  int get _stage => stageOf(_difficulty, _level);

  int get _seed => switch (_mode) {
    GameMode.campaign => _def.campaignSeed(_difficulty, _level),
    GameMode.daily => _def.dailySeed(_today, _difficulty),
    GameMode.endless => _runSeed,
  };

  @override
  void initState() {
    super.initState();
    final services = ServicesScope.read(context);
    _feedback = GameFeedback(sound: services.sound, settings: services.settings);
    _round = _newRound();
    if (_mode == GameMode.endless) {
      // Desafios grandes (ex.: cubo massivo) começam com tempo suficiente.
      final need = _round.referenceTime * 1.2;
      if (need > _bank) _bank = need;
    }
    _startClock();
    if (_mode == GameMode.daily) _checkDailyDone();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _round
      ..removeListener(_onChange)
      ..dispose();
    _elapsed.dispose();
    super.dispose();
  }

  PuzzleRound _newRound() => _def.createRound(
    mode: _mode,
    difficulty: _roundDifficulty,
    seed: _seed,
    level: _level,
    index: _endlessIndex,
    variant: widget.session.variant,
    feedback: _feedback,
  )..addListener(_onChange);

  void _replaceRound() {
    final old = _round;
    _round = _newRound();
    old
      ..removeListener(_onChange)
      ..dispose();
  }

  void _checkDailyDone() {
    final boards = ServicesScope.read(context).leaderboards;
    _dailyPractice = boards
        .query(
          LeaderboardQuery(
            period: LeaderboardPeriod.daily,
            gameId: _def.gameId,
            mode: GameMode.daily,
            difficulty: _difficulty,
          ),
        )
        .any((e) => e.result.seed == _seed);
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
      if (left <= Duration.zero && !_finished) _endEndlessRun(timeUp: true);
    } else {
      _elapsed.value = _watch.elapsed;
    }
  }

  void _onChange() {
    if (!_finished) {
      if (_round.isSolved) {
        _onSolved();
      } else if (_round.isFailed) {
        _onFailed();
      }
    }
    if (mounted) setState(() {});
  }

  int _score(PuzzleRound r, Duration took, {double combo = 1}) => _def.scoring.score(
    difficulty: _roundDifficulty,
    moves: r.moves + r.mistakes,
    optimalMoves: r.optimalMoves,
    duration: took,
    referenceTime: r.referenceTime,
    comboMultiplier: combo,
  );

  Future<void> _onSolved() async {
    final r = _round;
    final took = _watch.elapsed;
    final services = ServicesScope.read(context);
    _feedback(Sfx.win);

    if (_mode == GameMode.endless) {
      _endlessScore += _score(r, took, combo: _combo);
      _endlessMoves += r.moves;
      _endlessReplay
        ..add(-1) // separador entre desafios
        ..addAll(r.replay);
      _combo = took <= r.referenceTime ? min(2.0, _combo + 0.1) : 1.0;
      _bankUsedBefore += took;
      _bank += r.referenceTime * _endlessBonusShare;
      _endlessIndex++;
      // Troca depois do quadro atual, fora da notificação da partida.
      scheduleMicrotask(() {
        if (!mounted || _finished) return;
        setState(_replaceRound);
        _watch
          ..reset()
          ..start();
      });
      return;
    }

    _finished = true;
    _watch.stop();
    final stars = r.stars;
    final result = GameResult(
      gameId: _def.gameId,
      mode: _mode,
      difficulty: _difficulty,
      score: _score(r, took),
      moves: r.moves,
      duration: took,
      finishedAt: DateTime.now().toUtc(),
      level: _mode == GameMode.campaign ? _level : null,
      seed: _seed,
      replay: r.replay,
      boosts: List.of(_boosts),
    );
    if (!(_mode == GameMode.daily && _dailyPractice)) {
      await services.progress.record(result, stars: stars);
      await services.leaderboards.submit(result);
    }
    if (!mounted) return;
    await _showResult(result, stars);
  }

  Future<void> _onFailed() async {
    final r = _round;
    if (r.canRevive) {
      _finished = true;
      _watch.stop();
      _feedback(Sfx.fail);
      if (await _tryRevive(r.failureTitle(context.l10n)) && identical(r, _round)) {
        r.revive();
        setState(() => _finished = false);
        _watch.start();
        return;
      }
      if (!mounted) return;
      _finished = false;
    }
    if (_mode == GameMode.endless) {
      // No infinito, perder as vidas encerra a corrida.
      return _endEndlessRun();
    }
    _feedback(Sfx.fail);
    _finished = true;
    _watch.stop();
    final l = context.l10n;
    final retry = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_round.failureTitle(l), style: Theme.of(c).textTheme.headlineSmall),
              const SizedBox(height: 24),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.tryAgain)),
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.back)),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (retry ?? false) {
      _restart();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _endEndlessRun({bool timeUp = false}) async {
    if (_finished) return;
    _feedback(Sfx.fail);
    _finished = true;
    _watch.stop();
    if (timeUp && await _tryRevive(context.l10n.endlessRunOver)) {
      // Reviver no infinito devolve 30 segundos.
      _bank += const Duration(seconds: 30);
      setState(() => _finished = false);
      _watch.start();
      return;
    }
    _ticker?.cancel();
    final result = GameResult(
      gameId: _def.gameId,
      mode: GameMode.endless,
      difficulty: _difficulty,
      score: _endlessScore,
      moves: _endlessMoves,
      duration: _bankUsedBefore + _watch.elapsed,
      finishedAt: DateTime.now().toUtc(),
      seed: _runSeed,
      replay: _endlessReplay,
      variant: widget.session.variant,
      boosts: List.of(_boosts),
    );
    if (!mounted) return;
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
    final canNext = _mode == GameMode.campaign && _stage < trailLength;
    final messenger = ScaffoldMessenger.of(context);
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
                          i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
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
                children: [
                  for (final w in [
                    _Figure(label: l.scoreLabel, value: '${r.score}'),
                    _Figure(label: l.tramaMoves, value: '${r.moves}'),
                    _Figure(label: l.tramaTime, value: _clock(r.duration)),
                  ])
                    Expanded(child: w),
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
                FilledButton(onPressed: () => Navigator.pop(c, 'next'), child: Text(l.nextLevel)),
              if (_mode == GameMode.daily)
                FilledButton.tonal(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: l.dailyShareText(
                          widget.title,
                          l.sizeMassive,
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
                FilledButton(onPressed: () => Navigator.pop(c, 'again'), child: Text(l.playAgain)),
              TextButton(onPressed: () => Navigator.pop(c, 'back'), child: Text(l.back)),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'next':
        setState(() {
          final next = _stage + 1;
          _difficulty = stageDifficulty(next);
          _level = stageLevel(next);
          _finished = false;
          _boosts.clear();
          _revives = 0;
          _replaceRound();
        });
        _startClock();
      case 'again':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PuzzlePlayScreen(
              definition: _def,
              session: GameSession(
                mode: GameMode.endless,
                difficulty: _difficulty,
                variant: widget.session.variant,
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
    _boosts.clear();
    _revives = 0;
    setState(() {
      _finished = false;
      _replaceRound();
    });
    if (_mode != GameMode.endless) _startClock();
  }

  static String _clock(Duration d) {
    final m = d.inMinutes, s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String _seedCode(int seed) =>
      '${_def.seedPrefix}-${seed.toRadixString(36).toUpperCase().padLeft(7, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final r = _round;
    final subtitle = switch (_mode) {
      GameMode.campaign => l.levelTitle(_stage),
      GameMode.daily => '${l.modeDaily} · ${l.sizeMassive}',
      GameMode.endless => r.modeLabel(l) ?? '${l.modeEndless} · ${_roundDifficulty.label(l)}',
    };
    final intro = _mode == GameMode.endless && _endlessIndex == 0 ? r.intro(l) : null;
    final lives = r.lives;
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
                    for (final s in r.stats(l)) _Figure(label: s.label, value: s.value),
                    _Figure(label: l.tramaMoves, value: '${r.moves}'),
                    if (lives != null)
                      _Figure(label: l.livesLabel, value: '${max(0, lives - r.mistakes)}'),
                    if (_mode == GameMode.endless)
                      _Figure(label: l.scoreLabel, value: '$_endlessScore'),
                    ValueListenableBuilder(
                      valueListenable: _elapsed,
                      builder: (_, d, _) => _Figure(label: l.tramaTime, value: _clock(d)),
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
            if ((_mode == GameMode.campaign && _stage <= 3) || intro != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: Text(
                  intro ?? _def.howTo(l),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: KeyedSubtree(
                    key: ObjectKey(r),
                    child: r.buildBoard(context, enabled: !_finished),
                  ),
                ),
              ),
            ),
            if (_mode != GameMode.campaign)
              Text(l.seedLabel(_seedCode(_seed)), style: theme.textTheme.labelSmall),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: r.canUndo && !_finished ? r.undo : null,
                      icon: const Icon(Icons.undo),
                      label: Text(l.undo, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: !_finished ? _restart : null,
                      icon: const Icon(Icons.refresh),
                      label: Text(l.restart, maxLines: 1, overflow: TextOverflow.ellipsis),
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
        Text(label, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
