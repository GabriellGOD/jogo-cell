// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

  @override
  String get navHome => 'Home';

  @override
  String get navGames => 'Games';

  @override
  String get navRankings => 'Rankings';

  @override
  String get navProfile => 'Profile';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeWelcome => 'Welcome';

  @override
  String get homeDailyTitle => 'Daily challenge';

  @override
  String get homeDailySubtitle => 'The same challenge for everyone today';

  @override
  String get homeAllGames => 'All games';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get play => 'Play';

  @override
  String get gameTramaName => 'Trama';

  @override
  String get gameTramaTagline =>
      'Connect matching dots and fill the whole board';

  @override
  String get gameSaidaName => 'Exit';

  @override
  String get gameSaidaTagline => 'Slide each block out along its arrow';

  @override
  String get gamePinosName => 'Screws';

  @override
  String get gamePinosTagline => 'Unscrew the bolts and drop the planks';

  @override
  String get gamePilhaName => 'Mahjong Stack';

  @override
  String get gamePilhaTagline => 'Pair mahjong: clear the table layer by layer';

  @override
  String get gameSomaName => 'Sum';

  @override
  String get gameSomaTagline => 'Fill the grid so every total adds up';

  @override
  String get modeCampaign => 'Campaign';

  @override
  String get modeEndless => 'IQ Challenge';

  @override
  String get modeDaily => 'Daily';

  @override
  String modeCampaignDesc(int count) {
    return '$count levels in a single path, harder as you go';
  }

  @override
  String get modeEndlessDesc =>
      'Endless puzzles that get harder as you solve them';

  @override
  String get modeDailyDesc => 'One massive shared puzzle per day';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyExtreme => 'Extreme';

  @override
  String get difficultyCompetitive => 'Competitive';

  @override
  String get levelSelectTitle => 'Levels';

  @override
  String get levelLocked => 'Locked';

  @override
  String get gameInDevelopment =>
      'This game is still being built. It arrives in the next stage.';

  @override
  String get rankingsTitle => 'Rankings';

  @override
  String get rankingsOfflineBanner =>
      'Online rankings are not available yet. These are your best results on this device.';

  @override
  String get rankingsEmpty =>
      'No results yet. Play a game to see your scores here.';

  @override
  String get periodDaily => 'Today';

  @override
  String get periodWeekly => 'This week';

  @override
  String get periodMonthly => 'This month';

  @override
  String get periodAllTime => 'All time';

  @override
  String get rankingsAllGames => 'All games';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points pts';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePlayerId => 'Player ID';

  @override
  String get profileNicknameLocalNote =>
      'Reserved on this device. It will be confirmed worldwide when online features launch.';

  @override
  String get statGamesPlayed => 'Games played';

  @override
  String get statLevelsCompleted => 'Levels completed';

  @override
  String get statPlayTime => 'Play time';

  @override
  String get statBestEndless => 'Best IQ Challenge score';

  @override
  String get statDailyStreak => 'Daily streak';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementsEmpty => 'Achievements arrive with the first game.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsBackup => 'Backup and transfer';

  @override
  String get settingsBackupSoon => 'Export and import your progress';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyText =>
      'We don\'t collect email, phone number or name. Your progress stays on this device.';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get nicknameTitle => 'Choose your nickname';

  @override
  String get nicknameSubtitle =>
      'This is how other players will see you. No email or password needed.';

  @override
  String get nicknameHint => 'Nickname';

  @override
  String get nicknameRules => '3 to 16 letters, numbers, _ or .';

  @override
  String get nicknameConfirm => 'Start playing';

  @override
  String get nicknameAvailable => 'Available';

  @override
  String get nicknameErrorTooShort => 'Too short';

  @override
  String get nicknameErrorTooLong => 'Too long';

  @override
  String get nicknameErrorInvalidChars => 'Use only letters, numbers, _ and .';

  @override
  String get nicknameErrorMixedScripts => 'Don\'t mix alphabets in one name';

  @override
  String get nicknameErrorReserved => 'This name is reserved';

  @override
  String get nicknameErrorOffensive => 'This name is not allowed';

  @override
  String get nicknameErrorTaken => 'Already taken';

  @override
  String get nicknameChange => 'Change nickname';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get tramaMoves => 'Moves';

  @override
  String get tramaFilled => 'Filled';

  @override
  String get tramaPairs => 'Pairs';

  @override
  String get tramaTime => 'Time';

  @override
  String get undo => 'Undo';

  @override
  String get restart => 'Restart';

  @override
  String get levelComplete => 'Level complete!';

  @override
  String get nextLevel => 'Next level';

  @override
  String get back => 'Back';

  @override
  String get scoreLabel => 'Score';

  @override
  String levelTitle(int level) {
    return 'Level $level';
  }

  @override
  String get endlessRunOver => 'Time\'s up!';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString puzzles solved',
      one: '1 puzzle solved',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => 'Combo';

  @override
  String get dailyPracticeNote =>
      'You already played today\'s challenge. This round is practice and won\'t change your result.';

  @override
  String get copyResult => 'Copy result';

  @override
  String get copied => 'Copied';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game daily · $difficulty: $score pts, $moves moves, $time';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String seedLabel(String seed) {
    return 'Seed $seed';
  }

  @override
  String get tramaHowTo =>
      'Connect each pair of matching dots. Paths can\'t cross, and every cell must be filled.';

  @override
  String starsLabel(int count) {
    return '$count of 3 stars';
  }

  @override
  String get outOfLives => 'Out of lives';

  @override
  String get tryAgain => 'Try again';

  @override
  String get livesLabel => 'Lives';

  @override
  String get saidaHowTo =>
      'Tap a block to slide it along its arrow. It only leaves if the path to the edge is clear. Blue blocks have another one underneath; purple ones turn whenever a block leaves.';

  @override
  String get saidaBlocksLeft => 'Blocks';

  @override
  String get mistakesLabel => 'Mistakes';

  @override
  String continueStage(int stage) {
    return 'Continue · Level $stage';
  }

  @override
  String trailProgress(int done, int total) {
    return '$done of $total levels completed';
  }

  @override
  String get allLevels => 'All levels';

  @override
  String get pinosHowTo =>
      'Tap a screw to take it out. Screws under a plank must wait. When a plank loses all its screws, it falls. Three screws of the same color in the box disappear; if the box fills up, you lose.';

  @override
  String get pinosPinsLeft => 'Screws';

  @override
  String get pinosTrayFull => 'Box full!';

  @override
  String get pilhaHowTo =>
      'Tap two free tiles with the same symbol to clear them. A tile is free when nothing is on top of it and its left or right side is open. Faded tiles are still stuck.';

  @override
  String get pilhaTilesLeft => 'Tiles';

  @override
  String get pilhaStuck => 'No free pairs left!';

  @override
  String get somaHowTo =>
      'Tap cells to fill them. In every row and column, the filled numbers must add up to the total at the end. Any combination that matches all totals wins.';

  @override
  String get somaLines => 'Totals';

  @override
  String get gameQuadraName => 'Quadra';

  @override
  String get gameQuadraTagline => 'Each symbol once per row, column and box';

  @override
  String get gameFundeName => 'Fuse';

  @override
  String get gameFundeTagline =>
      'Swipe and merge numbers with four different rules';

  @override
  String get gameEncaixeName => 'Snap';

  @override
  String get gameEncaixeTagline => 'Fit pieces and complete rows and columns';

  @override
  String get fundeRuleDobro => 'Double';

  @override
  String get fundeRuleTrio => 'Triple';

  @override
  String get fundeRuleFibo => 'Fibo';

  @override
  String get fundeRuleMuralha => 'Walls';

  @override
  String get fundeRuleDobroDesc =>
      'Two equal tiles become double: 1+1=2, 2+2=4…';

  @override
  String get fundeRuleTrioDesc =>
      'Only three equal tiles in a row merge: 1,1,1 → 3; 3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc =>
      'Neighbours in the sequence 1, 1, 2, 3, 5, 8… add up';

  @override
  String get fundeRuleMuralhaDesc =>
      'Like Double, but fixed stones block the way';

  @override
  String get fundeHowTo =>
      'Swipe to move every tile. Tiles that match the chosen rule merge into one and score points. New tiles appear after each move; the game ends when nothing can move.';

  @override
  String get fundeBestTile => 'Best tile';

  @override
  String get encaixeHowTo =>
      'Drag pieces onto the grid. Full rows and columns clear and score; several at once score much more. Tap a piece to rotate it (uses a turn; clearing two lines at once earns another). The game ends when no piece fits.';

  @override
  String get encaixeLines => 'Lines';

  @override
  String get encaixeTurns => 'Turns';

  @override
  String get quadraHowTo =>
      'Tap an empty cell and pick a symbol. Each row, column and box must have each symbol exactly once. Correct entries in a row raise your combo; a mistake costs points and resets the combo. Use notes to mark candidates.';

  @override
  String get quadraNotes => 'Notes';

  @override
  String get quadraErase => 'Clear notes';

  @override
  String get sizeMassive => 'Massive';

  @override
  String get boardSizeLabel => 'Board size';

  @override
  String get ruleLabel => 'Rule';

  @override
  String get bestLabel => 'Best';

  @override
  String get newRecord => 'New record!';

  @override
  String get gameOverTitle => 'Game over';

  @override
  String get boardCleared => 'Grid complete!';

  @override
  String get newGame => 'New game';

  @override
  String get newGameConfirm => 'Start another game? This one won’t be saved.';

  @override
  String get generatingBoard => 'Building the board…';

  @override
  String get howToPlay => 'How to play';

  @override
  String get scoreModeTitle => 'Free play';

  @override
  String get scoreModeDesc =>
      'No levels: play until you are stuck and beat your record. Each size keeps its own record.';

  @override
  String get adTestTitle => 'Test ad';

  @override
  String get adTestBody =>
      'A real ad will show here once the app is published.';

  @override
  String get adCollect => 'Collect';

  @override
  String get storeTestTitle => 'Test purchase';

  @override
  String storeTestBody(int count) {
    return 'The store isn’t connected yet. Nothing is charged: you get $count test diamonds.';
  }

  @override
  String get storeTestConfirm => 'Get them';

  @override
  String get storeTestBanner =>
      'Store and ads are in test mode: nothing is charged. Real payments come with the store release.';

  @override
  String get itemNoEffect => 'This item has no effect right now';

  @override
  String get gameSettings => 'Game settings';

  @override
  String get itemReveal => 'Reveal';

  @override
  String get itemRevealDesc => 'Fills the selected cell with the right answer.';

  @override
  String get itemUndo => 'Undo';

  @override
  String get itemUndoDesc => 'Takes back your last move.';

  @override
  String get itemHammer => 'Hammer';

  @override
  String get itemHammerDesc => 'Pick one tile to smash.';

  @override
  String get itemShuffle => 'New hand';

  @override
  String get itemShuffleDesc => 'Swaps the three pieces in your hand.';

  @override
  String get itemBomb => 'Bomb';

  @override
  String get itemBombDesc => 'Pick where to blast: clears the area around it.';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopDiamonds => 'Diamonds';

  @override
  String get shopItems => 'Special items';

  @override
  String shopWatchAd(int count) {
    return 'Watch an ad: +$count diamonds';
  }

  @override
  String diamondsCount(int count) {
    return '$count diamonds';
  }

  @override
  String get getWithAd => 'Get it with an ad';

  @override
  String buyForDiamonds(int cost, int have) {
    return 'Use $cost diamonds (you have $have)';
  }

  @override
  String get reviveQuestion => 'Want to continue where you left off?';

  @override
  String get reviveWithAd => 'Continue with an ad';

  @override
  String get reviveNo => 'End game';

  @override
  String get sessionResumed => 'Game resumed where you left off';

  @override
  String get gotIt => 'Got it, let\'s play!';

  @override
  String dailyReward(int n) {
    return 'Daily prize: +$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '$days days in a row! Tomorrow is worth more.';
  }

  @override
  String dailyRewardHint(int n) {
    return 'Finish it and win $n 💎';
  }

  @override
  String get dailyRewardDone => 'Today\'s prize collected ✓';

  @override
  String get gameDesmontaName => 'Unbuild';

  @override
  String get gameDesmontaTagline =>
      'Tap the little cubes out along their arrows until the block is gone';

  @override
  String get desmontaHowTo =>
      'Drag your finger to turn the block. Tap a cube: it leaves along its arrow if nothing is in the way. Careful: moves and time are counted.';

  @override
  String get desmontaLeft => 'Cubes';

  @override
  String get movesLeftLabel => 'Moves';

  @override
  String get outOfTime => 'Time\'s up';

  @override
  String get outOfMoves => 'Out of moves';

  @override
  String get invertRotation => 'Invert rotation';

  @override
  String get resetView => 'Reset view';

  @override
  String get itemPick => 'Tweezers';

  @override
  String get itemPickDesc => 'Tap a piece to take it out, even if blocked.';

  @override
  String get itemMix => 'Shuffle arrows';

  @override
  String get itemMixDesc =>
      'Changes the arrows of the remaining pieces, always with a way out.';

  @override
  String get pickPrompt => 'Tap the piece you want to remove';

  @override
  String get appSubtitle => 'Mind challenges';

  @override
  String get hintButton => 'Hint';

  @override
  String get hintFree => 'free';

  @override
  String get hintAdShort => 'ad';

  @override
  String get hintTitle => 'Use a hint?';

  @override
  String get hintDesc =>
      'A hint shows a right move or marks what is wrong. Each hint takes one star off the level.';

  @override
  String get hintDailyNote => 'Daily challenge: 1st hint free, 2nd with an ad.';

  @override
  String get hintWatchAd => 'Watch an ad and use the hint';

  @override
  String get hintFreeUsed => 'Free daily challenge hint';

  @override
  String hintWrongMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cells in red are wrong',
      one: '1 cell in red is wrong',
    );
    return '$_temp0';
  }

  @override
  String get hintAllRight =>
      'Nothing wrong so far. The hand shows the next step.';

  @override
  String hintsUsedNote(int count) {
    return 'Hints used: $count (−$count ⭐)';
  }

  @override
  String get zoomReset => 'Normal size';

  @override
  String get gameSobeName => 'Rise';

  @override
  String get gameSobeTagline => 'Shoot blocks up and merge the equal ones';

  @override
  String get sobeHowTo =>
      'Tap a column to shoot the next block: it rises until it touches the last block in that column. Equal blocks touching (above or beside) merge and double, and can chain. The game ends when the next block fits in no column.';

  @override
  String get modeDailyHardDesc =>
      'One hard challenge a day, the same for everyone';

  @override
  String get rankingsTabDemo => 'Demo';

  @override
  String get rankingsTabMine => 'My results';

  @override
  String get rankingsDemoBanner =>
      'Demo ranking: fictional players so you can practice competing. Your real results are kept separately; real rankings arrive with online mode.';

  @override
  String get rankingsDailyBoard => 'Today\'s challenge';

  @override
  String get rankingsRecordsBoard => 'Records';

  @override
  String get rankingsByTime => 'Best times';

  @override
  String get rankingsByScore => 'Highest scores';

  @override
  String get rankingsEndlessNote => 'Best IQ Challenge run';

  @override
  String get rankingsYou => 'You';

  @override
  String rankingsPosition(int rank, int total) {
    return 'Your position: #$rank of $total';
  }

  @override
  String get rankingsNotPlayed =>
      'You\'re not on this board yet. Play to get in!';

  @override
  String goalNext(String name, String value) {
    return 'Next goal: beat $name ($value)';
  }

  @override
  String get goalTop => 'You\'re #1 on the demo board!';

  @override
  String goalEnter(String value) {
    return 'Goal: enter the board ($value)';
  }

  @override
  String yourRecord(String value) {
    return 'Your record: $value';
  }

  @override
  String yourBestTime(String value) {
    return 'Your best time: $value';
  }

  @override
  String demoRankShort(int rank) {
    return '#$rank in the demo ranking';
  }

  @override
  String get competeTitle => 'Compete';

  @override
  String bonusRecord(int n) {
    return 'New personal record: +$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return 'Stage $stage reached: +$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return 'Achievement: $name';
  }

  @override
  String get achClaimInProfile => 'Claim the prize in Profile › Achievements';

  @override
  String get achClaim => 'Claim';

  @override
  String achClaimAll(int n) {
    return 'Claim all ($n)';
  }

  @override
  String achSummary(int done, int total) {
    return '$done of $total unlocked';
  }

  @override
  String achToClaim(int n) {
    return '$n to claim';
  }

  @override
  String get achGeneral => 'General';

  @override
  String get achSecretName => 'Secret achievement';

  @override
  String get achSecretHint => 'Keep playing to discover it';

  @override
  String get achFirst => 'Finish your first game';

  @override
  String achPlays(int n) {
    return 'Finish $n games';
  }

  @override
  String achScore(String points) {
    return 'Score $points points in one game';
  }

  @override
  String achScoreEndless(String points) {
    return 'Score $points points in one IQ Challenge run';
  }

  @override
  String achDailyTime(String time) {
    return 'Finish a daily challenge in under $time';
  }

  @override
  String achStreak(int n) {
    return 'Clear $n stages in a row without losing';
  }

  @override
  String achDaily(int n) {
    return 'Finish $n daily challenges';
  }

  @override
  String achStages(int n) {
    return 'Clear $n stages of the trail';
  }

  @override
  String achStagesAll(int n) {
    return 'Clear the whole trail ($n stages)';
  }

  @override
  String achPerfect(int n) {
    return 'Get 3 stars without hints in $n stages';
  }

  @override
  String achTotalPlays(int n) {
    return 'Finish $n games in total';
  }

  @override
  String achExplorer(int n) {
    return 'Play all $n games';
  }

  @override
  String achDailyDays(int n) {
    return 'Do a daily challenge on $n different days';
  }

  @override
  String get achDailyFull => 'Finish every daily challenge on the same day';

  @override
  String achAvatars(int n) {
    return 'Collect $n profile icons';
  }

  @override
  String achClaimed(int n) {
    return 'Claim $n achievements';
  }

  @override
  String get achSecretOwl => 'Night owl: play between midnight and 5 a.m.';

  @override
  String get achSecretFlash =>
      'Lightning: clear a stage from 10 on in under 5 seconds';

  @override
  String get achSecretLucky => 'Lucky: finish with a score ending in 777';

  @override
  String get achSecretPure =>
      'Pure mind: finish a daily challenge with no hints, items or revives';

  @override
  String get achSecretComeback => 'Comeback: finish a game after continuing';

  @override
  String get achSecretBirthday =>
      'Anniversary: play one year after you started';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Silver';

  @override
  String get tierGold => 'Gold';

  @override
  String get tierDiamond => 'Diamond';

  @override
  String get rewardAvatar => 'Exclusive icon';

  @override
  String rewardTitle(String title) {
    return 'Title: $title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$n× $item';
  }

  @override
  String get rewardGot => 'Prize received!';

  @override
  String titleMaster(String game) {
    return '$game master';
  }

  @override
  String get titleExplorer => 'Explorer';

  @override
  String get titleMarathon => 'Marathoner';

  @override
  String get titleDailyHero => 'Daily hero';

  @override
  String get titleSpeedster => 'Speedster';

  @override
  String get titlePerfectionist => 'Perfectionist';

  @override
  String get titleUnstoppable => 'Unstoppable';

  @override
  String get titleCollector => 'Collector';

  @override
  String get titleLegend => 'Legend';

  @override
  String get titleNightOwl => 'Night owl';

  @override
  String get titleLightning => 'Lightning';

  @override
  String get titleChoose => 'Title';

  @override
  String get titleNone => 'No title';

  @override
  String get titlesEmpty => 'Unlock titles with achievements.';

  @override
  String get avatarChoose => 'Profile icon';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$n of $total icons';
  }

  @override
  String get avatarByAchievement => 'Unlocked by an achievement';

  @override
  String get avatarUse => 'Use';

  @override
  String get avatarInUse => 'In use';

  @override
  String get avatarFilterAll => 'All';

  @override
  String get avatarGroupAnimals => 'Animals';

  @override
  String get avatarGroupCharacters => 'Characters';

  @override
  String get avatarGroupObjects => 'Objects';

  @override
  String get avatarGroupFood => 'Food';

  @override
  String get avatarGroupNature => 'Nature';

  @override
  String get avatarGroupSports => 'Sports';

  @override
  String get avatarGroupSymbols => 'Symbols';

  @override
  String get avatarGroupDrawings => 'Drawings';

  @override
  String get shopAvatars => 'Profile icons';

  @override
  String shopAvatarsDesc(int n) {
    return '$n icons: animals, characters, drawings and more';
  }

  @override
  String shopAdLimit(int n) {
    return 'Ads with prizes: $n left today';
  }

  @override
  String get shopAdLimitReached =>
      'You\'ve watched every prize ad for today. Come back tomorrow!';

  @override
  String get backupIntro =>
      'Your progress is saved on this device and in Google\'s automatic backup, if it is on. To reinstall or switch phones safely, export a file and keep it in Drive, email or wherever you like.';

  @override
  String get backupExport => 'Export progress';

  @override
  String get backupExportSub =>
      'A file with achievements, diamonds, icons, records, levels and settings';

  @override
  String get backupImport => 'Import progress';

  @override
  String get backupImportSub =>
      'Replaces this device\'s progress with the file\'s';

  @override
  String get backupImportConfirmTitle => 'Import progress?';

  @override
  String get backupImportConfirm =>
      'This device\'s current progress will be replaced by the file\'s. If you change your mind, you can undo it on this screen.';

  @override
  String get backupImportAction => 'Import';

  @override
  String get backupUndo => 'Undo last import';

  @override
  String get backupUndoSub =>
      'Goes back to the progress from before the import';

  @override
  String get backupExported => 'File saved';

  @override
  String get backupImported => 'Progress restored';

  @override
  String get backupUndone => 'Import undone';

  @override
  String get backupInvalid => 'Invalid or damaged file';

  @override
  String get backupNewer =>
      'This file comes from a newer version of the app. Update the app and try again.';

  @override
  String get backupError => 'Could not access the file';

  @override
  String get backupCopyTitle => 'Your progress code';

  @override
  String get backupCopyText =>
      'Copy this code and keep it somewhere safe (email, notes, Drive).';

  @override
  String get backupCopy => 'Copy';

  @override
  String get backupCopied => 'Copied';

  @override
  String get backupPasteTitle => 'Paste your progress code';

  @override
  String get backupOnlineNote =>
      'Phone-to-phone transfer that deactivates the old device comes with the online account. Until then, the file is for restoring your own progress.';

  @override
  String get itemUpgrade => 'Level up';

  @override
  String get itemUpgradeDesc => 'Pick a tile: it goes up one level.';

  @override
  String get itemLine => 'Bolt';

  @override
  String get itemLineDesc => 'Pick a cell: clears its row and column.';

  @override
  String get itemReshuffle => 'Shuffle';

  @override
  String get itemReshuffleDesc =>
      'Moves the tiles on the board to random places.';

  @override
  String aimPrompt(String item) {
    return 'Tap where to use: $item';
  }

  @override
  String get aimConfirm => 'Use';

  @override
  String get aimNothingHere => 'Nothing to hit here. Tap somewhere else.';

  @override
  String dailyGoalTile(String target, int moves) {
    return 'Goal: make the $target tile within $moves moves';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return 'Goal: clear $target lines within $moves pieces';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now of $target · $left moves left';
  }

  @override
  String get dailyGoalDone => 'Goal reached!';

  @override
  String get dailyGoalMissed => 'Goal not reached';

  @override
  String dailyGoalScoreDone(int left) {
    return '1000 pts for the goal + bonus for $left moves left';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return 'You got $percent% of the way';
  }

  @override
  String get dailyGoalNoItems =>
      'No items or revives in the daily: everyone plays the same.';

  @override
  String get dailyGiveUpConfirm =>
      'Restarting ends this attempt, and it counts as today’s result. Later tries are practice.';

  @override
  String get somaHintOver =>
      'Some totals are over the target (in red). Fix them before asking for a hint.';

  @override
  String get somaHintRevealed =>
      'The hint fixed one cell (blue outline). It stays locked.';

  @override
  String get sobeRuleIma => 'Magnet';

  @override
  String get sobeRuleDobroDesc =>
      'Two touching equal blocks merge and double: 2+2=4';

  @override
  String get sobeRuleTrioDesc =>
      'Only three or more connected equal blocks merge: 3,3,3 → 9';

  @override
  String get sobeRuleImaDesc =>
      'Like Double, but sometimes a magnet comes: it copies the block it touches and pulls in equal blocks from the same row and column';

  @override
  String get calendarTooltip => 'Calendar and challenges';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarTabPresence => 'Check-in';

  @override
  String get calendarTabChallenges => 'Challenges';

  @override
  String get checkInButton => 'Check in for today';

  @override
  String get checkInDone => 'Today\'s check-in confirmed ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return 'Every day: $diamonds 💎 and $xp XP';
  }

  @override
  String get claimChecking => 'Checking the date…';

  @override
  String get claimOffline =>
      'No internet. Connect to confirm the date and get the prize.';

  @override
  String get claimWrongDate =>
      'Your device date doesn\'t match the internet date. Turn on automatic date and time.';

  @override
  String presenceStreak(int n) {
    return 'Streak: $n days';
  }

  @override
  String newDayAt(String time) {
    return 'New day at $time (same for everyone)';
  }

  @override
  String get weekTitle => 'This week';

  @override
  String get weekChestHint =>
      'Check in all 7 days (Mon to Sun) to open the weekly chest.';

  @override
  String get monthChestHint =>
      'Check in every day of the month to open the big chest.';

  @override
  String get chestReady => 'Chest ready! Tap to open';

  @override
  String get chestOpened => 'Chest opened ✓';

  @override
  String get chestMissed => 'A day was missed: this chest stays closed.';

  @override
  String get prizeTitle => 'You got';

  @override
  String prizeDiamonds(int n) {
    return '+$n 💎';
  }

  @override
  String prizeItem(int n, String item) {
    return '$n× $item';
  }

  @override
  String xpGained(int n) {
    return '+$n XP';
  }

  @override
  String get challengesDaily => 'Today\'s challenges';

  @override
  String get challengesMonthly => 'This month\'s challenges';

  @override
  String get challengesDailyNote => 'Same for everyone. Each one gives items.';

  @override
  String dailyTrioBonus(int diamonds) {
    return 'Finish all 3: +$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return 'Finish all 4: +$diamonds 💎 and items';
  }

  @override
  String get claimButton => 'Collect';

  @override
  String chStages(int n) {
    return 'Win $n trail levels';
  }

  @override
  String chStagesIn(int n, String game) {
    return 'Win $n levels in $game';
  }

  @override
  String chStars3(int n) {
    return 'Win $n levels with 3 stars';
  }

  @override
  String chPure(int n) {
    return 'Win $n levels without hints or items';
  }

  @override
  String chDailies(int n) {
    return 'Finish the daily challenge of $n games';
  }

  @override
  String chEndless(int n, String mode) {
    return 'Finish $n runs in $mode mode';
  }

  @override
  String chScore(int n) {
    return 'Play $n rounds of score games';
  }

  @override
  String chGames(int n) {
    return 'Play $n different games';
  }

  @override
  String chXp(int n) {
    return 'Earn $n XP by playing';
  }

  @override
  String chTrios(int n) {
    return 'Finish all 3 daily challenges on $n days';
  }

  @override
  String chAchievements(int n) {
    return 'Claim $n achievements';
  }

  @override
  String chLogins(int n) {
    return 'Check in on $n days';
  }

  @override
  String levelLabel(int n) {
    return 'Level $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => 'Max level';

  @override
  String levelUp(int n) {
    return 'Reached level $n!';
  }

  @override
  String rankUp(String name, int diamonds) {
    return 'New rank: $name (+$diamonds 💎)';
  }

  @override
  String get ranksTitle => 'Ranks';

  @override
  String nextRankAt(String name, int n) {
    return 'Next: $name at level $n';
  }

  @override
  String rankPrize(int n) {
    return 'Prize: $n 💎';
  }

  @override
  String get xpHowTitle => 'How to earn XP';

  @override
  String get xpHowStages =>
      'New trail level: 10 to 40 XP (harder gives more; +15% per extra star)';

  @override
  String get xpHowDaily =>
      'Each game\'s daily challenge: 40 XP (+10 without help)';

  @override
  String get xpHowPlays => 'IQ Challenge and score games: 5 to 50 XP by score';

  @override
  String get xpHowAchievements => 'Achievements: 40 to 600 XP';

  @override
  String get xpHowCalendar => 'Check-ins, chests and challenges: 10 to 500 XP';

  @override
  String dailyDoubleAd(int n) {
    return 'Double with an ad (+$n 💎)';
  }

  @override
  String get dailyDoubled => 'Prize doubled ✓';
}
