// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Jogo Cell';

  @override
  String get navHome => 'Start';

  @override
  String get navGames => 'Spiele';

  @override
  String get navRankings => 'Ranglisten';

  @override
  String get navProfile => 'Profil';

  @override
  String homeGreeting(String name) {
    return 'Hallo, $name';
  }

  @override
  String get homeWelcome => 'Willkommen';

  @override
  String get homeDailyTitle => 'Tägliche Herausforderung';

  @override
  String get homeDailySubtitle => 'Heute dasselbe Rätsel für alle';

  @override
  String get homeAllGames => 'Alle Spiele';

  @override
  String get comingSoon => 'Demnächst';

  @override
  String get play => 'Spielen';

  @override
  String get gameTramaName => 'Trama';

  @override
  String get gameTramaTagline =>
      'Verbinde gleiche Punkte und fülle das ganze Feld';

  @override
  String get gameSaidaName => 'Ausgang';

  @override
  String get gameSaidaTagline => 'Schiebe jeden Block in Pfeilrichtung hinaus';

  @override
  String get gamePinosName => 'Stifte';

  @override
  String get gamePinosTagline => 'Ziehe die Stifte und befreie die Bretter';

  @override
  String get gamePilhaName => 'Stapel';

  @override
  String get gamePilhaTagline => 'Finde freie Paare, Schicht für Schicht';

  @override
  String get gameSomaName => 'Summe';

  @override
  String get gameSomaTagline => 'Fülle das Raster, sodass jede Summe stimmt';

  @override
  String get modeCampaign => 'Kampagne';

  @override
  String get modeEndless => 'Endlos';

  @override
  String get modeDaily => 'Täglich';

  @override
  String get modeCampaignDesc =>
      '250 Level auf einem einzigen Weg, immer schwieriger';

  @override
  String get modeEndlessDesc =>
      'Endlose Rätsel, die mit jeder Lösung schwieriger werden';

  @override
  String get modeDailyDesc => 'Ein gemeinsames Rätsel pro Tag';

  @override
  String get difficultyEasy => 'Leicht';

  @override
  String get difficultyMedium => 'Mittel';

  @override
  String get difficultyHard => 'Schwer';

  @override
  String get difficultyExtreme => 'Extrem';

  @override
  String get difficultyCompetitive => 'Wettkampf';

  @override
  String get levelSelectTitle => 'Level';

  @override
  String get levelLocked => 'Gesperrt';

  @override
  String get gameInDevelopment =>
      'Dieses Spiel wird noch gebaut. Es kommt in der nächsten Phase.';

  @override
  String get rankingsTitle => 'Ranglisten';

  @override
  String get rankingsOfflineBanner =>
      'Online-Ranglisten sind noch nicht verfügbar. Hier sind deine besten Ergebnisse auf diesem Gerät.';

  @override
  String get rankingsEmpty =>
      'Noch keine Ergebnisse. Spiele eine Runde, um deine Punkte hier zu sehen.';

  @override
  String get periodDaily => 'Heute';

  @override
  String get periodWeekly => 'Diese Woche';

  @override
  String get periodMonthly => 'Dieser Monat';

  @override
  String get periodAllTime => 'Gesamt';

  @override
  String get rankingsAllGames => 'Alle Spiele';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Züge',
      one: '1 Zug',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points Pkt.';
  }

  @override
  String get profileTitle => 'Profil';

  @override
  String get profilePlayerId => 'Spieler-ID';

  @override
  String get profileNicknameLocalNote =>
      'Auf diesem Gerät reserviert. Wird weltweit bestätigt, sobald die Online-Funktionen starten.';

  @override
  String get statGamesPlayed => 'Gespielte Runden';

  @override
  String get statLevelsCompleted => 'Abgeschlossene Level';

  @override
  String get statPlayTime => 'Spielzeit';

  @override
  String get statBestEndless => 'Bester Endlos-Punktestand';

  @override
  String get statDailyStreak => 'Tagesserie';

  @override
  String get achievementsTitle => 'Erfolge';

  @override
  String get achievementsEmpty => 'Erfolge kommen mit dem ersten Spiel.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Gerätesprache';

  @override
  String get settingsTheme => 'Design';

  @override
  String get themeSystem => 'Automatisch';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsSound => 'Ton';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsBackup => 'Sicherung und Übertragung';

  @override
  String get settingsBackupSoon =>
      'Export und Import kommen in einer späteren Phase.';

  @override
  String get settingsPrivacy => 'Datenschutz';

  @override
  String get settingsPrivacyText =>
      'Wir erfassen weder E-Mail noch Telefonnummer noch Namen. Dein Fortschritt bleibt auf diesem Gerät.';

  @override
  String get settingsAbout => 'Über';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get nicknameTitle => 'Wähle deinen Spitznamen';

  @override
  String get nicknameSubtitle =>
      'So sehen dich andere Spieler. Keine E-Mail, kein Passwort.';

  @override
  String get nicknameHint => 'Spitzname';

  @override
  String get nicknameRules => '3 bis 16 Buchstaben, Ziffern, _ oder .';

  @override
  String get nicknameConfirm => 'Los geht\'s';

  @override
  String get nicknameAvailable => 'Verfügbar';

  @override
  String get nicknameErrorTooShort => 'Zu kurz';

  @override
  String get nicknameErrorTooLong => 'Zu lang';

  @override
  String get nicknameErrorInvalidChars => 'Nur Buchstaben, Ziffern, _ und .';

  @override
  String get nicknameErrorMixedScripts =>
      'Keine gemischten Alphabete in einem Namen';

  @override
  String get nicknameErrorReserved => 'Dieser Name ist reserviert';

  @override
  String get nicknameErrorOffensive => 'Dieser Name ist nicht erlaubt';

  @override
  String get nicknameErrorTaken => 'Bereits vergeben';

  @override
  String get nicknameChange => 'Spitznamen ändern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String durationMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get tramaMoves => 'Züge';

  @override
  String get tramaFilled => 'Gefüllt';

  @override
  String get tramaPairs => 'Paare';

  @override
  String get tramaTime => 'Zeit';

  @override
  String get undo => 'Rückgängig';

  @override
  String get restart => 'Neu starten';

  @override
  String get levelComplete => 'Level geschafft!';

  @override
  String get nextLevel => 'Nächstes Level';

  @override
  String get back => 'Zurück';

  @override
  String get scoreLabel => 'Punkte';

  @override
  String levelTitle(int level) {
    return 'Level $level';
  }

  @override
  String get endlessRunOver => 'Die Zeit ist um!';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Rätsel gelöst',
      one: '1 Rätsel gelöst',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => 'Kombo';

  @override
  String get dailyPracticeNote =>
      'Du hast die heutige Herausforderung schon gespielt. Diese Runde ist Training und ändert dein Ergebnis nicht.';

  @override
  String get copyResult => 'Ergebnis kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game täglich · $difficulty: $score Pkt., $moves Züge, $time';
  }

  @override
  String get playAgain => 'Nochmal spielen';

  @override
  String seedLabel(String seed) {
    return 'Seed $seed';
  }

  @override
  String get tramaHowTo =>
      'Verbinde jedes Paar gleicher Punkte. Wege dürfen sich nicht kreuzen, und jedes Feld muss gefüllt sein.';

  @override
  String starsLabel(int count) {
    return '$count von 3 Sternen';
  }

  @override
  String get outOfLives => 'Keine Leben mehr';

  @override
  String get tryAgain => 'Nochmal versuchen';

  @override
  String get livesLabel => 'Leben';

  @override
  String get saidaHowTo =>
      'Tippe auf einen Block, damit er in Pfeilrichtung gleitet. Er verlässt das Feld nur, wenn der Weg zum Rand frei ist. Lila Blöcke drehen sich, sobald ein Block hinausgeht.';

  @override
  String get saidaBlocksLeft => 'Blöcke';

  @override
  String get mistakesLabel => 'Fehler';

  @override
  String continueStage(int stage) {
    return 'Weiter · Level $stage';
  }

  @override
  String trailProgress(int done, int total) {
    return '$done von $total Leveln geschafft';
  }

  @override
  String get allLevels => 'Alle Level';

  @override
  String get pinosHowTo =>
      'Tippe auf einen Stift, um ihn zu ziehen. Stifte unter einem Brett müssen warten. Ohne Stifte fällt das Brett. Drei gleichfarbige Stifte im Fach verschwinden; ist das Fach voll, verlierst du.';

  @override
  String get pinosPinsLeft => 'Stifte';

  @override
  String get pinosTrayFull => 'Fach voll!';

  @override
  String get pilhaHowTo =>
      'Tippe auf zwei freie Steine mit demselben Symbol, um sie zu entfernen. Ein Stein ist frei, wenn nichts auf ihm liegt und seine linke oder rechte Seite offen ist. Blasse Steine sind noch blockiert.';

  @override
  String get pilhaTilesLeft => 'Steine';

  @override
  String get pilhaStuck => 'Keine freien Paare mehr!';

  @override
  String get somaHowTo =>
      'Tippe Felder an, um sie zu füllen. In jeder Zeile und Spalte müssen die gefüllten Zahlen die Summe am Rand ergeben. Jede Kombination, die alle Summen trifft, gewinnt.';

  @override
  String get somaLines => 'Summen';
}
