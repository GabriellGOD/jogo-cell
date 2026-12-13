// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

  @override
  String get navHome => '홈';

  @override
  String get navGames => '게임';

  @override
  String get navRankings => '랭킹';

  @override
  String get navProfile => '프로필';

  @override
  String homeGreeting(String name) {
    return '안녕하세요, $name님';
  }

  @override
  String get homeWelcome => '환영합니다';

  @override
  String get homeDailyTitle => '데일리 챌린지';

  @override
  String get homeDailySubtitle => '오늘은 모두 같은 도전';

  @override
  String get homeAllGames => '모든 게임';

  @override
  String get comingSoon => '출시 예정';

  @override
  String get play => '플레이';

  @override
  String get gameTramaName => '트라마';

  @override
  String get gameTramaTagline => '같은 색 점을 잇고 판 전체를 채우세요';

  @override
  String get gameSaidaName => '엑시트';

  @override
  String get gameSaidaTagline => '화살표 방향으로 블록을 밀어 내보내세요';

  @override
  String get gamePinosName => '나사 풀기';

  @override
  String get gamePinosTagline => '나사를 풀어 판자를 떨어뜨리세요';

  @override
  String get gamePilhaName => '마작 스택';

  @override
  String get gamePilhaTagline => '짝 맞추기 마작: 층층이 판을 비우세요';

  @override
  String get gameSomaName => '섬';

  @override
  String get gameSomaTagline => '모든 합계가 맞도록 칸을 채우세요';

  @override
  String get modeCampaign => '캠페인';

  @override
  String get modeEndless => 'IQ 챌린지';

  @override
  String get modeDaily => '데일리';

  @override
  String modeCampaignDesc(int count) {
    return '하나로 이어진 $count단계, 갈수록 어려워져요';
  }

  @override
  String get modeEndlessDesc => '풀수록 어려워지는 끝없는 퍼즐';

  @override
  String get modeDailyDesc => '매일 하나, 모두에게 같은 초대형 퍼즐';

  @override
  String get difficultyEasy => '쉬움';

  @override
  String get difficultyMedium => '보통';

  @override
  String get difficultyHard => '어려움';

  @override
  String get difficultyExtreme => '익스트림';

  @override
  String get difficultyCompetitive => '경쟁';

  @override
  String get levelSelectTitle => '단계';

  @override
  String get levelLocked => '잠김';

  @override
  String get gameInDevelopment => '이 게임은 아직 만드는 중입니다. 다음 단계에서 공개됩니다.';

  @override
  String get rankingsTitle => '랭킹';

  @override
  String get rankingsOfflineBanner =>
      '온라인 랭킹은 아직 이용할 수 없습니다. 이 기기에서의 최고 기록입니다.';

  @override
  String get rankingsEmpty => '아직 기록이 없습니다. 게임을 하면 여기에 점수가 표시됩니다.';

  @override
  String get periodDaily => '오늘';

  @override
  String get periodWeekly => '이번 주';

  @override
  String get periodMonthly => '이번 달';

  @override
  String get periodAllTime => '전체';

  @override
  String get rankingsAllGames => '모든 게임';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString수',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points점';
  }

  @override
  String get profileTitle => '프로필';

  @override
  String get profilePlayerId => '플레이어 ID';

  @override
  String get profileNicknameLocalNote =>
      '이 기기에 예약되었습니다. 온라인 기능이 시작되면 전 세계 기준으로 확인됩니다.';

  @override
  String get statGamesPlayed => '플레이한 게임';

  @override
  String get statLevelsCompleted => '완료한 단계';

  @override
  String get statPlayTime => '플레이 시간';

  @override
  String get statBestEndless => 'IQ 챌린지 최고 점수';

  @override
  String get statDailyStreak => '데일리 연속 기록';

  @override
  String get achievementsTitle => '업적';

  @override
  String get achievementsEmpty => '업적은 첫 게임과 함께 추가됩니다.';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguageSystem => '기기 언어';

  @override
  String get settingsTheme => '테마';

  @override
  String get themeSystem => '자동';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get settingsSound => '소리';

  @override
  String get settingsHaptics => '진동';

  @override
  String get settingsBackup => '백업 및 이전';

  @override
  String get settingsBackupSoon => '진행 상황 내보내기 및 가져오기';

  @override
  String get settingsPrivacy => '개인정보';

  @override
  String get settingsPrivacyText =>
      '이메일, 전화번호, 이름을 수집하지 않습니다. 진행 상황은 이 기기에 저장됩니다.';

  @override
  String get settingsAbout => '정보';

  @override
  String settingsVersion(String version) {
    return '버전 $version';
  }

  @override
  String get nicknameTitle => '닉네임을 정하세요';

  @override
  String get nicknameSubtitle => '다른 플레이어에게 보이는 이름입니다. 이메일도 비밀번호도 필요 없습니다.';

  @override
  String get nicknameHint => '닉네임';

  @override
  String get nicknameRules => '3~16자의 문자, 숫자, _ 또는 .';

  @override
  String get nicknameConfirm => '플레이 시작';

  @override
  String get nicknameAvailable => '사용 가능';

  @override
  String get nicknameErrorTooShort => '너무 짧습니다';

  @override
  String get nicknameErrorTooLong => '너무 깁니다';

  @override
  String get nicknameErrorInvalidChars => '문자, 숫자, _ 와 . 만 사용하세요';

  @override
  String get nicknameErrorMixedScripts => '한 이름에 여러 문자 체계를 섞지 마세요';

  @override
  String get nicknameErrorReserved => '예약된 이름입니다';

  @override
  String get nicknameErrorOffensive => '허용되지 않는 이름입니다';

  @override
  String get nicknameErrorTaken => '이미 사용 중입니다';

  @override
  String get nicknameChange => '닉네임 변경';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String durationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get tramaMoves => '이동';

  @override
  String get tramaFilled => '채움';

  @override
  String get tramaPairs => '쌍';

  @override
  String get tramaTime => '시간';

  @override
  String get undo => '되돌리기';

  @override
  String get restart => '다시 시작';

  @override
  String get levelComplete => '단계 완료!';

  @override
  String get nextLevel => '다음 단계';

  @override
  String get back => '뒤로';

  @override
  String get scoreLabel => '점수';

  @override
  String levelTitle(int level) {
    return '$level단계';
  }

  @override
  String get endlessRunOver => '시간 종료!';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '퍼즐 $countString개 해결',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => '콤보';

  @override
  String get dailyPracticeNote =>
      '오늘의 챌린지는 이미 플레이했습니다. 이번 판은 연습이며 결과가 바뀌지 않습니다.';

  @override
  String get copyResult => '결과 복사';

  @override
  String get copied => '복사됨';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game 데일리 · $difficulty: $score점, $moves수, $time';
  }

  @override
  String get playAgain => '다시 하기';

  @override
  String seedLabel(String seed) {
    return '시드 $seed';
  }

  @override
  String get tramaHowTo => '같은 색 점을 짝지어 이으세요. 선은 교차할 수 없고 모든 칸을 채워야 합니다.';

  @override
  String starsLabel(int count) {
    return '별 3개 중 $count개';
  }

  @override
  String get outOfLives => '목숨을 모두 잃었습니다';

  @override
  String get tryAgain => '다시 시도';

  @override
  String get livesLabel => '목숨';

  @override
  String get saidaHowTo =>
      '블록을 탭하면 화살표 방향으로 미끄러져요. 가장자리까지 길이 비어 있어야 나가요. 파란 블록 밑에는 하나가 더 있고, 보라색은 블록이 나갈 때마다 돌아요.';

  @override
  String get saidaBlocksLeft => '블록';

  @override
  String get mistakesLabel => '실수';

  @override
  String continueStage(int stage) {
    return '계속하기 · $stage단계';
  }

  @override
  String trailProgress(int done, int total) {
    return '$total단계 중 $done단계 완료';
  }

  @override
  String get allLevels => '모든 단계';

  @override
  String get pinosHowTo =>
      '나사를 눌러 빼세요. 판자 아래의 나사는 기다려야 해요. 나사가 모두 빠지면 판자가 떨어져요. 상자에 같은 색 나사 3개가 모이면 사라지고, 상자가 가득 차면 져요.';

  @override
  String get pinosPinsLeft => '나사';

  @override
  String get pinosTrayFull => '상자가 가득 찼어요!';

  @override
  String get pilhaHowTo =>
      '같은 기호의 열린 타일 두 개를 탭하면 사라져요. 위에 아무것도 없고 왼쪽이나 오른쪽이 비어 있으면 열린 타일이에요. 흐린 타일은 아직 막혀 있어요.';

  @override
  String get pilhaTilesLeft => '타일';

  @override
  String get pilhaStuck => '열린 짝이 없어요!';

  @override
  String get somaHowTo =>
      '칸을 탭해서 칠하세요. 각 행과 열에서 칠한 숫자의 합이 끝에 있는 합계와 같아야 해요. 모든 합계가 맞으면 어떤 조합이든 통과예요.';

  @override
  String get somaLines => '합계';

  @override
  String get gameQuadraName => '콰드라';

  @override
  String get gameQuadraTagline => '각 기호를 행·열·블록마다 한 번씩';

  @override
  String get gameFundeName => '합치기';

  @override
  String get gameFundeTagline => '네 가지 규칙으로 숫자를 밀어서 합치기';

  @override
  String get gameEncaixeName => '끼우기';

  @override
  String get gameEncaixeTagline => '조각을 끼워 행과 열을 채우세요';

  @override
  String get fundeRuleDobro => '더블';

  @override
  String get fundeRuleTrio => '트리오';

  @override
  String get fundeRuleFibo => '피보';

  @override
  String get fundeRuleMuralha => '성벽';

  @override
  String get fundeRuleDobroDesc => '같은 숫자 두 개가 두 배로: 1+1=2, 2+2=4…';

  @override
  String get fundeRuleTrioDesc => '같은 숫자 세 개가 줄지어야 합쳐져요: 1,1,1 → 3; 3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc => '수열 1, 1, 2, 3, 5, 8…에서 이웃한 수끼리 더해져요';

  @override
  String get fundeRuleMuralhaDesc => '더블과 같지만 고정된 돌이 길을 막아요';

  @override
  String get fundeHowTo =>
      '밀어서 모든 타일을 움직이세요. 고른 규칙에 맞는 타일이 합쳐지며 점수가 됩니다. 매번 새 타일이 나오고, 더 이상 움직일 수 없으면 끝나요.';

  @override
  String get fundeBestTile => '최고 타일';

  @override
  String get encaixeHowTo =>
      '조각을 격자로 끌어다 놓으세요. 가득 찬 행과 열이 사라지며 점수가 되고, 한 번에 여러 줄이면 훨씬 커요. 조각을 탭하면 회전(회전 1회 사용, 두 줄을 한 번에 지우면 1회 추가). 놓을 곳이 없으면 끝나요.';

  @override
  String get encaixeLines => '줄';

  @override
  String get encaixeTurns => '회전';

  @override
  String get quadraHowTo =>
      '빈칸을 탭하고 기호를 고르세요. 각 행·열·블록에 각 기호가 한 번씩만 있어야 해요. 연속으로 맞히면 콤보가 오르고, 틀리면 점수가 깎이고 콤보가 초기화돼요. 메모로 후보를 표시하세요.';

  @override
  String get quadraNotes => '메모';

  @override
  String get quadraErase => '메모 지우기';

  @override
  String get sizeMassive => '초대형';

  @override
  String get boardSizeLabel => '판 크기';

  @override
  String get ruleLabel => '규칙';

  @override
  String get bestLabel => '최고';

  @override
  String get newRecord => '신기록!';

  @override
  String get gameOverTitle => '게임 종료';

  @override
  String get boardCleared => '격자 완성!';

  @override
  String get newGame => '새 게임';

  @override
  String get newGameConfirm => '새 게임을 시작할까요? 이번 게임은 저장되지 않아요.';

  @override
  String get generatingBoard => '판을 만드는 중…';

  @override
  String get howToPlay => '게임 방법';

  @override
  String get scoreModeTitle => '자유 플레이';

  @override
  String get scoreModeDesc => '단계 없음: 막힐 때까지 플레이하고 기록을 깨세요. 크기마다 기록이 따로 있어요.';

  @override
  String get adTestTitle => '테스트 광고';

  @override
  String get adTestBody => '앱이 출시되면 여기에 실제 광고가 나와요.';

  @override
  String get adCollect => '받기';

  @override
  String get storeTestTitle => '테스트 구매';

  @override
  String storeTestBody(int count) {
    return '스토어가 아직 연결되지 않았어요. 결제 없이 테스트 다이아 $count개를 받아요.';
  }

  @override
  String get storeTestConfirm => '받기';

  @override
  String get storeTestBanner =>
      '스토어와 광고는 테스트 모드예요. 결제되지 않아요. 실제 결제는 출시 때 시작돼요.';

  @override
  String get itemNoEffect => '지금은 이 아이템이 효과가 없어요';

  @override
  String get gameSettings => '게임 설정';

  @override
  String get itemReveal => '공개';

  @override
  String get itemRevealDesc => '선택한 칸에 정답을 채워요.';

  @override
  String get itemUndo => '되돌리기';

  @override
  String get itemUndoDesc => '마지막 수를 되돌려요.';

  @override
  String get itemHammer => '망치';

  @override
  String get itemHammerDesc => '부술 타일을 하나 골라요.';

  @override
  String get itemShuffle => '새 패';

  @override
  String get itemShuffleDesc => '손에 든 조각 세 개를 바꿔요.';

  @override
  String get itemBomb => '폭탄';

  @override
  String get itemBombDesc => '터뜨릴 곳을 골라요. 주변을 비워요.';

  @override
  String get shopTitle => '상점';

  @override
  String get shopDiamonds => '다이아';

  @override
  String get shopItems => '특별 아이템';

  @override
  String shopWatchAd(int count) {
    return '광고 보기: 다이아 +$count';
  }

  @override
  String diamondsCount(int count) {
    return '다이아 $count개';
  }

  @override
  String get getWithAd => '광고 보고 받기';

  @override
  String buyForDiamonds(int cost, int have) {
    return '다이아 $cost개 사용 (보유 $have)';
  }

  @override
  String get reviveQuestion => '이어서 계속할까요?';

  @override
  String get reviveWithAd => '광고 보고 계속하기';

  @override
  String get reviveNo => '끝내기';

  @override
  String get sessionResumed => '멈춘 곳에서 다시 시작했어요';

  @override
  String get gotIt => '알겠어요, 시작!';

  @override
  String dailyReward(int n) {
    return '오늘의 상: +$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '$days일 연속! 내일은 더 많이 받아요.';
  }

  @override
  String dailyRewardHint(int n) {
    return '완료하면 $n 💎';
  }

  @override
  String get dailyRewardDone => '오늘의 상을 받았어요 ✓';

  @override
  String get gameDesmontaName => '해체';

  @override
  String get gameDesmontaTagline => '화살표 방향으로 작은 큐브를 빼서 블록을 없애요';

  @override
  String get desmontaHowTo =>
      '손가락으로 끌어 블록을 돌리세요. 큐브를 탭하면 앞이 비어 있을 때 화살표 방향으로 나가요. 이동 수와 시간이 정해져 있어요.';

  @override
  String get desmontaLeft => '큐브';

  @override
  String get movesLeftLabel => '이동';

  @override
  String get outOfTime => '시간 초과';

  @override
  String get outOfMoves => '이동 횟수 끝';

  @override
  String get invertRotation => '회전 반대로';

  @override
  String get resetView => '처음 위치로';

  @override
  String get itemPick => '집게';

  @override
  String get itemPickDesc => '막혀 있어도 탭한 조각을 빼요.';

  @override
  String get itemMix => '섞기';

  @override
  String get itemMixDesc => '남은 조각의 화살표를 바꿔요. 항상 풀 수 있어요.';

  @override
  String get pickPrompt => '뺄 조각을 탭하세요';

  @override
  String get appSubtitle => '두뇌 도전';

  @override
  String get hintButton => '힌트';

  @override
  String get hintFree => '무료';

  @override
  String get hintAdShort => '광고';

  @override
  String get hintTitle => '힌트를 사용할까요?';

  @override
  String get hintDesc => '힌트는 올바른 수를 보여주거나 틀린 곳을 표시해요. 힌트마다 별이 하나 줄어요.';

  @override
  String get hintDailyNote => '일일 도전: 첫 힌트 무료, 두 번째는 광고로.';

  @override
  String get hintWatchAd => '광고 보고 힌트 사용';

  @override
  String get hintFreeUsed => '일일 도전 무료 힌트';

  @override
  String hintWrongMarked(int count) {
    return '빨간색 $count칸이 틀렸어요';
  }

  @override
  String get hintAllRight => '지금까지 틀린 곳이 없어요. 손이 다음 수를 보여줘요.';

  @override
  String hintsUsedNote(int count) {
    return '사용한 힌트: $count (−$count ⭐)';
  }

  @override
  String get zoomReset => '원래 크기';

  @override
  String get gameSobeName => '올려';

  @override
  String get gameSobeTagline => '블록을 위로 쏘아 같은 숫자를 합치세요';

  @override
  String get sobeHowTo =>
      '열을 눌러 다음 블록을 쏘세요. 그 열의 마지막 블록에 닿을 때까지 올라가요. 위나 옆에 닿은 같은 블록은 합쳐져 두 배가 되고 연쇄도 일어나요. 다음 블록이 어느 열에도 들어가지 않으면 끝나요.';

  @override
  String get modeDailyHardDesc => '하루 한 번 어려운 도전, 모두 같아요';

  @override
  String get rankingsTabDemo => '데모';

  @override
  String get rankingsTabMine => '내 기록';

  @override
  String get rankingsDemoBanner =>
      '데모 랭킹: 경쟁 연습용 가상 플레이어입니다. 실제 기록은 따로 저장되며, 진짜 랭킹은 온라인 모드와 함께 나옵니다.';

  @override
  String get rankingsDailyBoard => '오늘의 도전';

  @override
  String get rankingsRecordsBoard => '기록';

  @override
  String get rankingsByTime => '최고 시간';

  @override
  String get rankingsByScore => '최고 점수';

  @override
  String get rankingsEndlessNote => 'IQ 챌린지 최고 기록';

  @override
  String get rankingsYou => '나';

  @override
  String rankingsPosition(int rank, int total) {
    return '내 순위: $total명 중 $rank위';
  }

  @override
  String get rankingsNotPlayed => '아직 이 순위표에 없어요. 플레이해서 들어가세요!';

  @override
  String goalNext(String name, String value) {
    return '다음 목표: $name ($value) 넘기';
  }

  @override
  String get goalTop => '데모 랭킹 1위예요!';

  @override
  String goalEnter(String value) {
    return '목표: 순위표 진입 ($value)';
  }

  @override
  String yourRecord(String value) {
    return '내 기록: $value';
  }

  @override
  String yourBestTime(String value) {
    return '내 최고 시간: $value';
  }

  @override
  String demoRankShort(int rank) {
    return '데모 랭킹 $rank위';
  }

  @override
  String get competeTitle => '경쟁';

  @override
  String bonusRecord(int n) {
    return '개인 신기록: +$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return '$stage단계 도달: +$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return '업적: $name';
  }

  @override
  String get achClaimInProfile => '프로필 › 업적에서 보상을 받으세요';

  @override
  String get achClaim => '받기';

  @override
  String achClaimAll(int n) {
    return '모두 받기 ($n)';
  }

  @override
  String achSummary(int done, int total) {
    return '$total개 중 $done개 달성';
  }

  @override
  String achToClaim(int n) {
    return '받을 보상 $n';
  }

  @override
  String get achGeneral => '일반';

  @override
  String get achSecretName => '비밀 업적';

  @override
  String get achSecretHint => '계속 플레이해서 찾아보세요';

  @override
  String get achFirst => '첫 게임 완료';

  @override
  String achPlays(int n) {
    return '$n게임 완료';
  }

  @override
  String achScore(String points) {
    return '한 게임에 $points점';
  }

  @override
  String achScoreEndless(String points) {
    return 'IQ 챌린지 한 판에 $points점';
  }

  @override
  String achDailyTime(String time) {
    return '일일 도전을 $time 안에 완료';
  }

  @override
  String achStreak(int n) {
    return '지지 않고 $n단계 연속 클리어';
  }

  @override
  String achDaily(int n) {
    return '일일 도전 $n회 완료';
  }

  @override
  String achStages(int n) {
    return '$n단계 클리어';
  }

  @override
  String achStagesAll(int n) {
    return '전체 $n단계 클리어';
  }

  @override
  String achPerfect(int n) {
    return '힌트 없이 $n단계에서 별 3개';
  }

  @override
  String achTotalPlays(int n) {
    return '총 $n게임 완료';
  }

  @override
  String achExplorer(int n) {
    return '$n개 게임 모두 플레이';
  }

  @override
  String achDailyDays(int n) {
    return '서로 다른 $n일 동안 일일 도전';
  }

  @override
  String get achDailyFull => '같은 날 모든 일일 도전 완료';

  @override
  String achAvatars(int n) {
    return '프로필 아이콘 $n개 모으기';
  }

  @override
  String achClaimed(int n) {
    return '업적 $n개 받기';
  }

  @override
  String get achSecretOwl => '올빼미: 자정부터 새벽 5시 사이에 플레이';

  @override
  String get achSecretFlash => '번개: 10단계 이후를 5초 안에 클리어';

  @override
  String get achSecretLucky => '행운: 777로 끝나는 점수로 마치기';

  @override
  String get achSecretPure => '순수한 두뇌: 힌트·아이템·부활 없이 일일 도전 완료';

  @override
  String get achSecretComeback => '역전: 부활 후 게임 완료';

  @override
  String get achSecretBirthday => '1주년: 시작하고 1년 후에 플레이';

  @override
  String get tierBronze => '브론즈';

  @override
  String get tierSilver => '실버';

  @override
  String get tierGold => '골드';

  @override
  String get tierDiamond => '다이아';

  @override
  String get rewardAvatar => '전용 아이콘';

  @override
  String rewardTitle(String title) {
    return '칭호: $title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$item ×$n';
  }

  @override
  String get rewardGot => '보상을 받았어요!';

  @override
  String titleMaster(String game) {
    return '$game 마스터';
  }

  @override
  String get titleExplorer => '탐험가';

  @override
  String get titleMarathon => '마라토너';

  @override
  String get titleDailyHero => '일일 영웅';

  @override
  String get titleSpeedster => '스피드스터';

  @override
  String get titlePerfectionist => '완벽주의자';

  @override
  String get titleUnstoppable => '멈출 수 없는';

  @override
  String get titleCollector => '수집가';

  @override
  String get titleLegend => '전설';

  @override
  String get titleNightOwl => '올빼미';

  @override
  String get titleLightning => '번개';

  @override
  String get titleChoose => '칭호';

  @override
  String get titleNone => '칭호 없음';

  @override
  String get titlesEmpty => '업적으로 칭호를 해제하세요.';

  @override
  String get avatarChoose => '프로필 아이콘';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$total개 중 $n개';
  }

  @override
  String get avatarByAchievement => '업적으로 해제';

  @override
  String get avatarUse => '사용';

  @override
  String get avatarInUse => '사용 중';

  @override
  String get avatarFilterAll => '전체';

  @override
  String get avatarGroupAnimals => '동물';

  @override
  String get avatarGroupCharacters => '캐릭터';

  @override
  String get avatarGroupObjects => '사물';

  @override
  String get avatarGroupFood => '음식';

  @override
  String get avatarGroupNature => '자연';

  @override
  String get avatarGroupSports => '스포츠';

  @override
  String get avatarGroupSymbols => '기호';

  @override
  String get avatarGroupDrawings => '그림';

  @override
  String get shopAvatars => '프로필 아이콘';

  @override
  String shopAvatarsDesc(int n) {
    return '$n개 아이콘: 동물, 캐릭터, 그림 등';
  }

  @override
  String shopAdLimit(int n) {
    return '보상형 광고: 오늘 $n회 남음';
  }

  @override
  String get shopAdLimitReached => '오늘의 보상형 광고를 모두 봤어요. 내일 다시 오세요!';

  @override
  String get backupIntro =>
      '진행 상황은 이 기기와, 켜져 있다면 Google 자동 백업에 저장됩니다. 안전하게 재설치하거나 휴대폰을 바꾸려면 파일을 내보내 드라이브나 이메일 등에 보관하세요.';

  @override
  String get backupExport => '진행 상황 내보내기';

  @override
  String get backupExportSub => '업적, 다이아몬드, 아이콘, 기록, 단계, 설정이 담긴 파일';

  @override
  String get backupImport => '진행 상황 가져오기';

  @override
  String get backupImportSub => '이 기기의 진행 상황을 파일의 내용으로 바꿉니다';

  @override
  String get backupImportConfirmTitle => '진행 상황을 가져올까요?';

  @override
  String get backupImportConfirm =>
      '이 기기의 현재 진행 상황이 파일의 내용으로 바뀝니다. 마음이 바뀌면 이 화면에서 되돌릴 수 있습니다.';

  @override
  String get backupImportAction => '가져오기';

  @override
  String get backupUndo => '마지막 가져오기 취소';

  @override
  String get backupUndoSub => '가져오기 전의 진행 상황으로 돌아갑니다';

  @override
  String get backupExported => '파일을 저장했습니다';

  @override
  String get backupImported => '진행 상황을 복원했습니다';

  @override
  String get backupUndone => '가져오기를 취소했습니다';

  @override
  String get backupInvalid => '잘못되었거나 손상된 파일입니다';

  @override
  String get backupNewer => '이 파일은 더 새로운 버전의 앱에서 만들어졌습니다. 앱을 업데이트하고 다시 시도하세요.';

  @override
  String get backupError => '파일에 접근할 수 없습니다';

  @override
  String get backupCopyTitle => '진행 상황 코드';

  @override
  String get backupCopyText => '이 코드를 복사해 이메일, 메모, 드라이브 등 안전한 곳에 보관하세요.';

  @override
  String get backupCopy => '복사';

  @override
  String get backupCopied => '복사했습니다';

  @override
  String get backupPasteTitle => '진행 상황 코드를 붙여넣기';

  @override
  String get backupOnlineNote =>
      '이전 기기를 비활성화하는 휴대폰 간 이전은 온라인 계정과 함께 제공됩니다. 그때까지는 파일로 자신의 진행 상황을 복원할 수 있습니다.';

  @override
  String get itemUpgrade => '진화';

  @override
  String get itemUpgradeDesc => '타일을 고르면 한 단계 올라가요.';

  @override
  String get itemLine => '번개';

  @override
  String get itemLineDesc => '칸을 고르면 그 줄과 열을 비워요.';

  @override
  String get itemReshuffle => '섞기';

  @override
  String get itemReshuffleDesc => '판의 타일을 무작위로 섞어요.';

  @override
  String aimPrompt(String item) {
    return '쓸 곳을 누르세요: $item';
  }

  @override
  String get aimConfirm => '사용';

  @override
  String get aimNothingHere => '여기는 맞힐 게 없어요. 다른 곳을 누르세요.';

  @override
  String dailyGoalTile(String target, int moves) {
    return '목표: $moves수 안에 $target 만들기';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return '목표: $moves개 안에 $target줄 지우기';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now / $target · $left수 남음';
  }

  @override
  String get dailyGoalDone => '목표 달성!';

  @override
  String get dailyGoalMissed => '목표 실패';

  @override
  String dailyGoalScoreDone(int left) {
    return '목표 1000점 + 남은 $left수 보너스';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return '목표의 $percent%까지 왔어요';
  }

  @override
  String get dailyGoalNoItems => '일일 도전에서는 아이템과 부활이 없어요. 모두 같은 조건이에요.';

  @override
  String get dailyGiveUpConfirm => '다시 시작하면 이번 도전이 끝나고 오늘 결과로 기록돼요. 이후는 연습이에요.';

  @override
  String get somaHintOver => '목표를 넘은 합계가 있어요(빨간색). 힌트 전에 고쳐 주세요.';

  @override
  String get somaHintRevealed => '힌트가 한 칸을 고쳤어요(파란 테두리). 고정돼요.';

  @override
  String get sobeRuleIma => '자석';

  @override
  String get sobeRuleDobroDesc => '맞닿은 같은 블록 두 개가 합쳐져 두 배: 2+2=4';

  @override
  String get sobeRuleTrioDesc => '이어진 같은 블록이 세 개 이상일 때만 합쳐져요: 3,3,3 → 9';

  @override
  String get sobeRuleImaDesc =>
      '더블과 같지만 가끔 자석이 나와요. 닿은 블록의 숫자가 되고 같은 줄과 열의 같은 블록을 끌어와요';

  @override
  String get calendarTooltip => '캘린더와 도전';

  @override
  String get calendarTitle => '캘린더';

  @override
  String get calendarTabPresence => '출석';

  @override
  String get calendarTabChallenges => '도전';

  @override
  String get checkInButton => '오늘 출석하기';

  @override
  String get checkInDone => '오늘 출석 완료 ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return '매일: $diamonds 💎, $xp XP';
  }

  @override
  String get claimChecking => '날짜 확인 중…';

  @override
  String get claimOffline => '인터넷 연결이 없습니다. 날짜를 확인하고 보상을 받으려면 연결하세요.';

  @override
  String get claimWrongDate => '기기 날짜가 인터넷 날짜와 다릅니다. 자동 날짜 및 시간을 켜세요.';

  @override
  String presenceStreak(int n) {
    return '연속: $n일';
  }

  @override
  String newDayAt(String time) {
    return '새로운 날은 $time (모두 동일)';
  }

  @override
  String get weekTitle => '이번 주';

  @override
  String get weekChestHint => '7일 모두(월~일) 출석하면 주간 상자가 열립니다.';

  @override
  String get monthChestHint => '한 달 모든 날 출석하면 큰 상자가 열립니다.';

  @override
  String get chestReady => '상자 준비 완료! 눌러서 열기';

  @override
  String get chestOpened => '상자 열림 ✓';

  @override
  String get chestMissed => '하루를 놓쳐서 이번 상자는 닫혀 있어요.';

  @override
  String get prizeTitle => '획득했습니다';

  @override
  String prizeDiamonds(int n) {
    return '+$n 💎';
  }

  @override
  String prizeItem(int n, String item) {
    return '$item ×$n';
  }

  @override
  String xpGained(int n) {
    return '+$n XP';
  }

  @override
  String get challengesDaily => '오늘의 도전';

  @override
  String get challengesMonthly => '이번 달 도전';

  @override
  String get challengesDailyNote => '모두 동일. 각각 아이템을 줍니다.';

  @override
  String dailyTrioBonus(int diamonds) {
    return '3개 모두 완료: +$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return '4개 모두 완료: +$diamonds 💎와 아이템';
  }

  @override
  String get claimButton => '받기';

  @override
  String chStages(int n) {
    return '트레일 스테이지 $n개 승리';
  }

  @override
  String chStagesIn(int n, String game) {
    return '$game에서 스테이지 $n개 승리';
  }

  @override
  String chStars3(int n) {
    return '별 3개로 스테이지 $n개 승리';
  }

  @override
  String chPure(int n) {
    return '힌트와 아이템 없이 스테이지 $n개 승리';
  }

  @override
  String chDailies(int n) {
    return '게임 $n개의 일일 도전 완료';
  }

  @override
  String chEndless(int n, String mode) {
    return '$mode 모드 $n판 완료';
  }

  @override
  String chScore(int n) {
    return '점수 게임 $n판 플레이';
  }

  @override
  String chGames(int n) {
    return '서로 다른 게임 $n개 플레이';
  }

  @override
  String chXp(int n) {
    return '플레이로 $n XP 획득';
  }

  @override
  String chTrios(int n) {
    return '오늘의 도전 3개를 $n일 완료';
  }

  @override
  String chAchievements(int n) {
    return '업적 $n개 받기';
  }

  @override
  String chLogins(int n) {
    return '$n일 출석하기';
  }

  @override
  String levelLabel(int n) {
    return '레벨 $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => '최대 레벨';

  @override
  String levelUp(int n) {
    return '레벨 $n 달성!';
  }

  @override
  String rankUp(String name, int diamonds) {
    return '새 계급: $name (+$diamonds 💎)';
  }

  @override
  String get ranksTitle => '계급';

  @override
  String nextRankAt(String name, int n) {
    return '다음: 레벨 $n에 $name';
  }

  @override
  String rankPrize(int n) {
    return '보상: $n 💎';
  }

  @override
  String get xpHowTitle => 'XP 얻는 법';

  @override
  String get xpHowStages => '새 스테이지: 10~40 XP (어려울수록 더 많이, 추가 별마다 +15%)';

  @override
  String get xpHowDaily => '각 게임의 일일 도전: 40 XP (도움 없이 +10)';

  @override
  String get xpHowPlays => 'IQ 챌린지와 점수 게임: 점수에 따라 5~50 XP';

  @override
  String get xpHowAchievements => '업적: 40~600 XP';

  @override
  String get xpHowCalendar => '출석, 상자, 도전: 10~500 XP';

  @override
  String dailyDoubleAd(int n) {
    return '광고 보고 2배 (+$n 💎)';
  }

  @override
  String get dailyDoubled => '상이 2배가 되었어요 ✓';
}
