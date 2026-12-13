import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/local/local_identity_service.dart';
import 'package:jogo_cell/core/local/local_leaderboard_service.dart';
import 'package:jogo_cell/core/local/local_progress_service.dart';
import 'package:jogo_cell/core/nickname/nickname_policy.dart';
import 'package:jogo_cell/core/scoring/score.dart';
import 'package:jogo_cell/core/services/identity_service.dart';
import 'package:jogo_cell/core/services/leaderboard_service.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';

GameResult result({
  int score = 100,
  int moves = 10,
  int seconds = 30,
  DateTime? at,
  GameMode mode = GameMode.campaign,
  Difficulty difficulty = Difficulty.easy,
  int? level = 1,
  int hints = 0,
}) => GameResult(
  gameId: 'trama',
  mode: mode,
  difficulty: difficulty,
  score: score,
  moves: moves,
  duration: Duration(seconds: seconds),
  finishedAt: at ?? DateTime.utc(2026, 12, 4, 12),
  level: level,
  hintsUsed: hints,
);

void main() {
  group('identidade local', () {
    test('cria um ID anônimo uma vez e o mantém entre aberturas', () {
      final store = MemoryStore();
      final first = LocalIdentityService.load(store).profile.id;
      final again = LocalIdentityService.load(store).profile.id;
      expect(first, again);
      expect(
        first,
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
      );
    });

    test('reserva nickname válido e recusa inválido', () async {
      final store = MemoryStore();
      final id = LocalIdentityService.load(store);
      expect((await id.claim('ad')).problem, NicknameProblem.tooShort);
      expect(id.hasNickname, isFalse);
      final ok = await id.claim('  Gabriel ');
      expect(ok.status, NicknameStatus.available);
      expect(LocalIdentityService.load(store).profile.nickname, 'Gabriel');
      expect(LocalIdentityService.load(store).profile.nicknameConfirmedOnline, isFalse);
    });
  });

  group('progresso local', () {
    test('guarda o melhor de cada fase e persiste', () async {
      final store = MemoryStore();
      final p = LocalProgressService.load(store);
      await p.record(result(score: 100, moves: 12, seconds: 40), stars: 2);
      await p.record(result(score: 80, moves: 9, seconds: 50), stars: 1);
      final r = LocalProgressService.load(store).level('trama', Difficulty.easy, 1)!;
      expect(r.bestScore, 100);
      expect(r.bestMoves, 9);
      expect(r.bestTime, const Duration(seconds: 40));
      expect(r.stars, 2);
      expect(p.stats.gamesPlayed, 2);
    });

    test('trilha única: a fase 201 é a primeira do médio', () async {
      final p = LocalProgressService.load(MemoryStore());
      expect(p.highestOpenStage('trama'), 1);
      for (var i = 1; i <= levelsPerDifficulty; i++) {
        await p.record(result(level: i));
      }
      const first = levelsPerDifficulty + 1;
      expect(p.highestOpenStage('trama'), first);
      expect(stageDifficulty(first), Difficulty.medium);
      expect(stageLevel(first), 1);
      await p.record(result(difficulty: Difficulty.medium, level: 1));
      expect(p.highestOpenStage('trama'), first + 1);
      expect(p.completedStages('trama'), first);
    });

    test('trilha: conversões de ida e volta', () {
      for (var n = 1; n <= trailLength; n++) {
        expect(stageOf(stageDifficulty(n), stageLevel(n)), n);
      }
      expect(stageDifficulty(trailLength), Difficulty.competitive);
    });

    test('infinito sobe um degrau a cada 6 desafios', () {
      expect(endlessDifficulty(0), Difficulty.easy);
      expect(endlessDifficulty(endlessStepLength), Difficulty.medium);
      expect(endlessDifficulty(1000), Difficulty.competitive);
      expect(endlessProgress(1000), 1.0);
    });

    test('dado corrompido não derruba o app', () async {
      final store = MemoryStore()..data['progress.levels.v1'] = '{quebrado';
      expect(LocalProgressService.load(store).completedStages('trama'), 0);
    });
  });

  group('ranking local', () {
    test('ordena por pontos, depois jogadas, tempo e data', () async {
      final store = MemoryStore();
      final id = LocalIdentityService.load(store);
      await id.claim('Gabriel');
      final b = LocalLeaderboardService.load(store, id)
        ..clock = () => DateTime.utc(2026, 12, 4, 20);
      await b.submit(result(score: 100, moves: 12));
      await b.submit(result(score: 150, moves: 20));
      await b.submit(result(score: 100, moves: 10));
      await b.submit(result(score: 999, hints: 1)); // com dica: fora do ranking
      final e = b.query(const LeaderboardQuery(period: LeaderboardPeriod.allTime));
      expect(e.map((x) => x.result.score), [150, 100, 100]);
      expect(e[1].result.moves, 10);
      expect(e.first.nickname, 'Gabriel');
      expect(b.isOnline, isFalse);
    });

    test('filtra por período (dia vira à meia-noite de Brasília, semana na segunda)', () async {
      final store = MemoryStore();
      final b = LocalLeaderboardService.load(store, LocalIdentityService.load(store))
        ..clock = () => DateTime.utc(2026, 12, 4, 20); // sexta-feira
      await b.submit(result(at: DateTime.utc(2026, 12, 4, 4))); // 1h de sexta em Brasília
      await b.submit(result(at: DateTime.utc(2026, 12, 4, 2))); // 23h de quinta em Brasília
      await b.submit(result(at: DateTime.utc(2026, 11, 30, 3))); // 0h de segunda em Brasília
      await b.submit(result(at: DateTime.utc(2026, 11, 30, 2))); // 23h do domingo anterior
      expect(b.query(const LeaderboardQuery(period: LeaderboardPeriod.daily)).length, 1);
      expect(b.query(const LeaderboardQuery(period: LeaderboardPeriod.weekly)).length, 3);
      expect(b.query(const LeaderboardQuery(period: LeaderboardPeriod.monthly)).length, 2);
      expect(b.query(const LeaderboardQuery(period: LeaderboardPeriod.allTime)).length, 4);
    });
  });
}
