// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Jogo Cell';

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
  String get homeDailySubtitle => 'Same puzzle for everyone today';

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
  String get gamePinosName => 'Pins';

  @override
  String get gamePinosTagline => 'Pull the pins and free the planks';

  @override
  String get gamePilhaName => 'Stack';

  @override
  String get gamePilhaTagline => 'Match free pairs, layer by layer';

  @override
  String get gameSomaName => 'Sum';

  @override
  String get gameSomaTagline => 'Fill the grid so every total adds up';

  @override
  String get modeCampaign => 'Campaign';

  @override
  String get modeEndless => 'Endless';

  @override
  String get modeDaily => 'Daily';

  @override
  String get modeCampaignDesc =>
      '250 levels in a single path, harder as you go';

  @override
  String get modeEndlessDesc =>
      'Endless puzzles that get harder as you solve them';

  @override
  String get modeDailyDesc => 'One shared puzzle per day';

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
  String get statBestEndless => 'Best endless score';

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
  String get settingsBackupSoon => 'Export and import arrive in a later stage.';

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
      'Tap a block to slide it along its arrow. It only leaves if the way to the edge is clear. Purple blocks turn each time a block leaves.';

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
      'Tap a pin to pull it out. Pins under a plank must wait. When a plank loses all its pins, it falls. Three pins of the same color in the tray disappear; if the tray fills up, you lose.';

  @override
  String get pinosPinsLeft => 'Pins';

  @override
  String get pinosTrayFull => 'Tray full!';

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
}
