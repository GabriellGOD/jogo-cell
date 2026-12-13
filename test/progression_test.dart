import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/local/local_progress_service.dart';
import 'package:jogo_cell/core/local/local_progression_service.dart';
import 'package:jogo_cell/core/local/local_wallet_service.dart';
import 'package:jogo_cell/core/rewards/economy.dart';
import 'package:jogo_cell/core/scoring/score.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/app/l10n.dart';
import 'package:jogo_cell/features/progression/calendar_screen.dart';
import 'package:jogo_cell/features/progression/ranks_screen.dart';
import 'package:jogo_cell/games/catalog.dart';
import 'package:material_ui/material_ui.dart';

GameResult _res(
  String game, {
  GameMode mode = GameMode.campaign,
  int score = 100,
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
  duration: const Duration(seconds: 30),
  finishedAt: DateTime.utc(2026, 12, 6, 12),
  level: mode == GameMode.campaign ? level : null,
  boosts: boosts,
  variant: variant,
);

/// Serviço com relógio do aparelho e hora da internet controláveis.
class _Rig {
  _Rig({DateTime? at}) : device = at ?? DateTime.utc(2026, 12, 7, 12) {
    trusted = device;
    wallet = LocalWalletService.load(store);
    p = LocalProgressionService.load(store, wallet: wallet, time: FixedTimeService(() => trusted))
      ..clock = () => device;
  }

  final store = MemoryStore();
  DateTime device;
  DateTime? trusted;
  late final LocalWalletService wallet;
  late final LocalProgressionService p;

  void advance(int days) {
    device = device.add(Duration(days: days));
    trusted = device;
  }
}

void main() {
  group('XP e níveis', () {
    test('curva: nível sai do XP total e volta igual', () {
      expect(levelForXp(0), 1);
      expect(levelForXp(99), 1);
      expect(levelForXp(100), 2);
      expect(levelForXp(219), 2);
      expect(levelForXp(220), 3);
      for (var lv = 1; lv <= maxLevel; lv++) {
        expect(levelForXp(xpToReach(lv)), lv);
        if (lv > 1) expect(levelForXp(xpToReach(lv) - 1), lv - 1);
      }
      expect(levelForXp(1 << 30), maxLevel);
      expect(xpToReach(maxLevel), 413920);
    });

    test('XP por partida: dificuldade, estrelas, repetição, diário e pontos', () {
      expect(resultXp(_res('trama'), stars: 1, firstClear: true), 10);
      expect(resultXp(_res('trama'), stars: 3, firstClear: true), 13);
      expect(resultXp(_res('trama', d: Difficulty.competitive), stars: 3, firstClear: true), 52);
      expect(resultXp(_res('trama'), stars: 3), replayXp);
      final daily = _res('trama', mode: GameMode.daily);
      expect(resultXp(daily, firstDaily: true), 50);
      expect(resultXp(_res('trama', mode: GameMode.daily, boosts: ['hint']), firstDaily: true), 40);
      expect(resultXp(daily), 0);
      final top = _res('trama', mode: GameMode.endless, score: 1 << 20);
      expect(resultXp(top), playBaseXp + endlessXpMax);
      expect(resultXp(_res('funde', mode: GameMode.endless, score: 0, variant: 'dobro:5')), 5);
    });

    test('patentes: 76, níveis crescentes, final no nível máximo', () {
      expect(allRanks, hasLength(finalRank + 1));
      expect(allRanks.first.minLevel, 1);
      expect(allRanks.last.minLevel, maxLevel);
      for (var i = 1; i < allRanks.length; i++) {
        expect(allRanks[i].minLevel, greaterThan(allRanks[i - 1].minLevel));
      }
      expect(rankForLevel(1).index, 0);
      expect(rankForLevel(maxLevel).isFinal, isTrue);
      for (final names in rankNameTable.values) {
        expect(names, hasLength(rankNames + 1));
      }
      expect(rankName(allRanks[4], 'pt'), 'Aprendiz II');
      expect(rankName(allRanks.last, 'pt'), 'Massivo');
    });
  });

  group('desafios', () {
    test('diários: 3, tipos diferentes, iguais para todos no mesmo dia', () {
      for (var d = 0; d < 60; d++) {
        final key = dayKey(DateTime.utc(2026, 12).add(Duration(days: d)));
        final a = dailyChallengesFor(key);
        expect(a, hasLength(3));
        expect(a.map((c) => c.kind).toSet(), hasLength(3));
        expect(a.map((c) => c.tier), [0, 1, 2]);
        final b = dailyChallengesFor(key);
        expect(b.map((c) => c.counter), a.map((c) => c.counter));
      }
    });

    test('mensais: 4 tipos diferentes', () {
      final m = monthlyChallengesFor('2026-12');
      expect(m, hasLength(4));
      expect(m.map((c) => c.kind).toSet(), hasLength(4));
    });
  });

  group('serviço de progressão', () {
    test('fase nova dá XP uma vez; repetir dá pouco; conta nos desafios', () async {
      final r = _Rig();
      final g1 = await r.p.onResult(_res('trama', level: 1), stars: 3);
      expect(g1.xp, 13);
      final g2 = await r.p.onResult(_res('trama', level: 1), stars: 3);
      expect(g2.xp, replayXp);
      await r.p.onResult(_res('saida', level: 1), stars: 1);
      expect(r.p.xp, 13 + replayXp + 10);
      final stages = r.p.daily().where((s) => s.challenge.kind == ChallengeKind.stages);
      for (final s in stages) {
        expect(s.progress, 3.clamp(0, s.challenge.target));
      }
      // No dia seguinte os contadores do dia zeram (o mês continua).
      r.advance(1);
      for (final s in r.p.daily()) {
        if (s.challenge.kind != ChallengeKind.xp) expect(s.progress, 0);
      }
    });

    test('patente nova credita diamantes', () async {
      final r = _Rig();
      final before = r.wallet.diamonds;
      // 3 fases massivas com 3 estrelas = 156 XP: nível 2 (Novato II).
      for (var i = 1; i <= 3; i++) {
        await r.p.onResult(_res('trama', level: i, d: Difficulty.competitive), stars: 3);
      }
      expect(r.p.level, 2);
      expect(r.p.rank.index, 1);
      expect(r.wallet.diamonds - before, rankGradeDiamonds);
    });

    test('presença: sem internet não dá; data errada não dá; certo dá uma vez', () async {
      final r = _Rig();
      final before = r.wallet.diamonds;
      r.trusted = null;
      expect((await r.p.checkIn()).status, ClaimStatus.offline);
      r.trusted = r.device.add(const Duration(days: 3));
      expect((await r.p.checkIn()).status, ClaimStatus.wrongDate);
      r.trusted = r.device;
      final ok = await r.p.checkIn();
      expect(ok.status, ClaimStatus.ok);
      expect(r.wallet.diamonds - before, loginPrize.diamonds);
      expect(r.p.xp, loginPrize.xp);
      expect((await r.p.checkIn()).status, ClaimStatus.already);
      expect(r.p.isPresent(dayKey(r.device)), isTrue);
    });

    test('mudar a data do aparelho não marca outros dias', () async {
      final r = _Rig();
      await r.p.checkIn();
      // Joga o relógio do aparelho para amanhã, mas a internet diz hoje.
      r.device = r.device.add(const Duration(days: 1));
      expect((await r.p.checkIn()).status, ClaimStatus.wrongDate);
      expect(r.p.presenceStreak, 1);
    });

    test('baú da semana: 7 dias de seg. a dom.', () async {
      final r = _Rig(at: DateTime.utc(2026, 12, 7, 12)); // segunda
      final monday = mondayOf(r.device);
      for (var i = 0; i < 7; i++) {
        expect(r.p.weekChestReady(monday), isFalse);
        expect((await r.p.checkIn()).ok, isTrue);
        if (i < 6) r.advance(1);
      }
      expect(r.p.presenceStreak, 7);
      expect(r.p.weekChestReady(monday), isTrue);
      expect(r.p.pending, greaterThan(0));
      final items =
          r.wallet.items('reveal') +
          r.wallet.items('undo') +
          r.wallet.items('hammer') +
          r.wallet.items('shuffle') +
          r.wallet.items('bomb');
      final open = await r.p.openWeekChest(monday);
      expect(open.ok, isTrue);
      expect(open.prize!.itemCount, weekChestItems);
      final after =
          r.wallet.items('reveal') +
          r.wallet.items('undo') +
          r.wallet.items('hammer') +
          r.wallet.items('shuffle') +
          r.wallet.items('bomb');
      expect(after - items, weekChestItems);
      expect((await r.p.openWeekChest(monday)).status, ClaimStatus.already);
    });

    test('faltou um dia: baú da semana não abre', () async {
      final r = _Rig(at: DateTime.utc(2026, 12, 7, 12));
      final monday = mondayOf(r.device);
      for (var i = 0; i < 7; i++) {
        if (i != 3) await r.p.checkIn();
        r.advance(1);
      }
      expect((await r.p.openWeekChest(monday)).status, ClaimStatus.notReady);
    });

    test('desafio diário: só pega cumprido e com a data confirmada; bônus dos 3', () async {
      final r = _Rig();
      final first = r.p.daily().first;
      expect((await r.p.claimDaily(0)).status, ClaimStatus.notReady);
      // Cumpre tudo de uma vez: muitas partidas variadas.
      for (var i = 1; i <= 15; i++) {
        for (final g in challengePuzzleGames) {
          await r.p.onResult(_res(g, level: i, d: Difficulty.competitive), stars: 3);
        }
      }
      for (final g in gameCatalog) {
        await r.p.onResult(_res(g.manifest.id, mode: GameMode.daily));
        await r.p.onResult(_res(g.manifest.id, mode: GameMode.endless, variant: 'dobro:5'));
        await r.p.onResult(_res(g.manifest.id, mode: GameMode.endless, variant: 'dobro:5'));
      }
      expect(r.p.daily().every((s) => s.done), isTrue);
      r.trusted = null;
      expect((await r.p.claimDaily(0)).status, ClaimStatus.offline);
      r.trusted = r.device;
      final c = await r.p.claimDaily(0);
      expect(c.ok, isTrue);
      expect(c.prize!.xp, first.challenge.prize.xp);
      expect((await r.p.claimDailyTrio()).status, ClaimStatus.notReady);
      await r.p.claimDaily(1);
      await r.p.claimDaily(2);
      final before = r.wallet.diamonds;
      expect((await r.p.claimDailyTrio()).ok, isTrue);
      expect(r.wallet.diamonds - before, greaterThanOrEqualTo(dailyTrioPrize.diamonds));
      expect(r.p.dailyTrioClaimed, isTrue);
    });

    test('primeira vez: XP do que já foi feito, sem diamantes de patente', () async {
      final store = MemoryStore();
      final progress = LocalProgressService.load(store);
      for (var i = 1; i <= 25; i++) {
        await progress.record(_res('trama', level: i), stars: 2);
      }
      final wallet = LocalWalletService.load(store);
      final before = wallet.diamonds;
      final p = LocalProgressionService.load(
        store,
        wallet: wallet,
        time: FixedTimeService(() => null),
        progress: progress,
      );
      expect(p.xp, 25 * stageXp[0]);
      expect(wallet.diamonds, before);
      // Fase já feita não dá XP de fase nova.
      expect((await p.onResult(_res('trama', level: 10), stars: 3)).xp, replayXp);
      expect((await p.onResult(_res('trama', level: 26), stars: 1)).xp, stageXp[0]);
    });

    test('conquista resgatada dá XP pelo nível dela', () async {
      final s = await Services.local(store: MemoryStore(), time: FixedTimeService(() => null));
      await s.progress.record(_res('trama'), stars: 1);
      await s.rewards.onResult(_res('trama'), stars: 1);
      final a = allAchievements.firstWhere((a) => s.rewards.isUnlocked(a.id));
      final xp = s.progression.xp;
      await s.rewards.claim(a.id);
      expect(s.progression.xp - xp, achievementXp(a));
    });
  });

  group('telas', () {
    testWidgets('calendário abre pelo ícone e mostra presença, baú e desafios', (tester) async {
      final s = await Services.local(
        store: MemoryStore(),
        time: FixedTimeService(() => DateTime.now().toUtc()),
      );
      await s.identity.claim('Gabriel');
      await tester.pumpWidget(HubApp(services: s));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarButton), findsOneWidget);
      await tester.tap(find.byType(CalendarButton));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.event_available_rounded));
      await tester.pumpAndSettle();
      expect(s.progression.isPresent(dayKey(DateTime.now())), isTrue);
      await tester.tap(find.text('Challenges'));
      await tester.pumpAndSettle();
      expect(find.text("Today's challenges"), findsOneWidget);
    });

    testWidgets('lista de patentes abre', (tester) async {
      final s = await Services.local(store: MemoryStore());
      await tester.pumpWidget(
        ServicesScope(
          services: s,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RanksScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Rookie I'), findsWidgets);
    });
  });
}
