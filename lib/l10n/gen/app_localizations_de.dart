// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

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
  String get homeDailySubtitle => 'Heute für alle dieselbe Aufgabe';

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
  String get gamePinosName => 'Schrauben';

  @override
  String get gamePinosTagline => 'Schrauben lösen, Bretter fallen lassen';

  @override
  String get gamePilhaName => 'Mahjong Stapel';

  @override
  String get gamePilhaTagline =>
      'Paar-Mahjong: räume den Tisch Schicht für Schicht';

  @override
  String get gameSomaName => 'Summe';

  @override
  String get gameSomaTagline => 'Fülle das Raster, sodass jede Summe stimmt';

  @override
  String get modeCampaign => 'Kampagne';

  @override
  String get modeEndless => 'IQ-Challenge';

  @override
  String get modeDaily => 'Täglich';

  @override
  String modeCampaignDesc(int count) {
    return '$count Level auf einem einzigen Weg, immer schwieriger';
  }

  @override
  String get modeEndlessDesc =>
      'Endlose Rätsel, die mit jeder Lösung schwieriger werden';

  @override
  String get modeDailyDesc => 'Ein riesiges gemeinsames Rätsel pro Tag';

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
  String get statBestEndless => 'Bester IQ-Challenge-Punktestand';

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
  String get settingsBackupSoon => 'Fortschritt exportieren und importieren';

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
      'Tippe einen Block an, damit er in Pfeilrichtung gleitet. Er geht nur hinaus, wenn der Weg zum Rand frei ist. Blaue Blöcke haben einen weiteren darunter; lila drehen sich bei jedem Ausgang.';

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
      'Tippe auf eine Schraube, um sie zu lösen. Schrauben unter einem Brett müssen warten. Ohne Schrauben fällt das Brett. Drei gleichfarbige Schrauben in der Box verschwinden; ist die Box voll, verlierst du.';

  @override
  String get pinosPinsLeft => 'Schrauben';

  @override
  String get pinosTrayFull => 'Box voll!';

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

  @override
  String get gameQuadraName => 'Quadra';

  @override
  String get gameQuadraTagline =>
      'Jedes Symbol einmal pro Zeile, Spalte und Block';

  @override
  String get gameFundeName => 'Fusion';

  @override
  String get gameFundeTagline =>
      'Wische und verschmelze Zahlen nach vier Regeln';

  @override
  String get gameEncaixeName => 'Passform';

  @override
  String get gameEncaixeTagline => 'Setze Teile und fülle Zeilen und Spalten';

  @override
  String get fundeRuleDobro => 'Doppel';

  @override
  String get fundeRuleTrio => 'Trio';

  @override
  String get fundeRuleFibo => 'Fibo';

  @override
  String get fundeRuleMuralha => 'Mauern';

  @override
  String get fundeRuleDobroDesc =>
      'Zwei gleiche Steine verdoppeln sich: 1+1=2, 2+2=4…';

  @override
  String get fundeRuleTrioDesc =>
      'Nur drei gleiche in einer Reihe verschmelzen: 1,1,1 → 3; 3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc =>
      'Nachbarn in der Folge 1, 1, 2, 3, 5, 8… addieren sich';

  @override
  String get fundeRuleMuralhaDesc =>
      'Wie Doppel, aber feste Steine versperren den Weg';

  @override
  String get fundeHowTo =>
      'Wische, um alle Steine zu bewegen. Steine, die zur gewählten Regel passen, verschmelzen und bringen Punkte. Nach jedem Zug kommen neue Steine; das Spiel endet, wenn sich nichts mehr bewegt.';

  @override
  String get fundeBestTile => 'Größter Stein';

  @override
  String get encaixeHowTo =>
      'Ziehe Teile ins Raster. Volle Zeilen und Spalten verschwinden und bringen Punkte; mehrere auf einmal bringen viel mehr. Tippe ein Teil an, um es zu drehen (kostet eine Drehung; zwei Linien auf einmal bringen eine neue). Das Spiel endet, wenn kein Teil mehr passt.';

  @override
  String get encaixeLines => 'Linien';

  @override
  String get encaixeTurns => 'Drehungen';

  @override
  String get quadraHowTo =>
      'Tippe ein leeres Feld an und wähle ein Symbol. Jede Zeile, Spalte und jeder Block enthält jedes Symbol genau einmal. Richtige Einträge in Folge erhöhen die Kombo; ein Fehler kostet Punkte und setzt die Kombo zurück. Notizen helfen beim Markieren.';

  @override
  String get quadraNotes => 'Notizen';

  @override
  String get quadraErase => 'Notizen löschen';

  @override
  String get sizeMassive => 'Riesig';

  @override
  String get boardSizeLabel => 'Spielfeldgröße';

  @override
  String get ruleLabel => 'Regel';

  @override
  String get bestLabel => 'Rekord';

  @override
  String get newRecord => 'Neuer Rekord!';

  @override
  String get gameOverTitle => 'Spiel vorbei';

  @override
  String get boardCleared => 'Raster fertig!';

  @override
  String get newGame => 'Neues Spiel';

  @override
  String get newGameConfirm =>
      'Neues Spiel starten? Dieses wird nicht gespeichert.';

  @override
  String get generatingBoard => 'Spielfeld wird erstellt…';

  @override
  String get howToPlay => 'Spielanleitung';

  @override
  String get scoreModeTitle => 'Freies Spiel';

  @override
  String get scoreModeDesc =>
      'Keine Level: spiele, bis nichts mehr geht, und knacke deinen Rekord. Jede Größe hat ihren eigenen Rekord.';

  @override
  String get adTestTitle => 'Testanzeige';

  @override
  String get adTestBody =>
      'Hier erscheint eine echte Anzeige, sobald die App veröffentlicht ist.';

  @override
  String get adCollect => 'Abholen';

  @override
  String get storeTestTitle => 'Testkauf';

  @override
  String storeTestBody(int count) {
    return 'Der Shop ist noch nicht verbunden. Nichts wird berechnet: du bekommst $count Testdiamanten.';
  }

  @override
  String get storeTestConfirm => 'Erhalten';

  @override
  String get storeTestBanner =>
      'Shop und Anzeigen im Testmodus: nichts wird berechnet. Echte Zahlungen kommen mit der Veröffentlichung.';

  @override
  String get itemNoEffect => 'Dieser Gegenstand wirkt gerade nicht';

  @override
  String get gameSettings => 'Spieleinstellungen';

  @override
  String get itemReveal => 'Aufdecken';

  @override
  String get itemRevealDesc =>
      'Füllt das gewählte Feld mit der richtigen Antwort.';

  @override
  String get itemUndo => 'Zurück';

  @override
  String get itemUndoDesc => 'Nimmt den letzten Zug zurück.';

  @override
  String get itemHammer => 'Hammer';

  @override
  String get itemHammerDesc => 'Wähle einen Stein zum Zerschlagen.';

  @override
  String get itemShuffle => 'Neue Hand';

  @override
  String get itemShuffleDesc => 'Tauscht die drei Teile in der Hand.';

  @override
  String get itemBomb => 'Bombe';

  @override
  String get itemBombDesc =>
      'Wähle, wo sie explodiert: räumt den Bereich darum.';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopDiamonds => 'Diamanten';

  @override
  String get shopItems => 'Spezialgegenstände';

  @override
  String shopWatchAd(int count) {
    return 'Anzeige ansehen: +$count Diamanten';
  }

  @override
  String diamondsCount(int count) {
    return '$count Diamanten';
  }

  @override
  String get getWithAd => 'Mit Anzeige holen';

  @override
  String buyForDiamonds(int cost, int have) {
    return '$cost Diamanten nutzen (du hast $have)';
  }

  @override
  String get reviveQuestion => 'Möchtest du weiterspielen?';

  @override
  String get reviveWithAd => 'Mit Anzeige weiterspielen';

  @override
  String get reviveNo => 'Beenden';

  @override
  String get sessionResumed => 'Spiel dort fortgesetzt, wo du aufgehört hast';

  @override
  String get gotIt => 'Verstanden, los geht’s!';

  @override
  String dailyReward(int n) {
    return 'Tagespreis: +$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '$days Tage in Folge! Morgen gibt es mehr.';
  }

  @override
  String dailyRewardHint(int n) {
    return 'Schaffe es und gewinne $n 💎';
  }

  @override
  String get dailyRewardDone => 'Heutiger Preis schon erhalten ✓';

  @override
  String get gameDesmontaName => 'Abbau';

  @override
  String get gameDesmontaTagline =>
      'Tippe die Würfelchen in Pfeilrichtung heraus, bis der Block weg ist';

  @override
  String get desmontaHowTo =>
      'Wische, um den Block zu drehen. Tippe einen Würfel an: Er fährt in Pfeilrichtung hinaus, wenn nichts im Weg ist. Achtung: Züge und Zeit werden gezählt.';

  @override
  String get desmontaLeft => 'Würfel';

  @override
  String get movesLeftLabel => 'Züge';

  @override
  String get outOfTime => 'Zeit abgelaufen';

  @override
  String get outOfMoves => 'Keine Züge mehr';

  @override
  String get invertRotation => 'Drehung umkehren';

  @override
  String get resetView => 'Ansicht zurücksetzen';

  @override
  String get itemPick => 'Pinzette';

  @override
  String get itemPickDesc =>
      'Tippe ein Teil an, um es herauszunehmen, auch wenn es blockiert ist.';

  @override
  String get itemMix => 'Mischen';

  @override
  String get itemMixDesc =>
      'Ändert die Pfeile der restlichen Teile, immer mit Ausweg.';

  @override
  String get pickPrompt => 'Tippe das Teil an, das weg soll';

  @override
  String get appSubtitle => 'Denkspiele';

  @override
  String get hintButton => 'Tipp';

  @override
  String get hintFree => 'gratis';

  @override
  String get hintAdShort => 'Werbung';

  @override
  String get hintTitle => 'Einen Tipp nutzen?';

  @override
  String get hintDesc =>
      'Der Tipp zeigt einen richtigen Zug oder markiert Fehler. Jeder Tipp kostet einen Stern.';

  @override
  String get hintDailyNote => 'Tagesrätsel: 1. Tipp gratis, 2. mit Werbung.';

  @override
  String get hintWatchAd => 'Werbung ansehen und Tipp nutzen';

  @override
  String get hintFreeUsed => 'Gratis-Tipp des Tagesrätsels';

  @override
  String hintWrongMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rote Felder sind falsch',
      one: '1 rotes Feld ist falsch',
    );
    return '$_temp0';
  }

  @override
  String get hintAllRight =>
      'Bisher kein Fehler. Die Hand zeigt den nächsten Schritt.';

  @override
  String hintsUsedNote(int count) {
    return 'Genutzte Tipps: $count (−$count ⭐)';
  }

  @override
  String get zoomReset => 'Normale Größe';

  @override
  String get gameSobeName => 'Hoch';

  @override
  String get gameSobeTagline =>
      'Blöcke nach oben schießen und gleiche verbinden';

  @override
  String get sobeHowTo =>
      'Tippe auf eine Spalte, um den nächsten Block zu schießen: Er steigt, bis er den letzten Block der Spalte berührt. Gleiche Blöcke, die sich berühren (oben oder seitlich), verschmelzen und verdoppeln sich, auch in Ketten. Das Spiel endet, wenn der Block in keine Spalte passt.';

  @override
  String get modeDailyHardDesc =>
      'Eine schwere Aufgabe pro Tag, für alle gleich';

  @override
  String get rankingsTabDemo => 'Demo';

  @override
  String get rankingsTabMine => 'Meine Ergebnisse';

  @override
  String get rankingsDemoBanner =>
      'Demo-Rangliste: fiktive Spieler zum Üben. Deine echten Ergebnisse bleiben getrennt; die echte Rangliste kommt mit dem Online-Modus.';

  @override
  String get rankingsDailyBoard => 'Heutige Challenge';

  @override
  String get rankingsRecordsBoard => 'Rekorde';

  @override
  String get rankingsByTime => 'Bestzeiten';

  @override
  String get rankingsByScore => 'Höchste Punktzahlen';

  @override
  String get rankingsEndlessNote => 'Bester IQ-Challenge-Lauf';

  @override
  String get rankingsYou => 'Du';

  @override
  String rankingsPosition(int rank, int total) {
    return 'Dein Platz: #$rank von $total';
  }

  @override
  String get rankingsNotPlayed =>
      'Du bist noch nicht dabei. Spiel, um einzusteigen!';

  @override
  String goalNext(String name, String value) {
    return 'Nächstes Ziel: $name schlagen ($value)';
  }

  @override
  String get goalTop => 'Du bist die Nr. 1 der Demo-Rangliste!';

  @override
  String goalEnter(String value) {
    return 'Ziel: in die Rangliste kommen ($value)';
  }

  @override
  String yourRecord(String value) {
    return 'Dein Rekord: $value';
  }

  @override
  String yourBestTime(String value) {
    return 'Deine Bestzeit: $value';
  }

  @override
  String demoRankShort(int rank) {
    return '#$rank in der Demo-Rangliste';
  }

  @override
  String get competeTitle => 'Wettkampf';

  @override
  String bonusRecord(int n) {
    return 'Neuer persönlicher Rekord: +$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return 'Stufe $stage erreicht: +$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return 'Erfolg: $name';
  }

  @override
  String get achClaimInProfile => 'Hol dir den Preis unter Profil › Erfolge';

  @override
  String get achClaim => 'Abholen';

  @override
  String achClaimAll(int n) {
    return 'Alle abholen ($n)';
  }

  @override
  String achSummary(int done, int total) {
    return '$done von $total freigeschaltet';
  }

  @override
  String achToClaim(int n) {
    return '$n abzuholen';
  }

  @override
  String get achGeneral => 'Allgemein';

  @override
  String get achSecretName => 'Geheimer Erfolg';

  @override
  String get achSecretHint => 'Spiel weiter, um ihn zu entdecken';

  @override
  String get achFirst => 'Beende dein erstes Spiel';

  @override
  String achPlays(int n) {
    return 'Beende $n Spiele';
  }

  @override
  String achScore(String points) {
    return 'Erziele $points Punkte in einem Spiel';
  }

  @override
  String achScoreEndless(String points) {
    return 'Erziele $points Punkte in einem IQ-Challenge-Lauf';
  }

  @override
  String achDailyTime(String time) {
    return 'Beende eine Tages-Challenge in unter $time';
  }

  @override
  String achStreak(int n) {
    return 'Schaffe $n Stufen in Folge ohne zu verlieren';
  }

  @override
  String achDaily(int n) {
    return 'Beende $n Tages-Challenges';
  }

  @override
  String achStages(int n) {
    return 'Schaffe $n Stufen des Pfads';
  }

  @override
  String achStagesAll(int n) {
    return 'Schaffe den ganzen Pfad ($n Stufen)';
  }

  @override
  String achPerfect(int n) {
    return 'Hol 3 Sterne ohne Tipp in $n Stufen';
  }

  @override
  String achTotalPlays(int n) {
    return 'Beende insgesamt $n Spiele';
  }

  @override
  String achExplorer(int n) {
    return 'Spiele alle $n Spiele';
  }

  @override
  String achDailyDays(int n) {
    return 'Mach an $n verschiedenen Tagen eine Tages-Challenge';
  }

  @override
  String get achDailyFull => 'Beende alle Tages-Challenges am selben Tag';

  @override
  String achAvatars(int n) {
    return 'Sammle $n Profilsymbole';
  }

  @override
  String achClaimed(int n) {
    return 'Hol dir $n Erfolge';
  }

  @override
  String get achSecretOwl => 'Nachteule: spiel zwischen Mitternacht und 5 Uhr';

  @override
  String get achSecretFlash =>
      'Blitz: schaffe eine Stufe ab 10 in unter 5 Sekunden';

  @override
  String get achSecretLucky =>
      'Glückspilz: beende mit einer Punktzahl, die auf 777 endet';

  @override
  String get achSecretPure =>
      'Klarer Kopf: beende eine Tages-Challenge ohne Tipps, Items oder Wiederbelebung';

  @override
  String get achSecretComeback =>
      'Comeback: beende ein Spiel nach dem Weiterspielen';

  @override
  String get achSecretBirthday => 'Jubiläum: spiel ein Jahr nach deinem Start';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Silber';

  @override
  String get tierGold => 'Gold';

  @override
  String get tierDiamond => 'Diamant';

  @override
  String get rewardAvatar => 'Exklusives Symbol';

  @override
  String rewardTitle(String title) {
    return 'Titel: $title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$n× $item';
  }

  @override
  String get rewardGot => 'Preis erhalten!';

  @override
  String titleMaster(String game) {
    return '$game-Meister';
  }

  @override
  String get titleExplorer => 'Entdecker';

  @override
  String get titleMarathon => 'Marathonläufer';

  @override
  String get titleDailyHero => 'Tagesheld';

  @override
  String get titleSpeedster => 'Flitzer';

  @override
  String get titlePerfectionist => 'Perfektionist';

  @override
  String get titleUnstoppable => 'Unaufhaltsam';

  @override
  String get titleCollector => 'Sammler';

  @override
  String get titleLegend => 'Legende';

  @override
  String get titleNightOwl => 'Nachteule';

  @override
  String get titleLightning => 'Blitz';

  @override
  String get titleChoose => 'Titel';

  @override
  String get titleNone => 'Kein Titel';

  @override
  String get titlesEmpty => 'Schalte Titel mit Erfolgen frei.';

  @override
  String get avatarChoose => 'Profilsymbol';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$n von $total Symbolen';
  }

  @override
  String get avatarByAchievement => 'Wird durch einen Erfolg freigeschaltet';

  @override
  String get avatarUse => 'Verwenden';

  @override
  String get avatarInUse => 'In Verwendung';

  @override
  String get avatarFilterAll => 'Alle';

  @override
  String get avatarGroupAnimals => 'Tiere';

  @override
  String get avatarGroupCharacters => 'Figuren';

  @override
  String get avatarGroupObjects => 'Objekte';

  @override
  String get avatarGroupFood => 'Essen';

  @override
  String get avatarGroupNature => 'Natur';

  @override
  String get avatarGroupSports => 'Sport';

  @override
  String get avatarGroupSymbols => 'Symbole';

  @override
  String get avatarGroupDrawings => 'Zeichnungen';

  @override
  String get shopAvatars => 'Profilsymbole';

  @override
  String shopAvatarsDesc(int n) {
    return '$n Symbole: Tiere, Figuren, Zeichnungen und mehr';
  }

  @override
  String shopAdLimit(int n) {
    return 'Werbung mit Preis: heute noch $n';
  }

  @override
  String get shopAdLimitReached =>
      'Du hast heute alle Werbungen mit Preis gesehen. Komm morgen wieder!';

  @override
  String get backupIntro =>
      'Dein Fortschritt wird auf diesem Gerät und in der automatischen Google-Sicherung gespeichert, falls aktiviert. Um sicher neu zu installieren oder das Handy zu wechseln, exportiere eine Datei und bewahre sie in Drive, per E-Mail oder anderswo auf.';

  @override
  String get backupExport => 'Fortschritt exportieren';

  @override
  String get backupExportSub =>
      'Datei mit Erfolgen, Diamanten, Symbolen, Rekorden, Levels und Einstellungen';

  @override
  String get backupImport => 'Fortschritt importieren';

  @override
  String get backupImportSub =>
      'Ersetzt den Fortschritt dieses Geräts durch den der Datei';

  @override
  String get backupImportConfirmTitle => 'Fortschritt importieren?';

  @override
  String get backupImportConfirm =>
      'Der aktuelle Fortschritt dieses Geräts wird durch den der Datei ersetzt. Wenn du es dir anders überlegst, kannst du es hier rückgängig machen.';

  @override
  String get backupImportAction => 'Importieren';

  @override
  String get backupUndo => 'Letzten Import rückgängig machen';

  @override
  String get backupUndoSub =>
      'Stellt den Fortschritt vor dem Import wieder her';

  @override
  String get backupExported => 'Datei gespeichert';

  @override
  String get backupImported => 'Fortschritt wiederhergestellt';

  @override
  String get backupUndone => 'Import rückgängig gemacht';

  @override
  String get backupInvalid => 'Ungültige oder beschädigte Datei';

  @override
  String get backupNewer =>
      'Diese Datei stammt aus einer neueren App-Version. Aktualisiere die App und versuche es erneut.';

  @override
  String get backupError => 'Auf die Datei konnte nicht zugegriffen werden';

  @override
  String get backupCopyTitle => 'Code deines Fortschritts';

  @override
  String get backupCopyText =>
      'Kopiere diesen Code und bewahre ihn sicher auf (E-Mail, Notizen, Drive).';

  @override
  String get backupCopy => 'Kopieren';

  @override
  String get backupCopied => 'Kopiert';

  @override
  String get backupPasteTitle => 'Füge den Fortschrittscode ein';

  @override
  String get backupOnlineNote =>
      'Die Übertragung zwischen Handys, die das alte Gerät deaktiviert, kommt mit dem Online-Konto. Bis dahin dient die Datei zum Wiederherstellen deines eigenen Fortschritts.';

  @override
  String get itemUpgrade => 'Aufwerten';

  @override
  String get itemUpgradeDesc => 'Wähle einen Stein: Er steigt eine Stufe auf.';

  @override
  String get itemLine => 'Blitz';

  @override
  String get itemLineDesc => 'Wähle ein Feld: Räumt Zeile und Spalte.';

  @override
  String get itemReshuffle => 'Mischen';

  @override
  String get itemReshuffleDesc => 'Verteilt die Steine zufällig neu.';

  @override
  String aimPrompt(String item) {
    return 'Tippe, wo: $item';
  }

  @override
  String get aimConfirm => 'Nutzen';

  @override
  String get aimNothingHere => 'Hier trifft es nichts. Tippe woanders.';

  @override
  String dailyGoalTile(String target, int moves) {
    return 'Ziel: Mach den Stein $target in höchstens $moves Zügen';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return 'Ziel: Räume $target Reihen mit höchstens $moves Teilen';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now von $target · noch $left Züge';
  }

  @override
  String get dailyGoalDone => 'Ziel erreicht!';

  @override
  String get dailyGoalMissed => 'Ziel verfehlt';

  @override
  String dailyGoalScoreDone(int left) {
    return '1000 Pkt. fürs Ziel + Bonus für $left übrige Züge';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return 'Du hast $percent % geschafft';
  }

  @override
  String get dailyGoalNoItems =>
      'Keine Items und kein Wiederbeleben in der Tagesaufgabe: gleiche Regeln für alle.';

  @override
  String get dailyGiveUpConfirm =>
      'Neustart beendet diesen Versuch, er zählt als dein heutiges Ergebnis. Weitere Versuche sind Training.';

  @override
  String get somaHintOver =>
      'Manche Summen sind zu hoch (rot). Korrigiere sie, bevor du einen Tipp nimmst.';

  @override
  String get somaHintRevealed =>
      'Der Tipp hat ein Feld korrigiert (blauer Rand). Es bleibt gesperrt.';

  @override
  String get sobeRuleIma => 'Magnet';

  @override
  String get sobeRuleDobroDesc =>
      'Zwei gleiche Blöcke, die sich berühren, verschmelzen und verdoppeln: 2+2=4';

  @override
  String get sobeRuleTrioDesc =>
      'Nur drei oder mehr verbundene gleiche Blöcke verschmelzen: 3,3,3 → 9';

  @override
  String get sobeRuleImaDesc =>
      'Wie Doppel, aber manchmal kommt ein Magnet: Er kopiert den berührten Block und zieht gleiche Blöcke aus Zeile und Spalte an';

  @override
  String get calendarTooltip => 'Kalender und Herausforderungen';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarTabPresence => 'Anwesenheit';

  @override
  String get calendarTabChallenges => 'Herausforderungen';

  @override
  String get checkInButton => 'Heute einchecken';

  @override
  String get checkInDone => 'Heute eingecheckt ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return 'Jeden Tag: $diamonds 💎 und $xp XP';
  }

  @override
  String get claimChecking => 'Datum wird geprüft …';

  @override
  String get claimOffline =>
      'Kein Internet. Verbinde dich, um das Datum zu bestätigen und den Preis zu erhalten.';

  @override
  String get claimWrongDate =>
      'Das Gerätedatum stimmt nicht mit dem Internetdatum überein. Aktiviere automatisches Datum und Uhrzeit.';

  @override
  String presenceStreak(int n) {
    return 'Serie: $n Tage';
  }

  @override
  String newDayAt(String time) {
    return 'Neuer Tag um $time (für alle gleich)';
  }

  @override
  String get weekTitle => 'Diese Woche';

  @override
  String get weekChestHint =>
      'An allen 7 Tagen (Mo. bis So.) einchecken öffnet die Wochentruhe.';

  @override
  String get monthChestHint =>
      'An jedem Tag des Monats einchecken öffnet die große Truhe.';

  @override
  String get chestReady => 'Truhe bereit! Tippe zum Öffnen';

  @override
  String get chestOpened => 'Truhe geöffnet ✓';

  @override
  String get chestMissed => 'Ein Tag fehlt: Diese Truhe bleibt zu.';

  @override
  String get prizeTitle => 'Du hast erhalten';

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
  String get challengesDaily => 'Herausforderungen des Tages';

  @override
  String get challengesMonthly => 'Herausforderungen des Monats';

  @override
  String get challengesDailyNote => 'Für alle gleich. Jede gibt Gegenstände.';

  @override
  String dailyTrioBonus(int diamonds) {
    return 'Alle 3 schaffen: +$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return 'Alle 4 schaffen: +$diamonds 💎 und Gegenstände';
  }

  @override
  String get claimButton => 'Abholen';

  @override
  String chStages(int n) {
    return 'Gewinne $n Pfad-Level';
  }

  @override
  String chStagesIn(int n, String game) {
    return 'Gewinne $n Level in $game';
  }

  @override
  String chStars3(int n) {
    return 'Gewinne $n Level mit 3 Sternen';
  }

  @override
  String chPure(int n) {
    return 'Gewinne $n Level ohne Tipp oder Gegenstand';
  }

  @override
  String chDailies(int n) {
    return 'Schaffe die Tagesherausforderung von $n Spielen';
  }

  @override
  String chEndless(int n, String mode) {
    return 'Beende $n Läufe im Modus $mode';
  }

  @override
  String chScore(int n) {
    return 'Spiele $n Runden Punktespiele';
  }

  @override
  String chGames(int n) {
    return 'Spiele $n verschiedene Spiele';
  }

  @override
  String chXp(int n) {
    return 'Verdiene $n XP beim Spielen';
  }

  @override
  String chTrios(int n) {
    return 'Schaffe alle 3 Tagesherausforderungen an $n Tagen';
  }

  @override
  String chAchievements(int n) {
    return 'Hole $n Erfolge ab';
  }

  @override
  String chLogins(int n) {
    return 'Checke an $n Tagen ein';
  }

  @override
  String levelLabel(int n) {
    return 'Stufe $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => 'Höchststufe';

  @override
  String levelUp(int n) {
    return 'Stufe $n erreicht!';
  }

  @override
  String rankUp(String name, int diamonds) {
    return 'Neuer Rang: $name (+$diamonds 💎)';
  }

  @override
  String get ranksTitle => 'Ränge';

  @override
  String nextRankAt(String name, int n) {
    return 'Nächster: $name auf Stufe $n';
  }

  @override
  String rankPrize(int n) {
    return 'Preis: $n 💎';
  }

  @override
  String get xpHowTitle => 'So verdienst du XP';

  @override
  String get xpHowStages =>
      'Neues Level: 10 bis 40 XP (schwerer bringt mehr; +15 % pro zusätzlichem Stern)';

  @override
  String get xpHowDaily =>
      'Tagesherausforderung jedes Spiels: 40 XP (+10 ohne Hilfe)';

  @override
  String get xpHowPlays =>
      'IQ-Challenge und Punktespiele: 5 bis 50 XP je nach Punkten';

  @override
  String get xpHowAchievements => 'Erfolge: 40 bis 600 XP';

  @override
  String get xpHowCalendar =>
      'Check-ins, Truhen und Herausforderungen: 10 bis 500 XP';

  @override
  String dailyDoubleAd(int n) {
    return 'Mit Anzeige verdoppeln (+$n 💎)';
  }

  @override
  String get dailyDoubled => 'Preis verdoppelt ✓';
}
