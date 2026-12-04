// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Jogo Cell';

  @override
  String get navHome => 'Home';

  @override
  String get navGames => 'Giochi';

  @override
  String get navRankings => 'Classifiche';

  @override
  String get navProfile => 'Profilo';

  @override
  String homeGreeting(String name) {
    return 'Ciao, $name';
  }

  @override
  String get homeWelcome => 'Benvenuto';

  @override
  String get homeDailyTitle => 'Sfida del giorno';

  @override
  String get homeDailySubtitle => 'Lo stesso puzzle per tutti oggi';

  @override
  String get homeAllGames => 'Tutti i giochi';

  @override
  String get comingSoon => 'Prossimamente';

  @override
  String get play => 'Gioca';

  @override
  String get gameTramaName => 'Trama';

  @override
  String get gameTramaTagline =>
      'Collega i punti uguali e riempi tutto il tabellone';

  @override
  String get gameSaidaName => 'Uscita';

  @override
  String get gameSaidaTagline =>
      'Fai scorrere ogni blocco fuori seguendo la freccia';

  @override
  String get gamePinosName => 'Perni';

  @override
  String get gamePinosTagline => 'Togli i perni e libera le assi';

  @override
  String get gamePilhaName => 'Pila';

  @override
  String get gamePilhaTagline => 'Abbina coppie libere, strato dopo strato';

  @override
  String get gameSomaName => 'Somma';

  @override
  String get gameSomaTagline => 'Riempi la griglia perché ogni totale torni';

  @override
  String get modeCampaign => 'Campagna';

  @override
  String get modeEndless => 'Infinito';

  @override
  String get modeDaily => 'Giornaliero';

  @override
  String get modeCampaignDesc =>
      '250 livelli in un unico percorso, sempre più difficili';

  @override
  String get modeEndlessDesc =>
      'Puzzle senza fine che diventano più difficili a ogni soluzione';

  @override
  String get modeDailyDesc => 'Un puzzle al giorno, uguale per tutti';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Medio';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get difficultyExtreme => 'Estremo';

  @override
  String get difficultyCompetitive => 'Competitivo';

  @override
  String get levelSelectTitle => 'Livelli';

  @override
  String get levelLocked => 'Bloccato';

  @override
  String get gameInDevelopment =>
      'Questo gioco è ancora in costruzione. Arriva nella prossima fase.';

  @override
  String get rankingsTitle => 'Classifiche';

  @override
  String get rankingsOfflineBanner =>
      'Le classifiche online non sono ancora disponibili. Ecco i tuoi risultati migliori su questo dispositivo.';

  @override
  String get rankingsEmpty =>
      'Ancora nessun risultato. Gioca una partita per vedere qui i tuoi punteggi.';

  @override
  String get periodDaily => 'Oggi';

  @override
  String get periodWeekly => 'Questa settimana';

  @override
  String get periodMonthly => 'Questo mese';

  @override
  String get periodAllTime => 'Di sempre';

  @override
  String get rankingsAllGames => 'Tutti i giochi';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString mosse',
      one: '1 mossa',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points pt';
  }

  @override
  String get profileTitle => 'Profilo';

  @override
  String get profilePlayerId => 'ID giocatore';

  @override
  String get profileNicknameLocalNote =>
      'Riservato su questo dispositivo. Sarà confermato in tutto il mondo all\'arrivo delle funzioni online.';

  @override
  String get statGamesPlayed => 'Partite giocate';

  @override
  String get statLevelsCompleted => 'Livelli completati';

  @override
  String get statPlayTime => 'Tempo di gioco';

  @override
  String get statBestEndless => 'Miglior punteggio in infinito';

  @override
  String get statDailyStreak => 'Serie giornaliera';

  @override
  String get achievementsTitle => 'Obiettivi';

  @override
  String get achievementsEmpty => 'Gli obiettivi arrivano con il primo gioco.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageSystem => 'Lingua del dispositivo';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Automatico';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsSound => 'Suono';

  @override
  String get settingsHaptics => 'Vibrazione';

  @override
  String get settingsBackup => 'Backup e trasferimento';

  @override
  String get settingsBackupSoon =>
      'Esportazione e importazione arrivano in una fase successiva.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyText =>
      'Non raccogliamo email, telefono né nome. I tuoi progressi restano su questo dispositivo.';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String settingsVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get nicknameTitle => 'Scegli il tuo nickname';

  @override
  String get nicknameSubtitle =>
      'Così ti vedranno gli altri giocatori. Niente email né password.';

  @override
  String get nicknameHint => 'Nickname';

  @override
  String get nicknameRules => 'Da 3 a 16 lettere, numeri, _ o .';

  @override
  String get nicknameConfirm => 'Inizia a giocare';

  @override
  String get nicknameAvailable => 'Disponibile';

  @override
  String get nicknameErrorTooShort => 'Troppo corto';

  @override
  String get nicknameErrorTooLong => 'Troppo lungo';

  @override
  String get nicknameErrorInvalidChars => 'Usa solo lettere, numeri, _ e .';

  @override
  String get nicknameErrorMixedScripts =>
      'Non mescolare alfabeti nello stesso nome';

  @override
  String get nicknameErrorReserved => 'Questo nome è riservato';

  @override
  String get nicknameErrorOffensive => 'Questo nome non è consentito';

  @override
  String get nicknameErrorTaken => 'Già in uso';

  @override
  String get nicknameChange => 'Cambia nickname';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get tramaMoves => 'Mosse';

  @override
  String get tramaFilled => 'Riempito';

  @override
  String get tramaPairs => 'Coppie';

  @override
  String get tramaTime => 'Tempo';

  @override
  String get undo => 'Annulla';

  @override
  String get restart => 'Ricomincia';

  @override
  String get levelComplete => 'Livello completato!';

  @override
  String get nextLevel => 'Livello successivo';

  @override
  String get back => 'Indietro';

  @override
  String get scoreLabel => 'Punteggio';

  @override
  String levelTitle(int level) {
    return 'Livello $level';
  }

  @override
  String get endlessRunOver => 'Tempo scaduto!';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString puzzle risolti',
      one: '1 puzzle risolto',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => 'Combo';

  @override
  String get dailyPracticeNote =>
      'Hai già giocato la sfida di oggi. Questo turno è allenamento e non cambia il tuo risultato.';

  @override
  String get copyResult => 'Copia risultato';

  @override
  String get copied => 'Copiato';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game giornaliero · $difficulty: $score pt, $moves mosse, $time';
  }

  @override
  String get playAgain => 'Gioca ancora';

  @override
  String seedLabel(String seed) {
    return 'Seed $seed';
  }

  @override
  String get tramaHowTo =>
      'Collega ogni coppia di punti uguali. I percorsi non possono incrociarsi e ogni casella va riempita.';

  @override
  String starsLabel(int count) {
    return '$count stelle su 3';
  }

  @override
  String get outOfLives => 'Vite esaurite';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get livesLabel => 'Vite';

  @override
  String get saidaHowTo =>
      'Tocca un blocco per farlo scorrere nella direzione della freccia. Esce solo se la strada fino al bordo è libera. I blocchi viola ruotano ogni volta che un blocco esce.';

  @override
  String get saidaBlocksLeft => 'Blocchi';

  @override
  String get mistakesLabel => 'Errori';

  @override
  String continueStage(int stage) {
    return 'Continua · Livello $stage';
  }

  @override
  String trailProgress(int done, int total) {
    return '$done livelli completati su $total';
  }

  @override
  String get allLevels => 'Tutti i livelli';

  @override
  String get pinosHowTo =>
      'Tocca un perno per toglierlo. I perni sotto un\'asse devono aspettare. Senza perni, l\'asse cade. Tre perni dello stesso colore nel vassoio spariscono; se il vassoio si riempie, perdi.';

  @override
  String get pinosPinsLeft => 'Perni';

  @override
  String get pinosTrayFull => 'Vassoio pieno!';

  @override
  String get pilhaHowTo =>
      'Tocca due tessere libere con lo stesso simbolo per toglierle. Una tessera è libera se non ha niente sopra e il lato sinistro o destro è vuoto. Le tessere sbiadite sono ancora bloccate.';

  @override
  String get pilhaTilesLeft => 'Tessere';

  @override
  String get pilhaStuck => 'Nessuna coppia libera!';

  @override
  String get somaHowTo =>
      'Tocca le caselle per colorarle. In ogni riga e colonna, i numeri colorati devono dare il totale indicato in fondo. Vale qualsiasi combinazione che rispetti tutti i totali.';

  @override
  String get somaLines => 'Totali';
}
