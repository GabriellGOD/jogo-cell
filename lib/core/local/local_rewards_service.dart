import 'package:material_ui/material_ui.dart';

import '../games/game_types.dart';
import '../rewards/economy.dart';
import '../rewards/pars.dart';
import '../scoring/score.dart';
import '../services/identity_service.dart';
import '../services/progress_service.dart';
import '../services/progression_service.dart';
import '../services/rewards_service.dart';
import '../services/wallet_service.dart';
import '../storage/key_value_store.dart';
import '../time/game_day.dart';

class LocalRewardsService extends ChangeNotifier implements RewardsService {
  LocalRewardsService._(
    this._store,
    this._wallet,
    this._progress,
    this._identity,
    this._progression,
    this._j,
  ) {
    for (final e in ((_j['g'] as Map<String, Object?>?) ?? const {}).entries) {
      _games[e.key] = GameStats(e.value as Map<String, Object?>?);
    }
  }

  static const _key = 'rewards.v1';

  final KeyValueStore _store;
  final WalletService _wallet;
  final ProgressService _progress;
  final IdentityService _identity;
  final ProgressionService? _progression;
  final Map<String, Object?> _j;
  final Map<String, GameStats> _games = {};

  /// Relógio injetável para testes.
  DateTime Function() clock = DateTime.now;

  /// Tamanho da trilha de cada jogo (vem do catálogo).
  int Function(String gameId) trailLengthOf = (_) => trailLength;

  static LocalRewardsService load(
    KeyValueStore store, {
    required WalletService wallet,
    required ProgressService progress,
    required IdentityService identity,
    ProgressionService? progression,
  }) {
    final j = store.getJson(_key);
    return LocalRewardsService._(
      store,
      wallet,
      progress,
      identity,
      progression,
      j is Map<String, Object?> ? Map.of(j) : <String, Object?>{},
    );
  }

  // --- acesso ao JSON ---
  Set<String> _set(String k) => {...((_j[k] as List?) ?? const []).cast<String>()};
  Map<String, Object?> _map(String k) => Map.of((_j[k] as Map<String, Object?>?) ?? const {});
  int _int(String k) => (_j[k] as int?) ?? 0;

  Future<void> _save() async {
    _j['g'] = {for (final e in _games.entries) e.key: e.value.toJson()};
    await _store.setJson(_key, _j);
    notifyListeners();
  }

  @override
  AchContext get context => AchContext(
    games: _games,
    stagesDone: _progress.completedStages,
    trailLength: trailLengthOf,
    dailyDays: _int('dd'),
    dailyFullDays: _int('df'),
    ownedAvatars: ownedAvatarCount,
    claimed: _set('c').length,
    flags: _set('f'),
  );

  /// Marca como desbloqueadas as conquistas cumpridas; devolve as novas.
  List<Achievement> _check() {
    final ctx = context;
    final unlocked = _map('u');
    final fresh = <Achievement>[];
    final now = clock().toUtc().toIso8601String();
    for (final a in allAchievements) {
      if (unlocked.containsKey(a.id) || !ctx.done(a)) continue;
      unlocked[a.id] = now;
      fresh.add(a);
    }
    if (fresh.isNotEmpty) _j['u'] = unlocked;
    return fresh;
  }

