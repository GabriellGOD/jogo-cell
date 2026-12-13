import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../games/game_types.dart';
import '../rewards/achievements.dart';
import '../rewards/economy.dart';
import '../rewards/pars.dart';
import '../scoring/score.dart';
import '../services/progress_service.dart';
import '../services/progression_service.dart';
import '../services/time_service.dart';
import '../services/wallet_service.dart';
import '../storage/key_value_store.dart';
import '../time/game_day.dart';

class LocalProgressionService extends ChangeNotifier implements ProgressionService {
  LocalProgressionService._(this._store, this._wallet, this._time, this._j);

  static const _key = 'progression.v1';

  /// Dias de presença guardados (o bastante para o mês atual e o anterior).
  static const _keepDays = 70;

  final KeyValueStore _store;
  final WalletService _wallet;
  final TimeService _time;
  final Map<String, Object?> _j;

  /// Relógio do aparelho (injetável para testes). Só decide qual dia
  /// mostrar e onde contar o progresso; prêmios conferem com [_time].
  DateTime Function() clock = gameNow;

  static LocalProgressionService load(
    KeyValueStore store, {
    required WalletService wallet,
    required TimeService time,
    ProgressService? progress,
  }) {
    final raw = store.getJson(_key);
    final j = raw is Map<String, Object?> ? Map.of(raw) : <String, Object?>{};
    final s = LocalProgressionService._(store, wallet, time, j);
    if (raw == null && progress != null) s._migrate(progress);
    return s;
  }

  /// Primeira vez com XP: dá a experiência do que o jogador já fez (fases
  /// vencidas e conquistas resgatadas). As patentes alcançadas assim não
  /// dão diamantes (as conquistas já deram).
  void _migrate(ProgressService progress) {
    var xp = 0;
    final xs = <String, Object?>{};
    for (final g in challengePuzzleGames) {
      final n = progress.completedStages(g);
      if (n == 0) continue;
      xs[g] = n;
      for (var s = 1; s <= n; s++) {
        xp += stageXp[stageDifficulty(s.clamp(1, trailLength)).index];
      }
    }
    final rewards = _store.getJson('rewards.v1');
    final claimed = rewards is Map ? (rewards['c'] as List?) ?? const [] : const [];
    for (final id in claimed) {
      final a = achievementById(id as String);
      if (a != null) xp += achievementXp(a);
    }
    _j['xp'] = xp;
    _j['xs'] = xs;
    _j['rk'] = rankForLevel(levelForXp(xp)).index;
    _store.setJson(_key, _j);
  }

  // --- acesso ao JSON ---
  Map<String, Object?> _map(Map<String, Object?> m, String k) =>
      Map.of((m[k] as Map?)?.cast<String, Object?>() ?? const {});
  List<String> _list(Map<String, Object?> m, String k) => [
    ...((m[k] as List?) ?? const []).cast<String>(),
  ];

  Future<void> _save() async {
    await _store.setJson(_key, _j);
    notifyListeners();
  }

  String get _today => dayKey(clock());
  String get _month => monthKey(clock());

  /// Contadores do dia (zera quando o dia muda).
  Map<String, Object?> get _day {
    final d = _map(_j, 'd');
    return d['day'] == _today ? d : {'day': _today};
  }

  Map<String, Object?> get _mon {
    final m = _map(_j, 'm');
    return m['month'] == _month ? m : {'month': _month};
  }

  static int _count(Map<String, Object?> period, String counter) {
    if (counter == ChallengeKind.games.name) return ((period['g'] as List?) ?? const []).length;
    return (((period['c'] as Map?) ?? const {})[counter] as int?) ?? 0;
  }

  static void _bump(Map<String, Object?> period, String counter, [int by = 1]) {
    final c = Map<String, Object?>.of((period['c'] as Map?)?.cast<String, Object?>() ?? const {});
    c[counter] = ((c[counter] as int?) ?? 0) + by;
    period['c'] = c;
  }

  static void _addGame(Map<String, Object?> period, String gameId) {
    final g = {...((period['g'] as List?) ?? const []).cast<String>()}..add(gameId);
    period['g'] = g.toList();
  }

  // --- XP ---

  @override
  int get xp => (_j['xp'] as int?) ?? 0;

  @override
  int get level => levelForXp(xp);

  @override
  RankDef get rank => rankForLevel(level);

  @override
  ({int into, int needed}) get levelProgress {
    final lv = level;
    if (lv >= maxLevel) return (into: xpForLevel(maxLevel), needed: xpForLevel(maxLevel));
    return (into: xp - xpToReach(lv), needed: xpForLevel(lv));
  }

  /// Soma XP e credita os diamantes das patentes novas. Não salva.
  Future<XpGain> _addXp(int amount) async {
    final before = level;
    _j['xp'] = xp + amount;
    final after = level;
    final reached = rankForLevel(after).index;
    final rewarded = (_j['rk'] as int?) ?? 0;
    final fresh = <RankDef>[];
    for (var i = rewarded + 1; i <= reached; i++) {
      final r = allRanks[i];
      fresh.add(r);
      await _wallet.addDiamonds(r.diamonds, reason: 'rank:$i');
    }
    if (reached > rewarded) _j['rk'] = reached;
    return XpGain(xp: amount, levelBefore: before, levelAfter: after, newRanks: fresh);
  }

