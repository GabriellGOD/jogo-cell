import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/demo/demo_rankings.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/local/local_rewards_service.dart';
import 'package:jogo_cell/core/rewards/economy.dart';
import 'package:jogo_cell/core/scoring/race_time.dart';
import 'package:jogo_cell/core/scoring/score.dart';
import 'package:jogo_cell/core/services/leaderboard_service.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/features/profile/achievements_screen.dart';
import 'package:jogo_cell/features/profile/avatar_picker_screen.dart';
import 'package:jogo_cell/features/rankings/rankings_screen.dart';
import 'package:jogo_cell/games/catalog.dart';
import 'package:material_ui/material_ui.dart';

GameResult _res(
  String game, {
  GameMode mode = GameMode.campaign,
  int score = 100,
  int ms = 30000,
  int level = 1,
  Difficulty d = Difficulty.easy,
  List<String> boosts = const [],
  String? variant,
}) => GameResult(
  gameId: game,
  mode: mode,
  difficulty: d,
  score: score,
  moves: 10,
  duration: Duration(milliseconds: ms),
  finishedAt: DateTime.utc(2026, 12, 6, 12),
  level: mode == GameMode.campaign ? level : null,
  boosts: boosts,
  variant: variant,
);

void main() {
  group('tempo em milissegundos (BUG-005)', () {
    test('formata com 3 casas, sem arredondar', () {
      expect(formatRaceMs(83456), '1:23.456');
      expect(formatRaceMs(5), '0:00.005');
      expect(formatRaceMs(3723004), '1:02:03.004');
      expect(formatRaceTime(const Duration(microseconds: 1999999)), '0:01.999');
    });

    test('msPrecise corta microssegundos (o guardado é igual ao medido)', () {
      final d = msPrecise(const Duration(microseconds: 12345678));
      expect(d.inMilliseconds, 12345);
      expect(d.inMicroseconds, 12345000);
    });

    test('ranking de tempo diferencia milissegundos e sobrevive ao salvar', () {
      final a = _res('trama', ms: 61001);
      final b = _res('trama', ms: 61000);
      final list = [a, b]..sort(compareTimes);
      expect(list.first.durationMs, 61000);
      final back = GameResult.fromJson(a.toJson());
      expect(back.durationMs, 61001);
      expect(compareTimes(back, a), 0);
    });

    test('ranking local ordena por tempo quando pedido', () async {
      final s = await Services.local(store: MemoryStore());
      await s.leaderboards.submit(_res('trama', mode: GameMode.daily, ms: 90500, score: 900));
      await s.leaderboards.submit(_res('trama', mode: GameMode.daily, ms: 90499, score: 100));
      final byTime = s.leaderboards.query(
        const LeaderboardQuery(period: LeaderboardPeriod.allTime, metric: LeaderboardMetric.time),
      );
      expect(byTime.first.result.durationMs, 90499);
      final byScore = s.leaderboards.query(
        const LeaderboardQuery(period: LeaderboardPeriod.allTime),
      );
      expect(byScore.first.result.score, 900);
    });
  });

  group('rankings de demonstração (MEL-006)', () {
    test('jogadores fictícios com apelidos únicos e ícones válidos', () {
      expect(demoPlayers, hasLength(demoPlayerCount));
      expect(demoPlayers.map((p) => p.nickname.toLowerCase()).toSet(), hasLength(demoPlayerCount));
      for (final p in demoPlayers) {
        expect(avatarExists(p.avatarId), isTrue);
        expect(p.nickname.length, inInclusiveRange(3, 16));
      }
    });

    test('quadros determinísticos, ordenados e com posição/meta', () {
      final now = DateTime.utc(2026, 12, 6, 15);
      for (final g in gameCatalog) {
        for (final k in DemoBoardKind.values) {
          final b1 = demoBoard(gameId: g.manifest.id, kind: k, now: now);
          final b2 = demoBoard(gameId: g.manifest.id, kind: k, now: now);
          expect(b1.entries.map((e) => e.value), b2.entries.map((e) => e.value));
          expect(b1.entries, isNotEmpty, reason: g.manifest.id);
          for (var i = 1; i < b1.entries.length; i++) {
            final a = b1.entries[i - 1].value, b = b1.entries[i].value;
            expect(b1.byTime ? a <= b : a >= b, isTrue);
          }
        }
      }
      final t = demoBoard(gameId: 'trama', kind: DemoBoardKind.daily, now: now);
      expect(t.byTime, isTrue);
      expect(t.rankOf(1), 1);
      expect(t.nextTarget(1), isNull);
      final last = t.entries.last.value + 1;
      expect(t.rankOf(last), t.entries.length + 1);
      expect(t.nextTarget(last), same(t.entries.last));
      // O diário muda de um dia para o outro.
      final other = demoBoard(
        gameId: 'trama',
        kind: DemoBoardKind.daily,
        now: now.add(const Duration(days: 1)),
      );
      expect(
        other.entries.first.value == t.entries.first.value &&
            other.entries.length == t.entries.length,
        isFalse,
      );
    });

    test('nada fictício entra nos resultados reais', () async {
      final s = await Services.local(store: MemoryStore());
      demoBoard(gameId: 'trama', kind: DemoBoardKind.records, now: DateTime.now());
      expect(
        s.leaderboards.query(const LeaderboardQuery(period: LeaderboardPeriod.allTime)),
        isEmpty,
      );
    });
  });

  group('ícones e conquistas (MEL-008/009)', () {
    test('ids únicos; ícones de conquista são dados por alguma conquista', () {
      expect(avatarCatalog.map((a) => a.id).toSet(), hasLength(avatarCatalog.length));
      expect(avatarCatalog.length, greaterThanOrEqualTo(150));
      expect(allAchievements.map((a) => a.id).toSet(), hasLength(allAchievements.length));
      final given = {for (final a in allAchievements) ?a.reward.avatarId};
      for (final id in given) {
        expect(avatarById(id).id, id);
        expect(avatarById(id).source, AvatarSource.achievement, reason: id);
      }
      for (final a in avatarCatalog.where((a) => a.source == AvatarSource.achievement)) {
        expect(given, contains(a.id));
      }
      for (final a in avatarCatalog.where((a) => a.source == AvatarSource.shop)) {
        expect(a.price, greaterThan(0));
      }
    });

    test('partidas desbloqueiam, resgate paga uma vez só', () async {
      final s = await Services.local(store: MemoryStore());
      final start = s.wallet.diamonds;
      await s.progress.record(_res('trama'), stars: 3);
      final r = await s.rewards.onResult(_res('trama'), stars: 3);
      expect(r.unlocked.map((a) => a.id), contains('trama:first'));
      expect(s.rewards.isUnlocked('trama:first'), isTrue);
      expect(s.rewards.claimable, greaterThan(0));
      final reward = await s.rewards.claim('trama:first');
      expect(reward!.diamonds, tierDiamonds[AchTier.bronze.index]);
      expect(s.wallet.diamonds, start + reward.diamonds);
      expect(await s.rewards.claim('trama:first'), isNull);
      expect(s.wallet.diamonds, start + reward.diamonds);
    });

    test('prêmio a cada 10 fases só na primeira vez; derrota zera a sequência', () async {
      final s = await Services.local(store: MemoryStore());
      final before = s.wallet.diamonds;
      final r1 = await s.rewards.onResult(_res('saida', level: 10), stars: 2);
      expect(r1.milestoneDiamonds, stageMilestoneDiamonds);
      expect(r1.milestoneStage, 10);
      final r2 = await s.rewards.onResult(_res('saida', level: 10), stars: 2);
      expect(r2.milestoneDiamonds, 0);
      expect(s.wallet.diamonds, before + stageMilestoneDiamonds);
      expect(s.rewards.context.game('saida').streak, 2);
      await s.rewards.onFailure('saida');
      expect(s.rewards.context.game('saida').streak, 0);
      expect(s.rewards.context.game('saida').bestStreak, 2);
    });

    test('recorde pessoal dá diamantes no máximo uma vez por dia', () async {
      final s = await Services.local(store: MemoryStore());
      final rw = s.rewards as LocalRewardsService;
      rw.clock = () => DateTime.utc(2026, 12, 6, 12);
      final base = s.wallet.diamonds;
      await rw.onResult(_res('funde', mode: GameMode.endless, score: 1000, variant: 'dobro:4'));
      final a = await rw.onResult(
        _res('funde', mode: GameMode.endless, score: 2000, variant: 'dobro:4'),
      );
      final b = await rw.onResult(
        _res('funde', mode: GameMode.endless, score: 3000, variant: 'dobro:4'),
      );
      expect(a.recordDiamonds, recordDiamonds);
      expect(b.recordDiamonds, 0);
      expect(s.wallet.diamonds, base + recordDiamonds);
      rw.clock = () => DateTime.utc(2026, 12, 7, 12);
      final c = await rw.onResult(
        _res('funde', mode: GameMode.endless, score: 4000, variant: 'dobro:4'),
      );
      expect(c.recordDiamonds, recordDiamonds);
    });

    test('diário conta uma vez por jogo por dia; secreta sem ajuda', () async {
      final s = await Services.local(store: MemoryStore());
      await s.rewards.onResult(_res('pinos', mode: GameMode.daily, ms: 50000));
      await s.rewards.onResult(_res('pinos', mode: GameMode.daily, ms: 40000));
      final g = s.rewards.context.game('pinos');
      expect(g.dailies, 1);
      expect(g.bestDailyMs, 40000);
      expect(s.rewards.context.dailyDays, 1);
      expect(s.rewards.isUnlocked('secret:secretPure'), isTrue);
    });

    test('comprar e usar ícone da loja; ícone de conquista não se compra', () async {
      final s = await Services.local(store: MemoryStore());
      await s.wallet.addDiamonds(1000, reason: 'test');
      final shop = avatarCatalog.firstWhere((a) => a.source == AvatarSource.shop);
      final ach = avatarCatalog.firstWhere((a) => a.source == AvatarSource.achievement);
      final before = s.wallet.diamonds;
      expect(await s.rewards.buyAvatar(shop), isTrue);
      expect(s.wallet.diamonds, before - shop.price);
      await s.rewards.selectAvatar(shop.id);
      expect(s.rewards.avatarId, shop.id);
      expect(await s.rewards.buyAvatar(ach), isFalse);
      await s.rewards.selectAvatar(ach.id);
      expect(s.rewards.avatarId, shop.id);
    });

    test('tudo fica salvo no aparelho', () async {
      final store = MemoryStore();
      final s = await Services.local(store: store);
      await s.rewards.onResult(_res('trama'), stars: 3);
      await s.rewards.claim('trama:first');
      await s.rewards.selectAvatar('cat');
      final again = await Services.local(store: store);
      expect(again.rewards.isClaimed('trama:first'), isTrue);
      expect(again.rewards.avatarId, 'cat');
      expect(again.rewards.context.game('trama').plays, 1);
    });
  });

  group('telas', () {
    Future<Services> pump(WidgetTester tester, Widget home) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('pt')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final s = await Services.local(store: MemoryStore());
      await s.identity.claim('Gabriel');
      await tester.pumpWidget(HubApp(services: s));
      await tester.pumpAndSettle();
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(MaterialPageRoute<void>(builder: (_) => home));
      await tester.pumpAndSettle();
      return s;
    }

    testWidgets('ranking de demonstração mostra a posição real do jogador', (tester) async {
      final s = await pump(tester, const RankingsScreen(initialGameId: 'trama'));
      expect(find.textContaining('jogadores fictícios'), findsOneWidget);
      expect(find.textContaining('ainda não está neste quadro'), findsOneWidget);
      await tester.runAsync(
        () => s.leaderboards.submit(
          _res('trama', mode: GameMode.daily, ms: 1000).copyForTest(DateTime.now().toUtc()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Sua posição: #1'), findsOneWidget);
      expect(find.text('Gabriel (Você)'), findsOneWidget);
      expect(find.text('0:01.000'), findsWidgets);
    });

    testWidgets('conquistas e ícones abrem', (tester) async {
      await pump(tester, const AchievementsScreen());
      expect(find.textContaining('desbloqueadas'), findsOneWidget);
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.pop();
      await tester.pumpAndSettle();
      nav.push(MaterialPageRoute<void>(builder: (_) => const AvatarPickerScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Animais'), findsOneWidget);
    });
  });
}

extension on GameResult {
  GameResult copyForTest(DateTime at) => GameResult(
    gameId: gameId,
    mode: mode,
    difficulty: difficulty,
    score: score,
    moves: moves,
    duration: duration,
    finishedAt: at,
    level: level,
  );
}
