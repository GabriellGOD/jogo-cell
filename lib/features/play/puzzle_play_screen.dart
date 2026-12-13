import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/board_zoom.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/race_time.dart';
import '../../core/scoring/score.dart';
import '../../core/services/leaderboard_service.dart';
import '../../core/services/services.dart';
import '../../core/time/game_day.dart';
import '../../games/catalog.dart';
import '../rankings/competition.dart';
import '../shop/daily_reward.dart';
import '../shop/items.dart';
import '../shop/shop_screen.dart';
import 'how_to_dialog.dart';
import 'item_bar.dart';

/// Tempo inicial do modo infinito. Cada desafio resolvido devolve
/// [PuzzleRound.endlessBonus].
const _endlessStart = Duration(seconds: 60);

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

class _PuzzlePlayScreenState extends State<PuzzlePlayScreen> with WidgetsBindingObserver {
  late PuzzleRound _round;
  late int _level = widget.session.level ?? 1;
  late Difficulty _difficulty = widget.session.difficulty;
  late int _runSeed = widget.session.seed ?? Random.secure().nextInt(0x100000000);
  late final DateTime _today = gameNow();
  GameFeedback _feedback = GameFeedback.none;

  final _elapsed = ValueNotifier(Duration.zero);
  final _watch = Stopwatch();
  Timer? _ticker;
  late final Services _services;

  /// Tempo do desafio atual jogado antes de sair (partida retomada).
  Duration _offset = Duration.zero;
  Duration get _roundTime => _offset + _watch.elapsed;

  /// Mãozinha: sempre nas duas primeiras fases; nas outras fases da
  /// campanha, quando o jogador fica parado um tempo.
  Timer? _idle;
  static const _idleHintAfter = Duration(seconds: 20);
  bool get _hintAlways => _mode == GameMode.campaign && _stage <= 2;

  void _armHint() {
    _idle?.cancel();
    _round.showHint = _hintAlways;
    if (_mode == GameMode.campaign && !_hintAlways) {
      _idle = Timer(_idleHintAfter, () {
        if (mounted && !_finished) setState(() => _round.showHint = true);
      });
    }
  }

  /// Último tempo ganho no infinito, para o aviso "+N s".
  Duration _lastBonus = Duration.zero;
  int _bonusSerial = 0;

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

  /// Oferece continuar (anúncio na 1ª vez, depois diamantes: 1, 2, 4, 8…).
  Future<bool> _tryRevive(String title) async {
    if (!mounted) return false;
    final pay = await offerRevive(context, revivesUsed: _revives, title: title);
    if (pay == null || !mounted) return false;
    _revives++;
    _boosts.add('revive:${pay.name}');
    return true;
  }