  @override
  Future<XpGain> onResult(GameResult r, {int stars = 0}) async {
    final day = _day;
    final mon = _mon;
    final helped = r.boosts.isNotEmpty || r.hintsUsed > 0;
    final puzzle = !scoreGameIds.contains(r.gameId);
    var firstClear = false;
    var firstDaily = false;

    switch (r.mode) {
      case GameMode.campaign:
        if (r.level != null) {
          final stage = stageOf(r.difficulty, r.level!);
          final xs = _map(_j, 'xs');
          if (stage > ((xs[r.gameId] as int?) ?? 0)) {
            firstClear = true;
            xs[r.gameId] = stage;
            _j['xs'] = xs;
          }
        }
        for (final p in [day, mon]) {
          _bump(p, ChallengeKind.stages.name);
          _bump(p, 'stagesIn:${r.gameId}');
          if (stars >= 3) _bump(p, ChallengeKind.stars3.name);
          if (!helped) _bump(p, ChallengeKind.pure.name);
        }
      case GameMode.daily:
        final dg = {..._list(day, 'dg')};
        firstDaily = dg.add(r.gameId);
        day['dg'] = dg.toList();
        if (firstDaily) {
          _bump(day, ChallengeKind.dailies.name);
          _bump(mon, ChallengeKind.dailies.name);
        }
      case GameMode.endless:
        final k = puzzle ? ChallengeKind.endless.name : ChallengeKind.score.name;
        _bump(day, k);
        _bump(mon, k);
    }
    _addGame(day, r.gameId);
    _addGame(mon, r.gameId);

    final amount = resultXp(r, stars: stars, firstClear: firstClear, firstDaily: firstDaily);
    _bump(day, ChallengeKind.xp.name, amount);
    _bump(mon, ChallengeKind.xp.name, amount);
    _j['d'] = day;
    _j['m'] = mon;
    final gain = await _addXp(amount);
    await _save();
    return gain;
  }

  @override
  Future<XpGain> onAchievementClaimed(Achievement a) async {
    final mon = _mon;
    _bump(mon, ChallengeKind.achievements.name);
    _j['m'] = mon;
    final gain = await _addXp(achievementXp(a));
    await _save();
    return gain;
  }

  // --- Data confirmada ---

  /// Confere a data pela internet. `null` = pode seguir.
  Future<ClaimStatus?> _checkDate({bool monthOnly = false}) async {
    final real = await _time.trustedNow();
    if (real == null) return ClaimStatus.offline;
    final t = gameClock(real);
    // Perto da virada, um relógio com 1 ou 2 minutos de diferença não
    // deve receber o aviso de data errada.
    if (t.difference(clock()).abs() < const Duration(minutes: 2)) return null;
    final ok = monthOnly ? monthKey(t) == _month : dayKey(t) == _today;
    return ok ? null : ClaimStatus.wrongDate;
  }

  Future<ClaimResult> _give(Prize p, String reason) async {
    if (p.diamonds > 0) await _wallet.addDiamonds(p.diamonds, reason: reason);
    for (final e in p.items.entries) {
      await _wallet.addItem(e.key, amount: e.value, reason: reason);
    }
    final gain = await _addXp(p.xp);
    await _save();
    return ClaimResult(ClaimStatus.ok, prize: p, gain: gain);
  }

  // --- Calendário ---

  Set<String> get _present => {..._list(_j, 'p')};

  @override
  bool isPresent(String key) => _present.contains(key);

