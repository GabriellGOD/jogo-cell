import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Massive IQ'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get navGames;

  /// No description provided for @navRankings.
  ///
  /// In en, this message translates to:
  /// **'Rankings'**
  String get navRankings;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcome;

  /// No description provided for @homeDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get homeDailyTitle;

  /// No description provided for @homeDailySubtitle.
  ///
  /// In en, this message translates to:
  /// **'The same challenge for everyone today'**
  String get homeDailySubtitle;

  /// No description provided for @homeAllGames.
  ///
  /// In en, this message translates to:
  /// **'All games'**
  String get homeAllGames;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @gameTramaName.
  ///
  /// In en, this message translates to:
  /// **'Trama'**
  String get gameTramaName;

  /// No description provided for @gameTramaTagline.
  ///
  /// In en, this message translates to:
  /// **'Connect matching dots and fill the whole board'**
  String get gameTramaTagline;

  /// No description provided for @gameSaidaName.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get gameSaidaName;

  /// No description provided for @gameSaidaTagline.
  ///
  /// In en, this message translates to:
  /// **'Slide each block out along its arrow'**
  String get gameSaidaTagline;

  /// No description provided for @gamePinosName.
  ///
  /// In en, this message translates to:
  /// **'Screws'**
  String get gamePinosName;

  /// No description provided for @gamePinosTagline.
  ///
  /// In en, this message translates to:
  /// **'Unscrew the bolts and drop the planks'**
  String get gamePinosTagline;

  /// No description provided for @gamePilhaName.
  ///
  /// In en, this message translates to:
  /// **'Mahjong Stack'**
  String get gamePilhaName;

  /// No description provided for @gamePilhaTagline.
  ///
  /// In en, this message translates to:
  /// **'Pair mahjong: clear the table layer by layer'**
  String get gamePilhaTagline;

  /// No description provided for @gameSomaName.
  ///
  /// In en, this message translates to:
  /// **'Sum'**
  String get gameSomaName;

  /// No description provided for @gameSomaTagline.
  ///
  /// In en, this message translates to:
  /// **'Fill the grid so every total adds up'**
  String get gameSomaTagline;

  /// No description provided for @modeCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get modeCampaign;

  /// No description provided for @modeEndless.
  ///
  /// In en, this message translates to:
  /// **'Endless'**
  String get modeEndless;

  /// No description provided for @modeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get modeDaily;

  /// No description provided for @modeCampaignDesc.
  ///
  /// In en, this message translates to:
  /// **'250 levels in a single path, harder as you go'**
  String get modeCampaignDesc;

  /// No description provided for @modeEndlessDesc.
  ///
  /// In en, this message translates to:
  /// **'Endless puzzles that get harder as you solve them'**
  String get modeEndlessDesc;

  /// No description provided for @modeDailyDesc.
  ///
  /// In en, this message translates to:
  /// **'One massive shared puzzle per day'**
  String get modeDailyDesc;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyExtreme.
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get difficultyExtreme;

  /// No description provided for @difficultyCompetitive.
  ///
  /// In en, this message translates to:
  /// **'Competitive'**
  String get difficultyCompetitive;

  /// No description provided for @levelSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levelSelectTitle;

  /// No description provided for @levelLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get levelLocked;

  /// No description provided for @gameInDevelopment.
  ///
  /// In en, this message translates to:
  /// **'This game is still being built. It arrives in the next stage.'**
  String get gameInDevelopment;

  /// No description provided for @rankingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rankings'**
  String get rankingsTitle;

  /// No description provided for @rankingsOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Online rankings are not available yet. These are your best results on this device.'**
  String get rankingsOfflineBanner;

  /// No description provided for @rankingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results yet. Play a game to see your scores here.'**
  String get rankingsEmpty;

  /// No description provided for @periodDaily.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodDaily;

  /// No description provided for @periodWeekly.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodWeekly;

  /// No description provided for @periodMonthly.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodMonthly;

  /// No description provided for @periodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAllTime;

  /// No description provided for @rankingsAllGames.
  ///
  /// In en, this message translates to:
  /// **'All games'**
  String get rankingsAllGames;

  /// No description provided for @movesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move} other{{count} moves}}'**
  String movesCount(num count);

  /// No description provided for @pointsCount.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String pointsCount(int points);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profilePlayerId.
  ///
  /// In en, this message translates to:
  /// **'Player ID'**
  String get profilePlayerId;

  /// No description provided for @profileNicknameLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Reserved on this device. It will be confirmed worldwide when online features launch.'**
  String get profileNicknameLocalNote;

  /// No description provided for @statGamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get statGamesPlayed;

  /// No description provided for @statLevelsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Levels completed'**
  String get statLevelsCompleted;

  /// No description provided for @statPlayTime.
  ///
  /// In en, this message translates to:
  /// **'Play time'**
  String get statPlayTime;

  /// No description provided for @statBestEndless.
  ///
  /// In en, this message translates to:
  /// **'Best endless score'**
  String get statBestEndless;

  /// No description provided for @statDailyStreak.
  ///
  /// In en, this message translates to:
  /// **'Daily streak'**
  String get statDailyStreak;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Achievements arrive with the first game.'**
  String get achievementsEmpty;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsHaptics;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup and transfer'**
  String get settingsBackup;

  /// No description provided for @settingsBackupSoon.
  ///
  /// In en, this message translates to:
  /// **'Export and import your progress'**
  String get settingsBackupSoon;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyText.
  ///
  /// In en, this message translates to:
  /// **'We don\'t collect email, phone number or name. Your progress stays on this device.'**
  String get settingsPrivacyText;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @nicknameTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your nickname'**
  String get nicknameTitle;

  /// No description provided for @nicknameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is how other players will see you. No email or password needed.'**
  String get nicknameSubtitle;

  /// No description provided for @nicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameHint;

  /// No description provided for @nicknameRules.
  ///
  /// In en, this message translates to:
  /// **'3 to 16 letters, numbers, _ or .'**
  String get nicknameRules;

  /// No description provided for @nicknameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start playing'**
  String get nicknameConfirm;

  /// No description provided for @nicknameAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get nicknameAvailable;

  /// No description provided for @nicknameErrorTooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short'**
  String get nicknameErrorTooShort;

  /// No description provided for @nicknameErrorTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long'**
  String get nicknameErrorTooLong;

  /// No description provided for @nicknameErrorInvalidChars.
  ///
  /// In en, this message translates to:
  /// **'Use only letters, numbers, _ and .'**
  String get nicknameErrorInvalidChars;

  /// No description provided for @nicknameErrorMixedScripts.
  ///
  /// In en, this message translates to:
  /// **'Don\'t mix alphabets in one name'**
  String get nicknameErrorMixedScripts;

  /// No description provided for @nicknameErrorReserved.
  ///
  /// In en, this message translates to:
  /// **'This name is reserved'**
  String get nicknameErrorReserved;

  /// No description provided for @nicknameErrorOffensive.
  ///
  /// In en, this message translates to:
  /// **'This name is not allowed'**
  String get nicknameErrorOffensive;

  /// No description provided for @nicknameErrorTaken.
  ///
  /// In en, this message translates to:
  /// **'Already taken'**
  String get nicknameErrorTaken;

  /// No description provided for @nicknameChange.
  ///
  /// In en, this message translates to:
  /// **'Change nickname'**
  String get nicknameChange;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @tramaMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get tramaMoves;

  /// No description provided for @tramaFilled.
  ///
  /// In en, this message translates to:
  /// **'Filled'**
  String get tramaFilled;

  /// No description provided for @tramaPairs.
  ///
  /// In en, this message translates to:
  /// **'Pairs'**
  String get tramaPairs;

  /// No description provided for @tramaTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get tramaTime;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @levelComplete.
  ///
  /// In en, this message translates to:
  /// **'Level complete!'**
  String get levelComplete;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreLabel;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelTitle(int level);

  /// No description provided for @endlessRunOver.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get endlessRunOver;

  /// No description provided for @endlessSolved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 puzzle solved} other{{count} puzzles solved}}'**
  String endlessSolved(num count);

  /// No description provided for @comboLabel.
  ///
  /// In en, this message translates to:
  /// **'Combo'**
  String get comboLabel;

  /// No description provided for @dailyPracticeNote.
  ///
  /// In en, this message translates to:
  /// **'You already played today\'s challenge. This round is practice and won\'t change your result.'**
  String get dailyPracticeNote;

  /// No description provided for @copyResult.
  ///
  /// In en, this message translates to:
  /// **'Copy result'**
  String get copyResult;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @dailyShareText.
  ///
  /// In en, this message translates to:
  /// **'{game} daily · {difficulty}: {score} pts, {moves} moves, {time}'**
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  );

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @seedLabel.
  ///
  /// In en, this message translates to:
  /// **'Seed {seed}'**
  String seedLabel(String seed);

  /// No description provided for @tramaHowTo.
  ///
  /// In en, this message translates to:
  /// **'Connect each pair of matching dots. Paths can\'t cross, and every cell must be filled.'**
  String get tramaHowTo;

  /// No description provided for @starsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 stars'**
  String starsLabel(int count);

  /// No description provided for @outOfLives.
  ///
  /// In en, this message translates to:
  /// **'Out of lives'**
  String get outOfLives;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @livesLabel.
  ///
  /// In en, this message translates to:
  /// **'Lives'**
  String get livesLabel;

  /// No description provided for @saidaHowTo.
  ///
  /// In en, this message translates to:
  /// **'Tap a block to slide it along its arrow. It only leaves if the path to the edge is clear. Blue blocks have another one underneath; purple ones turn whenever a block leaves.'**
  String get saidaHowTo;

  /// No description provided for @saidaBlocksLeft.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get saidaBlocksLeft;

  /// No description provided for @mistakesLabel.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get mistakesLabel;

  /// No description provided for @continueStage.
  ///
  /// In en, this message translates to:
  /// **'Continue · Level {stage}'**
  String continueStage(int stage);

  /// No description provided for @trailProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} levels completed'**
  String trailProgress(int done, int total);

  /// No description provided for @allLevels.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get allLevels;

  /// No description provided for @pinosHowTo.
  ///
  /// In en, this message translates to:
  /// **'Tap a screw to take it out. Screws under a plank must wait. When a plank loses all its screws, it falls. Three screws of the same color in the box disappear; if the box fills up, you lose.'**
  String get pinosHowTo;

  /// No description provided for @pinosPinsLeft.
  ///
  /// In en, this message translates to:
  /// **'Screws'**
  String get pinosPinsLeft;

  /// No description provided for @pinosTrayFull.
  ///
  /// In en, this message translates to:
  /// **'Box full!'**
  String get pinosTrayFull;

  /// No description provided for @pilhaHowTo.
  ///
  /// In en, this message translates to:
  /// **'Tap two free tiles with the same symbol to clear them. A tile is free when nothing is on top of it and its left or right side is open. Faded tiles are still stuck.'**
  String get pilhaHowTo;

  /// No description provided for @pilhaTilesLeft.
  ///
  /// In en, this message translates to:
  /// **'Tiles'**
  String get pilhaTilesLeft;

  /// No description provided for @pilhaStuck.
  ///
  /// In en, this message translates to:
  /// **'No free pairs left!'**
  String get pilhaStuck;

  /// No description provided for @somaHowTo.
  ///
  /// In en, this message translates to:
  /// **'Tap cells to fill them. In every row and column, the filled numbers must add up to the total at the end. Any combination that matches all totals wins.'**
  String get somaHowTo;

  /// No description provided for @somaLines.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get somaLines;

  /// No description provided for @gameQuadraName.
  ///
  /// In en, this message translates to:
  /// **'Quadra'**
  String get gameQuadraName;

  /// No description provided for @gameQuadraTagline.
  ///
  /// In en, this message translates to:
  /// **'Each symbol once per row, column and box'**
  String get gameQuadraTagline;

  /// No description provided for @gameFundeName.
  ///
  /// In en, this message translates to:
  /// **'Fuse'**
  String get gameFundeName;

  /// No description provided for @gameFundeTagline.
  ///
  /// In en, this message translates to:
  /// **'Swipe and merge numbers with four different rules'**
  String get gameFundeTagline;

  /// No description provided for @gameEncaixeName.
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get gameEncaixeName;

  /// No description provided for @gameEncaixeTagline.
  ///
  /// In en, this message translates to:
  /// **'Fit pieces and complete rows and columns'**
  String get gameEncaixeTagline;

  /// No description provided for @fundeRuleDobro.
  ///
  /// In en, this message translates to:
  /// **'Double'**
  String get fundeRuleDobro;

  /// No description provided for @fundeRuleTrio.
  ///
  /// In en, this message translates to:
  /// **'Triple'**
  String get fundeRuleTrio;

  /// No description provided for @fundeRuleFibo.
  ///
  /// In en, this message translates to:
  /// **'Fibo'**
  String get fundeRuleFibo;

  /// No description provided for @fundeRuleMuralha.
  ///
  /// In en, this message translates to:
  /// **'Walls'**
  String get fundeRuleMuralha;

  /// No description provided for @fundeRuleDobroDesc.
  ///
  /// In en, this message translates to:
  /// **'Two equal tiles become double: 1+1=2, 2+2=4…'**
  String get fundeRuleDobroDesc;

  /// No description provided for @fundeRuleTrioDesc.
  ///
  /// In en, this message translates to:
  /// **'Only three equal tiles in a row merge: 1,1,1 → 3; 3,3,3 → 9'**
  String get fundeRuleTrioDesc;

  /// No description provided for @fundeRuleFiboDesc.
  ///
  /// In en, this message translates to:
  /// **'Neighbours in the sequence 1, 1, 2, 3, 5, 8… add up'**
  String get fundeRuleFiboDesc;

  /// No description provided for @fundeRuleMuralhaDesc.
  ///
  /// In en, this message translates to:
  /// **'Like Double, but fixed stones block the way'**
  String get fundeRuleMuralhaDesc;

  /// No description provided for @fundeHowTo.
  ///
  /// In en, this message translates to:
  /// **'Swipe to move every tile. Tiles that match the chosen rule merge into one and score points. New tiles appear after each move; the game ends when nothing can move.'**
  String get fundeHowTo;

  /// No description provided for @fundeBestTile.
  ///
  /// In en, this message translates to:
  /// **'Best tile'**
  String get fundeBestTile;

  /// No description provided for @encaixeHowTo.
  ///
  /// In en, this message translates to:
  /// **'Drag pieces onto the grid. Full rows and columns clear and score; several at once score much more. Tap a piece to rotate it (uses a turn; clearing two lines at once earns another). The game ends when no piece fits.'**
  String get encaixeHowTo;

  /// No description provided for @encaixeLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get encaixeLines;

  /// No description provided for @encaixeTurns.
  ///
  /// In en, this message translates to:
  /// **'Turns'**
  String get encaixeTurns;

  /// No description provided for @quadraHowTo.
  ///
  /// In en, this message translates to:
  /// **'Tap an empty cell and pick a symbol. Each row, column and box must have each symbol exactly once. Correct entries in a row raise your combo; a mistake costs points and resets the combo. Use notes to mark candidates.'**
  String get quadraHowTo;

  /// No description provided for @quadraNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get quadraNotes;

  /// No description provided for @quadraErase.
  ///
  /// In en, this message translates to:
  /// **'Clear notes'**
  String get quadraErase;

  /// No description provided for @sizeMassive.
  ///
  /// In en, this message translates to:
  /// **'Massive'**
  String get sizeMassive;

  /// No description provided for @boardSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Board size'**
  String get boardSizeLabel;

  /// No description provided for @ruleLabel.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get ruleLabel;

  /// No description provided for @bestLabel.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get bestLabel;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New record!'**
  String get newRecord;

  /// No description provided for @gameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOverTitle;

  /// No description provided for @boardCleared.
  ///
  /// In en, this message translates to:
  /// **'Grid complete!'**
  String get boardCleared;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @newGameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start another game? This one won’t be saved.'**
  String get newGameConfirm;

  /// No description provided for @generatingBoard.
  ///
  /// In en, this message translates to:
  /// **'Building the board…'**
  String get generatingBoard;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @scoreModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free play'**
  String get scoreModeTitle;

  /// No description provided for @scoreModeDesc.
  ///
  /// In en, this message translates to:
  /// **'No levels: play until you are stuck and beat your record. Each size keeps its own record.'**
  String get scoreModeDesc;

  /// No description provided for @adTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test ad'**
  String get adTestTitle;

  /// No description provided for @adTestBody.
  ///
  /// In en, this message translates to:
  /// **'A real ad will show here once the app is published.'**
  String get adTestBody;

  /// No description provided for @adCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get adCollect;

  /// No description provided for @storeTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test purchase'**
  String get storeTestTitle;

  /// No description provided for @storeTestBody.
  ///
  /// In en, this message translates to:
  /// **'The store isn’t connected yet. Nothing is charged: you get {count} test diamonds.'**
  String storeTestBody(int count);

  /// No description provided for @storeTestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Get them'**
  String get storeTestConfirm;

  /// No description provided for @storeTestBanner.
  ///
  /// In en, this message translates to:
  /// **'Store and ads are in test mode: nothing is charged. Real payments come with the store release.'**
  String get storeTestBanner;

  /// No description provided for @itemNoEffect.
  ///
  /// In en, this message translates to:
  /// **'This item has no effect right now'**
  String get itemNoEffect;

  /// No description provided for @gameSettings.
  ///
  /// In en, this message translates to:
  /// **'Game settings'**
  String get gameSettings;

  /// No description provided for @itemReveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get itemReveal;

  /// No description provided for @itemRevealDesc.
  ///
  /// In en, this message translates to:
  /// **'Fills the selected cell with the right answer.'**
  String get itemRevealDesc;

  /// No description provided for @itemUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get itemUndo;

  /// No description provided for @itemUndoDesc.
  ///
  /// In en, this message translates to:
  /// **'Takes back your last move.'**
  String get itemUndoDesc;

  /// No description provided for @itemHammer.
  ///
  /// In en, this message translates to:
  /// **'Hammer'**
  String get itemHammer;

  /// No description provided for @itemHammerDesc.
  ///
  /// In en, this message translates to:
  /// **'Smashes the three smallest tiles.'**
  String get itemHammerDesc;

  /// No description provided for @itemShuffle.
  ///
  /// In en, this message translates to:
  /// **'New hand'**
  String get itemShuffle;

  /// No description provided for @itemShuffleDesc.
  ///
  /// In en, this message translates to:
  /// **'Swaps the three pieces in your hand.'**
  String get itemShuffleDesc;

  /// No description provided for @itemBomb.
  ///
  /// In en, this message translates to:
  /// **'Bomb'**
  String get itemBomb;

  /// No description provided for @itemBombDesc.
  ///
  /// In en, this message translates to:
  /// **'Clears the fullest area of the board.'**
  String get itemBombDesc;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// No description provided for @shopDiamonds.
  ///
  /// In en, this message translates to:
  /// **'Diamonds'**
  String get shopDiamonds;

  /// No description provided for @shopItems.
  ///
  /// In en, this message translates to:
  /// **'Special items'**
  String get shopItems;

  /// No description provided for @shopWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad: +{count} diamonds'**
  String shopWatchAd(int count);

  /// No description provided for @diamondsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} diamonds'**
  String diamondsCount(int count);

  /// No description provided for @getWithAd.
  ///
  /// In en, this message translates to:
  /// **'Get it with an ad'**
  String get getWithAd;

  /// No description provided for @buyForDiamonds.
  ///
  /// In en, this message translates to:
  /// **'Use {cost} diamonds (you have {have})'**
  String buyForDiamonds(int cost, int have);

  /// No description provided for @reviveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Want to continue where you left off?'**
  String get reviveQuestion;

  /// No description provided for @reviveWithAd.
  ///
  /// In en, this message translates to:
  /// **'Continue with an ad'**
  String get reviveWithAd;

  /// No description provided for @reviveNo.
  ///
  /// In en, this message translates to:
  /// **'End game'**
  String get reviveNo;

  /// No description provided for @sessionResumed.
  ///
  /// In en, this message translates to:
  /// **'Game resumed where you left off'**
  String get sessionResumed;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it, let\'s play!'**
  String get gotIt;

  /// No description provided for @dailyReward.
  ///
  /// In en, this message translates to:
  /// **'Daily prize: +{n} 💎'**
  String dailyReward(int n);

  /// No description provided for @dailyStreak.
  ///
  /// In en, this message translates to:
  /// **'{days} days in a row! Tomorrow is worth more.'**
  String dailyStreak(int days);

  /// No description provided for @dailyRewardHint.
  ///
  /// In en, this message translates to:
  /// **'Finish it and win {n} 💎'**
  String dailyRewardHint(int n);

  /// No description provided for @dailyRewardDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prize collected ✓'**
  String get dailyRewardDone;

  /// No description provided for @gameDesmontaName.
  ///
  /// In en, this message translates to:
  /// **'Unbuild'**
  String get gameDesmontaName;

  /// No description provided for @gameDesmontaTagline.
  ///
  /// In en, this message translates to:
  /// **'Tap the little cubes out along their arrows until the block is gone'**
  String get gameDesmontaTagline;

  /// No description provided for @desmontaHowTo.
  ///
  /// In en, this message translates to:
  /// **'Drag your finger to turn the block. Tap a cube: it leaves along its arrow if nothing is in the way. Careful: moves and time are counted.'**
  String get desmontaHowTo;

  /// No description provided for @desmontaLeft.
  ///
  /// In en, this message translates to:
  /// **'Cubes'**
  String get desmontaLeft;

  /// No description provided for @movesLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get movesLeftLabel;

  /// No description provided for @outOfTime.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up'**
  String get outOfTime;

  /// No description provided for @outOfMoves.
  ///
  /// In en, this message translates to:
  /// **'Out of moves'**
  String get outOfMoves;

  /// No description provided for @invertRotation.
  ///
  /// In en, this message translates to:
  /// **'Invert rotation'**
  String get invertRotation;

  /// No description provided for @resetView.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get resetView;

  /// No description provided for @itemPick.
  ///
  /// In en, this message translates to:
  /// **'Tweezers'**
  String get itemPick;

  /// No description provided for @itemPickDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap a piece to take it out, even if blocked.'**
  String get itemPickDesc;

  /// No description provided for @itemMix.
  ///
  /// In en, this message translates to:
  /// **'Shuffle arrows'**
  String get itemMix;

  /// No description provided for @itemMixDesc.
  ///
  /// In en, this message translates to:
  /// **'Changes the arrows of the remaining pieces, always with a way out.'**
  String get itemMixDesc;

  /// No description provided for @pickPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap the piece you want to remove'**
  String get pickPrompt;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mind challenges'**
  String get appSubtitle;

  /// No description provided for @hintButton.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hintButton;

  /// No description provided for @hintFree.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get hintFree;

  /// No description provided for @hintAdShort.
  ///
  /// In en, this message translates to:
  /// **'ad'**
  String get hintAdShort;

  /// No description provided for @hintTitle.
  ///
  /// In en, this message translates to:
  /// **'Use a hint?'**
  String get hintTitle;

  /// No description provided for @hintDesc.
  ///
  /// In en, this message translates to:
  /// **'A hint shows a right move or marks what is wrong. Each hint takes one star off the level.'**
  String get hintDesc;

  /// No description provided for @hintDailyNote.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge: 1st hint free, 2nd with an ad.'**
  String get hintDailyNote;

  /// No description provided for @hintWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad and use the hint'**
  String get hintWatchAd;

  /// No description provided for @hintFreeUsed.
  ///
  /// In en, this message translates to:
  /// **'Free daily challenge hint'**
  String get hintFreeUsed;

  /// No description provided for @hintWrongMarked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cell in red is wrong} other{{count} cells in red are wrong}}'**
  String hintWrongMarked(int count);

  /// No description provided for @hintAllRight.
  ///
  /// In en, this message translates to:
  /// **'Nothing wrong so far. The hand shows the next step.'**
  String get hintAllRight;

  /// No description provided for @hintsUsedNote.
  ///
  /// In en, this message translates to:
  /// **'Hints used: {count} (−{count} ⭐)'**
  String hintsUsedNote(int count);

  /// No description provided for @zoomReset.
  ///
  /// In en, this message translates to:
  /// **'Normal size'**
  String get zoomReset;

  /// No description provided for @gameSobeName.
  ///
  /// In en, this message translates to:
  /// **'Rise'**
  String get gameSobeName;

  /// No description provided for @gameSobeTagline.
  ///
  /// In en, this message translates to:
  /// **'Shoot blocks up and merge the equal ones'**
  String get gameSobeTagline;

  /// No description provided for @sobeHowTo.
  ///
  /// In en, this message translates to:
  /// **'Tap a column to shoot the next block: it rises until it touches the last block in that column. Equal blocks touching (above or beside) merge and double, and can chain. The game ends when the next block fits in no column.'**
  String get sobeHowTo;

  /// No description provided for @modeDailyHardDesc.
  ///
  /// In en, this message translates to:
  /// **'One hard challenge a day, the same for everyone'**
  String get modeDailyHardDesc;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved on this device and in Google\'s automatic backup, if it is on. To reinstall or switch phones safely, export a file and keep it in Drive, email or wherever you like.'**
  String get backupIntro;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export progress'**
  String get backupExport;

  /// No description provided for @backupExportSub.
  ///
  /// In en, this message translates to:
  /// **'A file with achievements, diamonds, icons, records, levels and settings'**
  String get backupExportSub;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import progress'**
  String get backupImport;

  /// No description provided for @backupImportSub.
  ///
  /// In en, this message translates to:
  /// **'Replaces this device\'s progress with the file\'s'**
  String get backupImportSub;

  /// No description provided for @backupImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import progress?'**
  String get backupImportConfirmTitle;

  /// No description provided for @backupImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'This device\'s current progress will be replaced by the file\'s. If you change your mind, you can undo it on this screen.'**
  String get backupImportConfirm;

  /// No description provided for @backupImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get backupImportAction;

  /// No description provided for @backupUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo last import'**
  String get backupUndo;

  /// No description provided for @backupUndoSub.
  ///
  /// In en, this message translates to:
  /// **'Goes back to the progress from before the import'**
  String get backupUndoSub;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get backupExported;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'Progress restored'**
  String get backupImported;

  /// No description provided for @backupUndone.
  ///
  /// In en, this message translates to:
  /// **'Import undone'**
  String get backupUndone;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid or damaged file'**
  String get backupInvalid;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'This file comes from a newer version of the app. Update the app and try again.'**
  String get backupNewer;

  /// No description provided for @backupError.
  ///
  /// In en, this message translates to:
  /// **'Could not access the file'**
  String get backupError;

  /// No description provided for @backupCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress code'**
  String get backupCopyTitle;

  /// No description provided for @backupCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy this code and keep it somewhere safe (email, notes, Drive).'**
  String get backupCopyText;

  /// No description provided for @backupCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get backupCopy;

  /// No description provided for @backupCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get backupCopied;

  /// No description provided for @backupPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste your progress code'**
  String get backupPasteTitle;

  /// No description provided for @backupOnlineNote.
  ///
  /// In en, this message translates to:
  /// **'Phone-to-phone transfer that deactivates the old device comes with the online account. Until then, the file is for restoring your own progress.'**
  String get backupOnlineNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