  PuzzleDefinition get _def => widget.definition;
  GameMode get _mode => widget.session.mode;
  String get _slot => '${_def.gameId}:${_mode.name}:${widget.session.variant ?? ''}';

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
    WidgetsBinding.instance.addObserver(this);
    final services = _services = ServicesScope.read(context);
    _feedback = GameFeedback(sound: services.sound, settings: services.settings);
    final resumed = _resume(services.saved.load(_slot));
    if (!resumed) {
      unawaited(services.saved.clear(_slot));
      _round = _newRound();
      if (_mode == GameMode.endless) {
        // Desafios grandes (ex.: cubo massivo) começam com tempo suficiente.
        final need = _round.referenceTime * 1.2;
        if (need > _bank) _bank = need;
      }
    }
    _armHint();
    final offset = _offset;
    _startClock();
    _offset = offset;
    _tick();
    if (_mode == GameMode.daily) _checkDailyDone();
    WidgetsBinding.instance.addPostFrameCallback((_) => _firstHowTo());
    if (resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final l = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.sessionResumed),
            action: _mode == GameMode.endless
                ? SnackBarAction(label: l.newGame, onPressed: _newRun)
                : null,
          ),
        );
      });
    }
  }

  /// Na primeira vez de cada jogo (e do modo cubo), explica com desenho.
  Future<void> _firstHowTo() async {
    if (!mounted) return;
    final l = context.l10n;
    final intro = _round.intro(l);
    _watch.stop();
    await maybeShowFirstHowTo(
      context,
      gameId: _def.gameId,
      text: intro ?? _def.howTo(l),
      key: intro != null ? '${_def.gameId}:${widget.session.variant?.split(':').first}' : null,
    );
    if (mounted && !_finished) _watch.start();
  }

  Future<void> _openHowTo() async {
    final l = context.l10n;
    _watch.stop();
    await showHowTo(context, gameId: _def.gameId, text: _round.intro(l) ?? _def.howTo(l));
    if (mounted && !_finished) _watch.start();
  }

  /// Continua a partida salva, se ela for deste mesmo desafio.
  bool _resume(Map<String, Object?>? s) {
    if (s == null || s['replay'] is! List) return false;
    final match = switch (_mode) {
      GameMode.campaign => s['level'] == _level && s['difficulty'] == _difficulty.name,
      GameMode.daily => s['seed'] == _seed,
      GameMode.endless => widget.session.seed == null && s['seed'] is int,
    };
    if (!match) return false;
    try {
      if (_mode == GameMode.endless) {
        _runSeed = s['seed'] as int;
        final e = s['endless'] as Map<String, Object?>;
        _endlessIndex = e['index'] as int;
        _endlessScore = e['score'] as int;
        _endlessMoves = e['moves'] as int;
        _combo = (e['combo'] as num).toDouble();
        _bank = Duration(milliseconds: e['bank'] as int);
        _bankUsedBefore = Duration(milliseconds: e['used'] as int);
        _endlessReplay.addAll([for (final v in e['replay'] as List) v as int]);
      }
      _round = _newRound(replay: [for (final v in s['replay'] as List) v as int]);
      _offset = Duration(milliseconds: s['ms'] as int? ?? 0);
      _revives = s['revives'] as int? ?? 0;
      _boosts.addAll([for (final b in s['boosts'] as List? ?? const []) '$b']);
      return true;
    } on Object {
      // Replay que não serve mais (ex.: gerador mudou): começa de novo.
      _endlessIndex = _endlessScore = _endlessMoves = 0;
      _combo = 1;
      _bank = _endlessStart;
      _bankUsedBefore = Duration.zero;
      _endlessReplay.clear();
      _offset = Duration.zero;
      _revives = 0;
      _boosts.clear();
      return false;
    }
  }

  /// Guarda a partida em andamento para continuar depois.
  void _save() {
    if (_finished) return;
    final r = _round;
    if (r.moves == 0 && _endlessIndex == 0) return;
    unawaited(
      _services.saved.save(_slot, {
        'seed': _seed,
        'level': _level,
        'difficulty': _difficulty.name,
        'replay': r.replay,
        'ms': _roundTime.inMilliseconds,
        'boosts': _boosts,
        'revives': _revives,
        if (_mode == GameMode.endless)
          'endless': {
            'index': _endlessIndex,
            'score': _endlessScore,
            'moves': _endlessMoves,
            'combo': _combo,
            'bank': _bank.inMilliseconds,
            'used': _bankUsedBefore.inMilliseconds,
            'replay': _endlessReplay,
          },
      }),
    );
  }

  /// Dicas usadas nesta partida (cada uma tira uma estrela).
  int get _hints => _boosts.where((b) => b.startsWith('hint')).length;

  Future<void> _useHint() async {
    final r = _round;
    if (_finished) return;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    // Valida antes de cobrar e antes de revelar qualquer coisa.
    if (r.hintBlocked(l) case final why?) {
      messenger.showSnackBar(SnackBar(content: Text(why)));
      _feedback(Sfx.error);
      return;
    }
    final pay = await payHint(context, daily: _mode == GameMode.daily, used: _hints);
    if (pay == null || !mounted || !identical(r, _round) || _finished) return;
    if (r.hintBlocked(l) != null) return;
    final shown = r.hint();
    if (shown == null) return;
    _boosts.add('hint:${pay.name}');
    _feedback(Sfx.link);
    setState(() {});
    _save();
    if (r.hintNote(l) case final note?) {
      messenger.showSnackBar(SnackBar(content: Text(note)));
    } else if (shown > 0) {
      messenger.showSnackBar(SnackBar(content: Text(l.hintWrongMarked(shown))));
    } else if (shown == 0 && r is HasWrongMarks) {
      messenger.showSnackBar(SnackBar(content: Text(l.hintAllRight)));
    }
  }

  Future<void> _useItem(GameItem item) async {
    final r = _round;
    if (_finished) return;
    final wallet = _services.wallet;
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

  /// Larga a corrida salva e começa outra.
  void _newRun() {
    unawaited(_services.saved.clear(_slot));
    _finished = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PuzzlePlayScreen(
          definition: _def,
          session: GameSession(
            mode: GameMode.endless,
            difficulty: _difficulty,
            variant: widget.session.variant,
            seed: Random.secure().nextInt(0x100000000),
          ),
          title: widget.title,
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_finished) _watch.start();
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
    _idle?.cancel();
    _save();
    _ticker?.cancel();
    _round
      ..removeListener(_onChange)
      ..dispose();
    _elapsed.dispose();
    super.dispose();
  }

  PuzzleRound _newRound({List<int>? replay}) => _def.createRound(
    mode: _mode,
    difficulty: _roundDifficulty,
    seed: _seed,
    level: _level,
    index: _endlessIndex,
    variant: widget.session.variant,
    replay: replay,
    feedback: _feedback,
  )..addListener(_onChange);

  void _replaceRound() {
    final old = _round;
    _round = _newRound();
    _armHint();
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
    _offset = Duration.zero;
    _watch
      ..reset()
      ..start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _tick();
  }

  void _tick() {
    if (_mode == GameMode.endless) {
      final left = _bank - (_bankUsedBefore + _roundTime);
      _elapsed.value = left.isNegative ? Duration.zero : left;
      if (left <= Duration.zero && !_finished) _endEndlessRun(timeUp: true);
    } else if (_round.timeLimit case final limit?) {
      // Contagem regressiva; ao zerar, o jogo decide (ex.: oferece reviver).
      final left = limit - _roundTime;
      _elapsed.value = left.isNegative ? Duration.zero : left;
      if (left <= Duration.zero && !_finished) _round.timeUp();
    } else {
      _elapsed.value = _roundTime;
    }
  }

  void _onChange() {
    if (!_finished) {
      if (_round.isSolved) {
        _onSolved();
      } else if (_round.isFailed) {
        _onFailed();
      } else {
        _save();
        _armHint();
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
    final took = msPrecise(_roundTime);
    final services = _services;
    _feedback(Sfx.win);

    if (_mode == GameMode.endless) {
      _endlessScore += _score(r, took, combo: _combo);
      _endlessMoves += r.moves;
      _endlessReplay
        ..add(-1) // separador entre desafios
        ..addAll(r.replay);
      _combo = took <= r.referenceTime ? min(2.0, _combo + 0.1) : 1.0;
      _bankUsedBefore += took;
      _lastBonus = r.endlessBonus;
      _bonusSerial++;
      _bank += _lastBonus;
      _endlessIndex++;
      // Troca depois do quadro atual, fora da notificação da partida.
      scheduleMicrotask(() {
        if (!mounted || _finished) return;
        setState(_replaceRound);
        _offset = Duration.zero;
        _watch
          ..reset()
          ..start();
        _save();
      });
      return;
    }

    _finished = true;
    _watch.stop();
    unawaited(services.saved.clear(_slot));
    final stars = max(1, r.stars - _hints);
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
    ({int diamonds, int streak})? reward;
    ResultRewards? extras;
    if (!(_mode == GameMode.daily && _dailyPractice)) {
      await services.progress.record(result, stars: stars);
      await services.leaderboards.submit(result);
      extras = await services.rewards.onResult(result, stars: stars);
    }
    if (_mode == GameMode.daily) {
      reward = await claimDailyReward(services.wallet, _def.gameId, _today);
    }
    if (!mounted) return;
    await _showResult(result, stars, reward: reward, extras: extras);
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
        _save();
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
    unawaited(_services.saved.clear(_slot));
    if (_mode == GameMode.campaign) unawaited(_services.rewards.onFailure(_def.gameId));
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
      _lastBonus = const Duration(seconds: 30);
      _bonusSerial++;
      setState(() => _finished = false);
      _watch.start();
      _save();
      return;
    }
    _ticker?.cancel();
    unawaited(_services.saved.clear(_slot));
    final result = GameResult(
      gameId: _def.gameId,
      mode: GameMode.endless,
      difficulty: _difficulty,
      score: _endlessScore,
      moves: _endlessMoves,
      duration: msPrecise(_bankUsedBefore + _roundTime),
      finishedAt: DateTime.now().toUtc(),
      seed: _runSeed,
      replay: _endlessReplay,
      variant: widget.session.variant,
      boosts: List.of(_boosts),
    );
    if (!mounted) return;
    final services = _services;
    ResultRewards? extras;
    if (_endlessIndex > 0) {
      await services.progress.record(result);
      await services.leaderboards.submit(result);
      extras = await services.rewards.onResult(result);
    }
    if (!mounted) return;
    setState(() {});
    await _showResult(result, null, extras: extras);
  }

  Future<void> _showResult(
    GameResult r,
    int? stars, {
    ({int diamonds, int streak})? reward,
    ResultRewards? extras,
  }) async {
    final l = context.l10n;
    final theme = Theme.of(context);
    final canNext =
        _mode == GameMode.campaign &&
        _stage < (gameById(_def.gameId)?.manifest.levels ?? trailLength);
    final messenger = ScaffoldMessenger.of(context);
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
              if (stars != null && _hints > 0)
                Text(l.hintsUsedNote(_hints), style: theme.textTheme.bodySmall),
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
                    _Figure(label: l.tramaTime, value: formatRaceTime(r.duration)),
                  ])
                    Expanded(child: w),
                ],
              ),
              if (reward != null)
                DailyRewardBanner(reward: reward, gameId: _def.gameId, day: _today),
              ResultExtras(result: r, rewards: extras),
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
                          formatRaceTime(r.duration),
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
        unawaited(_services.saved.clear(_slot));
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
    // No diário as dicas grátis/anúncio não voltam ao recomeçar.
    _boosts.removeWhere((b) => !(_mode == GameMode.daily && b.startsWith('hint')));
    _revives = 0;
    setState(() {
      _finished = false;
      _replaceRound();
    });
    if (_mode != GameMode.endless) {
      unawaited(_services.saved.clear(_slot));
      _startClock();
    } else {
      _save();
    }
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
        actions: [
          IconButton(
            tooltip: l.howToPlay,
            icon: const Icon(Icons.help_outline),
            onPressed: _openHowTo,
          ),
        ],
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
                    if (r.showMoves) _Figure(label: l.tramaMoves, value: '${r.moves}'),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${l.comboLabel} ×${_combo.toStringAsFixed(1)}',
                    style: theme.textTheme.labelLarge,
                  ),
                  if (_bonusSerial > 0)
                    _BonusFlash(key: ValueKey(_bonusSerial), seconds: _lastBonus.inSeconds),
                ],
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
                  child: BoardZoom(
                    key: ObjectKey(r),
                    enabled: r.zoomable,
                    child: r.buildBoard(context, enabled: !_finished),
                  ),
                ),
              ),
            ),
            if (r.itemIds.isNotEmpty)
              ItemBar(itemIds: r.itemIds, enabled: !_finished, onUse: _useItem),
            if (_mode != GameMode.campaign)
              Text(l.seedLabel(_seedCode(_seed)), style: theme.textTheme.labelSmall),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  if (!r.itemIds.contains('undo')) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: r.canUndo && !_finished ? r.undo : null,
                        icon: const Icon(Icons.undo),
                        label: Text(l.undo, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: HintButton(
                      daily: _mode == GameMode.daily,
                      used: _hints,
                      onPressed: !_finished ? _useHint : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: l.restart,
                    onPressed: !_finished ? _restart : null,
                    icon: const Icon(Icons.refresh),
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

/// Aviso rápido do tempo ganho no infinito ("+12 s"), que sobe e some.
class _BonusFlash extends StatelessWidget {
  const _BonusFlash({super.key, required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1600),
      builder: (context, t, child) => Opacity(
        opacity: t < 0.7 ? 1 : (1 - t) / 0.3,
        child: Transform.translate(offset: Offset(0, -8 * t), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Text(
          '+$seconds s',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