  @override
  int get presenceStreak {
    final p = _present;
    var d = DateTime.parse('${_today}T00:00:00Z');
    if (!p.contains(dayKey(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (p.contains(dayKey(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  @override
  Future<ClaimResult> checkIn() async {
    final today = _today;
    if (isPresent(today)) return const ClaimResult(ClaimStatus.already);
    final bad = await _checkDate();
    if (bad != null) return ClaimResult(bad);
    final cutoff = dayKey(clock().subtract(const Duration(days: _keepDays)));
    final p = _present.where((k) => k.compareTo(cutoff) >= 0).toList()
      ..add(today)
      ..sort();
    _j['p'] = p;
    final mon = _mon;
    _bump(mon, ChallengeKind.logins.name);
    _j['m'] = mon;
    return _give(loginPrize, 'login:$today');
  }

  List<String> _weekDays(DateTime monday) => [
    for (var i = 0; i < 7; i++) dayKey(mondayOf(monday).add(Duration(days: i))),
  ];

  @override
  bool weekChestReady(DateTime monday) => _weekDays(monday).every(isPresent);

  @override
  bool weekChestOpened(DateTime monday) => _list(_j, 'wk').contains(dayKey(mondayOf(monday)));

  @override
  Future<ClaimResult> openWeekChest(DateTime monday) async {
    final key = dayKey(mondayOf(monday));
    if (weekChestOpened(monday)) return const ClaimResult(ClaimStatus.already);
    if (!weekChestReady(monday)) return const ClaimResult(ClaimStatus.notReady);
    final wk = _list(_j, 'wk')..add(key);
    _j['wk'] = wk.length > 20 ? wk.sublist(wk.length - 20) : wk;
    return _give(weekChestPrize(key), 'week:$key');
  }

  @override
  bool monthChestReady(String month) {
    final y = int.parse(month.substring(0, 4));
    final m = int.parse(month.substring(5, 7));
    for (var d = 1; d <= daysInMonth(y, m); d++) {
      if (!isPresent('$month-${d.toString().padLeft(2, '0')}')) return false;
    }
    return true;
  }

  @override
  bool monthChestOpened(String month) => _list(_j, 'mc').contains(month);

  @override
  Future<ClaimResult> openMonthChest(String month) async {
    if (monthChestOpened(month)) return const ClaimResult(ClaimStatus.already);
    if (!monthChestReady(month)) return const ClaimResult(ClaimStatus.notReady);
    final mc = _list(_j, 'mc')..add(month);
    _j['mc'] = mc.length > 12 ? mc.sublist(mc.length - 12) : mc;
    return _give(monthChestPrize(month), 'monthchest:$month');
  }

  // --- Desafios ---

  @override
  List<ChallengeState> daily() {
    final d = _day;
    final cl = _list(d, 'cl');
    return [
      for (final (i, c) in dailyChallengesFor(_today).indexed)
        ChallengeState(c, min(c.target, _count(d, c.counter)), cl.contains('$i')),
    ];
  }

  @override
  bool get dailyTrioClaimed => _day['trio'] == true;

  @override
  Future<ClaimResult> claimDaily(int index) async {
    final s = daily()[index];
    if (s.claimed) return const ClaimResult(ClaimStatus.already);
    if (!s.done) return const ClaimResult(ClaimStatus.notReady);
    final bad = await _checkDate();
    if (bad != null) return ClaimResult(bad);
    final d = _day;
    d['cl'] = _list(d, 'cl')..add('$index');
    _j['d'] = d;
    return _give(s.challenge.prize, 'dch:$_today:$index');
  }

  @override
  Future<ClaimResult> claimDailyTrio() async {
    if (dailyTrioClaimed) return const ClaimResult(ClaimStatus.already);
    if (!daily().every((s) => s.claimed)) return const ClaimResult(ClaimStatus.notReady);
    final bad = await _checkDate();
    if (bad != null) return ClaimResult(bad);
    final d = _day..['trio'] = true;
    _j['d'] = d;
    final mon = _mon;
    _bump(mon, ChallengeKind.trios.name);
    _j['m'] = mon;
    return _give(dailyTrioPrize, 'dtrio:$_today');
  }

  @override
  List<ChallengeState> monthly() {
    final m = _mon;
    final cl = _list(m, 'cl');
    return [
      for (final (i, c) in monthlyChallengesFor(_month).indexed)
        ChallengeState(c, min(c.target, _count(m, c.counter)), cl.contains('$i')),
    ];
  }

  @override
  bool get monthlyAllClaimed => _mon['all'] == true;

  @override
  Future<ClaimResult> claimMonthly(int index) async {
    final s = monthly()[index];
    if (s.claimed) return const ClaimResult(ClaimStatus.already);
    if (!s.done) return const ClaimResult(ClaimStatus.notReady);
    final bad = await _checkDate(monthOnly: true);
    if (bad != null) return ClaimResult(bad);
    final m = _mon;
    m['cl'] = _list(m, 'cl')..add('$index');
    _j['m'] = m;
    return _give(s.challenge.prize, 'mch:$_month:$index');
  }

  @override
  Future<ClaimResult> claimMonthlyAll() async {
    if (monthlyAllClaimed) return const ClaimResult(ClaimStatus.already);
    if (!monthly().every((s) => s.claimed)) return const ClaimResult(ClaimStatus.notReady);
    final bad = await _checkDate(monthOnly: true);
    if (bad != null) return ClaimResult(bad);
    final m = _mon..['all'] = true;
    _j['m'] = m;
    return _give(monthlyAllPrize(_month), 'mall:$_month');
  }

  @override
  int get pending {
    var n = isPresent(_today) ? 0 : 1;
    final d = daily();
    n += d.where((s) => s.done && !s.claimed).length;
    if (!dailyTrioClaimed && d.every((s) => s.claimed)) n++;
    final m = monthly();
    n += m.where((s) => s.done && !s.claimed).length;
    if (!monthlyAllClaimed && m.every((s) => s.claimed)) n++;
    final now = clock();
    for (final w in [mondayOf(now), mondayOf(now).subtract(const Duration(days: 7))]) {
      if (weekChestReady(w) && !weekChestOpened(w)) n++;
    }
    final prevMonth = monthKey(DateTime.utc(now.toUtc().year, now.toUtc().month, 0));
    for (final mk in [_month, prevMonth]) {
      if (monthChestReady(mk) && !monthChestOpened(mk)) n++;
    }
    return n;
  }
}