  @override
  Future<ResultRewards> onResult(GameResult r, {int stars = 0}) async {
    final now = clock();
    final today = dayKey(gameClock(now));
    final g = _games.putIfAbsent(r.gameId, GameStats.new);
    final puzzle = !scoreGameIds.contains(r.gameId);
    final helped = r.boosts.isNotEmpty || r.hintsUsed > 0;
    final flags = _set('f');
    g.plays++;

    // Desafio diário: conta uma vez por jogo por dia.
    if (r.mode == GameMode.daily) {
      final td = _map('td');
      final games = td['day'] == today
          ? {...((td['games'] as List?) ?? const []).cast<String>()}
          : <String>{};
      if (games.add(r.gameId)) {
        g.dailies++;
        if (games.length == 1) _j['dd'] = _int('dd') + 1;
        if (achGameIds.every(games.contains)) _j['df'] = _int('df') + 1;
      }
      _j['td'] = {'day': today, 'games': games.toList()};
      if (puzzle && (g.bestDailyMs == 0 || r.durationMs < g.bestDailyMs)) {
        g.bestDailyMs = r.durationMs;
      }
      if (!helped) flags.add(AchKind.secretPure.name);
    }

    // Trilha: sequência, fases perfeitas e prêmio a cada 10 fases.
    var milestone = 0;
    int? milestoneStage;
    if (r.mode == GameMode.campaign) {
      g.streak++;
      if (g.streak > g.bestStreak) g.bestStreak = g.streak;
      if (stars >= 3 && !r.boosts.any((b) => b.startsWith('hint')) && r.hintsUsed == 0) g.perfect++;
      if (r.level != null) {
        final stage = stageOf(r.difficulty, r.level!);
        final claimed = _set('ms');
        if (stage % stageMilestoneEvery == 0 && claimed.add('${r.gameId}:$stage')) {
          _j['ms'] = claimed.toList();
          milestone = stageMilestoneDiamonds;
          milestoneStage = stage;
          await _wallet.addDiamonds(milestone, reason: 'stage:${r.gameId}:$stage');
        }
        if (r.durationMs < 5000 && stage >= 10) flags.add(AchKind.secretFlash.name);
      }
    }

    // Recorde pessoal: infinito (jogos de fases) ou qualquer partida
    // (jogos de pontuação). Prêmio no máximo uma vez por dia por jogo.
    var record = 0;
    if (!puzzle || r.mode == GameMode.endless) {
      if (r.score > g.bestScore) {
        final rb = _map('rb');
        if (g.bestScore > 0 && rb[r.gameId] != today) {
          rb[r.gameId] = today;
          _j['rb'] = rb;
          record = recordDiamonds;
          await _wallet.addDiamonds(record, reason: 'record:${r.gameId}:$today');
        }
        g.bestScore = r.score;
      }
    }

    // Secretas.
    final hour = now.toLocal().hour;
    if (hour < 5) flags.add(AchKind.secretOwl.name);
    if (r.score % 1000 == 777) flags.add(AchKind.secretLucky.name);
    if (r.boosts.any((b) => b.startsWith('revive'))) flags.add(AchKind.secretComeback.name);
    if (now.difference(_identity.profile.createdAt).inDays >= 365) {
      flags.add(AchKind.secretBirthday.name);
    }
    _j['f'] = flags.toList();

    final unlocked = _check();
    await _save();
    final gain = await _progression?.onResult(r, stars: stars);
    return ResultRewards(
      gain: gain,
      unlocked: unlocked,
      recordDiamonds: record,
      milestoneDiamonds: milestone,
      milestoneStage: milestoneStage,
    );
  }

  @override
  Future<void> onFailure(String gameId) async {
    final g = _games[gameId];
    if (g == null || g.streak == 0) return;
    g.streak = 0;
    await _save();
  }

  @override
  bool isUnlocked(String id) => _map('u').containsKey(id);

  @override
  bool isClaimed(String id) => _set('c').contains(id);

  @override
  int get claimable {
    final c = _set('c');
    return _map('u').keys.where((k) => !c.contains(k) && achievementById(k) != null).length;
  }

  @override
  Future<AchReward?> claim(String id) async {
    final a = achievementById(id);
    final claimed = _set('c');
    if (a == null || !isUnlocked(id) || claimed.contains(id)) return null;
    claimed.add(id);
    _j['c'] = claimed.toList();
    final r = a.reward;
    if (r.diamonds > 0) await _wallet.addDiamonds(r.diamonds, reason: 'ach:$id');
    if (r.itemId != null && r.items > 0) {
      await _wallet.addItem(r.itemId!, amount: r.items, reason: 'ach:$id');
    }
    if (r.avatarId != null) _j['o'] = (_set('o')..add(r.avatarId!)).toList();
    if (r.titleId != null) _j['tt'] = (_set('tt')..add(r.titleId!)).toList();
    _check();
    await _save();
    await _progression?.onAchievementClaimed(a);
    return r;
  }

  @override
  String get avatarId {
    final id = _j['av'] as String?;
    return id != null && avatarExists(id) && ownsAvatar(id) ? id : defaultAvatarId;
  }

  @override
  bool ownsAvatar(String id) =>
      avatarById(id).id == id &&
      (avatarById(id).source == AvatarSource.free || _set('o').contains(id));

  @override
  int get ownedAvatarCount => avatarCatalog.where((a) => ownsAvatar(a.id)).length;

  @override
  Future<void> selectAvatar(String id) async {
    if (!ownsAvatar(id)) return;
    _j['av'] = id;
    await _save();
  }

  @override
  Future<bool> buyAvatar(AvatarDef a) async {
    if (a.source != AvatarSource.shop || ownsAvatar(a.id)) return false;
    if (!await _wallet.spendDiamonds(a.price, reason: 'avatar:${a.id}')) return false;
    _j['o'] = (_set('o')..add(a.id)).toList();
    _check();
    await _save();
    return true;
  }

  @override
  String? get titleId {
    final t = _j['t'] as String?;
    return t != null && titles.contains(t) ? t : null;
  }

  @override
  Set<String> get titles => _set('tt');

  @override
  Future<void> selectTitle(String? id) async {
    if (id != null && !titles.contains(id)) return;
    _j['t'] = id;
    await _save();
  }
}
