// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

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
  String get homeDailySubtitle => 'La stessa sfida per tutti oggi';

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
  String get gamePinosName => 'Viti';

  @override
  String get gamePinosTagline => 'Svita le viti e fai cadere le assi';

  @override
  String get gamePilhaName => 'Mahjong Pila';

  @override
  String get gamePilhaTagline =>
      'Mahjong a coppie: libera il tavolo strato per strato';

  @override
  String get gameSomaName => 'Somma';

  @override
  String get gameSomaTagline => 'Riempi la griglia perché ogni totale torni';

  @override
  String get modeCampaign => 'Campagna';

  @override
  String get modeEndless => 'Sfida QI';

  @override
  String get modeDaily => 'Giornaliero';

  @override
  String modeCampaignDesc(int count) {
    return '$count livelli in un unico percorso, sempre più difficili';
  }

  @override
  String get modeEndlessDesc =>
      'Puzzle senza fine che diventano più difficili a ogni soluzione';

  @override
  String get modeDailyDesc => 'Una sfida massiccia al giorno, uguale per tutti';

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
  String get statBestEndless => 'Miglior punteggio in Sfida QI';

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
  String get settingsBackupSoon => 'Esporta e importa i tuoi progressi';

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
      'Tocca un blocco per farlo scorrere nella direzione della freccia. Esce solo se la strada fino al bordo è libera. I blocchi blu ne hanno un altro sotto; i viola girano ogni volta che un blocco esce.';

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
      'Tocca una vite per toglierla. Le viti sotto un\'asse devono aspettare. Senza viti, l\'asse cade. Tre viti dello stesso colore nella scatola spariscono; se la scatola si riempie, perdi.';

  @override
  String get pinosPinsLeft => 'Viti';

  @override
  String get pinosTrayFull => 'Scatola piena!';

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

  @override
  String get gameQuadraName => 'Quadra';

  @override
  String get gameQuadraTagline =>
      'Ogni simbolo una volta per riga, colonna e blocco';

  @override
  String get gameFundeName => 'Fondi';

  @override
  String get gameFundeTagline =>
      'Scorri e unisci numeri con quattro regole diverse';

  @override
  String get gameEncaixeName => 'Incastro';

  @override
  String get gameEncaixeTagline => 'Incastra pezzi e completa righe e colonne';

  @override
  String get fundeRuleDobro => 'Doppio';

  @override
  String get fundeRuleTrio => 'Trio';

  @override
  String get fundeRuleFibo => 'Fibo';

  @override
  String get fundeRuleMuralha => 'Mura';

  @override
  String get fundeRuleDobroDesc =>
      'Due tessere uguali raddoppiano: 1+1=2, 2+2=4…';

  @override
  String get fundeRuleTrioDesc =>
      'Si uniscono solo tre uguali in fila: 1,1,1 → 3; 3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc =>
      'I vicini nella sequenza 1, 1, 2, 3, 5, 8… si sommano';

  @override
  String get fundeRuleMuralhaDesc =>
      'Come Doppio, ma con pietre fisse che bloccano la strada';

  @override
  String get fundeHowTo =>
      'Scorri per muovere tutte le tessere. Quelle che rispettano la regola scelta si uniscono e danno punti. Ogni mossa arrivano nuove tessere; la partita finisce quando niente si muove più.';

  @override
  String get fundeBestTile => 'Tessera max';

  @override
  String get encaixeHowTo =>
      'Trascina i pezzi nella griglia. Righe e colonne piene spariscono e danno punti; più insieme valgono molto di più. Tocca un pezzo per ruotarlo (usa una rotazione; liberare due linee insieme ne dà un’altra). Finisce quando nessun pezzo entra.';

  @override
  String get encaixeLines => 'Linee';

  @override
  String get encaixeTurns => 'Rotazioni';

  @override
  String get quadraHowTo =>
      'Tocca una casella vuota e scegli un simbolo. Ogni riga, colonna e blocco deve avere ogni simbolo una sola volta. Le risposte giuste di fila aumentano la combo; un errore costa punti e azzera la combo. Usa le note per segnare i candidati.';

  @override
  String get quadraNotes => 'Note';

  @override
  String get quadraErase => 'Cancella note';

  @override
  String get sizeMassive => 'Massiccio';

  @override
  String get boardSizeLabel => 'Dimensione del tabellone';

  @override
  String get ruleLabel => 'Regola';

  @override
  String get bestLabel => 'Record';

  @override
  String get newRecord => 'Nuovo record!';

  @override
  String get gameOverTitle => 'Partita finita';

  @override
  String get boardCleared => 'Griglia completa!';

  @override
  String get newGame => 'Nuova partita';

  @override
  String get newGameConfirm =>
      'Iniziare un’altra partita? Questa non verrà salvata.';

  @override
  String get generatingBoard => 'Preparo il tabellone…';

  @override
  String get howToPlay => 'Come si gioca';

  @override
  String get scoreModeTitle => 'Partita libera';

  @override
  String get scoreModeDesc =>
      'Niente livelli: gioca finché resti bloccato e batti il record. Ogni dimensione ha il suo record.';

  @override
  String get adTestTitle => 'Annuncio di prova';

  @override
  String get adTestBody =>
      'Qui comparirà un vero annuncio quando l’app sarà pubblicata.';

  @override
  String get adCollect => 'Ritira';

  @override
  String get storeTestTitle => 'Acquisto di prova';

  @override
  String storeTestBody(int count) {
    return 'Il negozio non è ancora collegato. Nessun addebito: ricevi $count diamanti di prova.';
  }

  @override
  String get storeTestConfirm => 'Ricevi';

  @override
  String get storeTestBanner =>
      'Negozio e annunci in modalità di prova: nessun addebito. I pagamenti veri arrivano con la pubblicazione.';

  @override
  String get itemNoEffect => 'Questo oggetto ora non ha effetto';

  @override
  String get gameSettings => 'Impostazioni partita';

  @override
  String get itemReveal => 'Rivela';

  @override
  String get itemRevealDesc =>
      'Riempie la casella scelta con la risposta giusta.';

  @override
  String get itemUndo => 'Annulla';

  @override
  String get itemUndoDesc => 'Annulla l’ultima mossa.';

  @override
  String get itemHammer => 'Martello';

  @override
  String get itemHammerDesc => 'Scegli una tessera da rompere.';

  @override
  String get itemShuffle => 'Nuova mano';

  @override
  String get itemShuffleDesc => 'Cambia i tre pezzi in mano.';

  @override
  String get itemBomb => 'Bomba';

  @override
  String get itemBombDesc => 'Scegli dove esplodere: libera la zona intorno.';

  @override
  String get shopTitle => 'Negozio';

  @override
  String get shopDiamonds => 'Diamanti';

  @override
  String get shopItems => 'Oggetti speciali';

  @override
  String shopWatchAd(int count) {
    return 'Guarda un annuncio: +$count diamanti';
  }

  @override
  String diamondsCount(int count) {
    return '$count diamanti';
  }

  @override
  String get getWithAd => 'Ottieni con un annuncio';

  @override
  String buyForDiamonds(int cost, int have) {
    return 'Usa $cost diamanti (ne hai $have)';
  }

  @override
  String get reviveQuestion => 'Vuoi continuare da dove eri?';

  @override
  String get reviveWithAd => 'Continua con un annuncio';

  @override
  String get reviveNo => 'Termina';

  @override
  String get sessionResumed => 'Partita ripresa da dove l’avevi lasciata';

  @override
  String get gotIt => 'Capito, giochiamo!';

  @override
  String dailyReward(int n) {
    return 'Premio del giorno: +$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '$days giorni di fila! Domani vale di più.';
  }

  @override
  String dailyRewardHint(int n) {
    return 'Completalo e vinci $n 💎';
  }

  @override
  String get dailyRewardDone => 'Premio di oggi già ottenuto ✓';

  @override
  String get gameDesmontaName => 'Smonta';

  @override
  String get gameDesmontaTagline =>
      'Fai uscire i cubetti dalla loro freccia finché il blocco sparisce';

  @override
  String get desmontaHowTo =>
      'Trascina il dito per girare il blocco. Tocca un cubetto: esce dalla sua freccia se non c’è niente davanti. Attenzione: mosse e tempo sono contati.';

  @override
  String get desmontaLeft => 'Cubetti';

  @override
  String get movesLeftLabel => 'Mosse';

  @override
  String get outOfTime => 'Tempo scaduto';

  @override
  String get outOfMoves => 'Mosse finite';

  @override
  String get invertRotation => 'Inverti la rotazione';

  @override
  String get resetView => 'Torna alla posizione iniziale';

  @override
  String get itemPick => 'Pinza';

  @override
  String get itemPickDesc => 'Tocca un pezzo per toglierlo, anche se bloccato.';

  @override
  String get itemMix => 'Mescola';

  @override
  String get itemMixDesc =>
      'Cambia le frecce dei pezzi rimasti, sempre con un’uscita.';

  @override
  String get pickPrompt => 'Tocca il pezzo da togliere';

  @override
  String get appSubtitle => 'Sfide per la mente';

  @override
  String get hintButton => 'Aiuto';

  @override
  String get hintFree => 'gratis';

  @override
  String get hintAdShort => 'annuncio';

  @override
  String get hintTitle => 'Usare un aiuto?';

  @override
  String get hintDesc =>
      'L\'aiuto mostra una mossa giusta o segna ciò che è sbagliato. Ogni aiuto toglie una stella.';

  @override
  String get hintDailyNote =>
      'Sfida del giorno: 1º aiuto gratis, 2º con annuncio.';

  @override
  String get hintWatchAd => 'Guarda un annuncio e usa l\'aiuto';

  @override
  String get hintFreeUsed => 'Aiuto gratis della sfida del giorno';

  @override
  String hintWrongMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caselle in rosso sono sbagliate',
      one: '1 casella in rosso è sbagliata',
    );
    return '$_temp0';
  }

  @override
  String get hintAllRight =>
      'Niente di sbagliato finora. La mano mostra il prossimo passo.';

  @override
  String hintsUsedNote(int count) {
    return 'Aiuti usati: $count (−$count ⭐)';
  }

  @override
  String get zoomReset => 'Dimensione normale';

  @override
  String get gameSobeName => 'Sali';

  @override
  String get gameSobeTagline => 'Lancia blocchi in alto e unisci gli uguali';

  @override
  String get sobeHowTo =>
      'Tocca una colonna per lanciare il prossimo blocco: sale finché tocca l\'ultimo di quella colonna. Blocchi uguali a contatto (sopra o di lato) si uniscono e raddoppiano, anche a catena. Finisce quando il blocco non entra in nessuna colonna.';

  @override
  String get modeDailyHardDesc =>
      'Una sfida difficile al giorno, uguale per tutti';

  @override
  String get rankingsTabDemo => 'Demo';

  @override
  String get rankingsTabMine => 'I miei risultati';

  @override
  String get rankingsDemoBanner =>
      'Classifica dimostrativa: giocatori fittizi per allenarti a competere. I tuoi risultati reali restano separati; la classifica reale arriverà con la modalità online.';

  @override
  String get rankingsDailyBoard => 'Sfida di oggi';

  @override
  String get rankingsRecordsBoard => 'Record';

  @override
  String get rankingsByTime => 'Tempi migliori';

  @override
  String get rankingsByScore => 'Punteggi più alti';

  @override
  String get rankingsEndlessNote => 'Miglior partita in Sfida QI';

  @override
  String get rankingsYou => 'Tu';

  @override
  String rankingsPosition(int rank, int total) {
    return 'La tua posizione: #$rank su $total';
  }

  @override
  String get rankingsNotPlayed =>
      'Non sei ancora in questa classifica. Gioca per entrare!';

  @override
  String goalNext(String name, String value) {
    return 'Prossimo obiettivo: superare $name ($value)';
  }

  @override
  String get goalTop => 'Sei il n. 1 della classifica dimostrativa!';

  @override
  String goalEnter(String value) {
    return 'Obiettivo: entrare in classifica ($value)';
  }

  @override
  String yourRecord(String value) {
    return 'Il tuo record: $value';
  }

  @override
  String yourBestTime(String value) {
    return 'Il tuo tempo migliore: $value';
  }

  @override
  String demoRankShort(int rank) {
    return '#$rank nella classifica dimostrativa';
  }

  @override
  String get competeTitle => 'Competizione';

  @override
  String bonusRecord(int n) {
    return 'Nuovo record personale: +$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return 'Livello $stage raggiunto: +$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return 'Obiettivo: $name';
  }

  @override
  String get achClaimInProfile => 'Riscatta il premio in Profilo › Obiettivi';

  @override
  String get achClaim => 'Riscatta';

  @override
  String achClaimAll(int n) {
    return 'Riscatta tutto ($n)';
  }

  @override
  String achSummary(int done, int total) {
    return '$done su $total sbloccati';
  }

  @override
  String achToClaim(int n) {
    return '$n da riscattare';
  }

  @override
  String get achGeneral => 'Generali';

  @override
  String get achSecretName => 'Obiettivo segreto';

  @override
  String get achSecretHint => 'Continua a giocare per scoprirlo';

  @override
  String get achFirst => 'Completa la tua prima partita';

  @override
  String achPlays(int n) {
    return 'Completa $n partite';
  }

  @override
  String achScore(String points) {
    return 'Fai $points punti in una partita';
  }

  @override
  String achScoreEndless(String points) {
    return 'Fai $points punti in una partita di Sfida QI';
  }

  @override
  String achDailyTime(String time) {
    return 'Completa una sfida giornaliera in meno di $time';
  }

  @override
  String achStreak(int n) {
    return 'Supera $n livelli di fila senza perdere';
  }

  @override
  String achDaily(int n) {
    return 'Completa $n sfide giornaliere';
  }

  @override
  String achStages(int n) {
    return 'Supera $n livelli del percorso';
  }

  @override
  String achStagesAll(int n) {
    return 'Completa tutto il percorso ($n livelli)';
  }

  @override
  String achPerfect(int n) {
    return 'Ottieni 3 stelle senza suggerimenti in $n livelli';
  }

  @override
  String achTotalPlays(int n) {
    return 'Completa $n partite in totale';
  }

  @override
  String achExplorer(int n) {
    return 'Gioca a tutti i $n giochi';
  }

  @override
  String achDailyDays(int n) {
    return 'Fai una sfida giornaliera in $n giorni diversi';
  }

  @override
  String get achDailyFull =>
      'Completa tutte le sfide giornaliere nello stesso giorno';

  @override
  String achAvatars(int n) {
    return 'Colleziona $n icone del profilo';
  }

  @override
  String achClaimed(int n) {
    return 'Riscatta $n obiettivi';
  }

  @override
  String get achSecretOwl => 'Gufo: gioca tra mezzanotte e le 5';

  @override
  String get achSecretFlash =>
      'Fulmine: supera un livello dal 10 in poi in meno di 5 secondi';

  @override
  String get achSecretLucky =>
      'Fortunato: finisci con un punteggio che termina in 777';

  @override
  String get achSecretPure =>
      'Mente pura: completa una giornaliera senza suggerimenti, oggetti o rinascite';

  @override
  String get achSecretComeback =>
      'Rimonta: completa una partita dopo aver continuato';

  @override
  String get achSecretBirthday =>
      'Anniversario: gioca un anno dopo aver iniziato';

  @override
  String get tierBronze => 'Bronzo';

  @override
  String get tierSilver => 'Argento';

  @override
  String get tierGold => 'Oro';

  @override
  String get tierDiamond => 'Diamante';

  @override
  String get rewardAvatar => 'Icona esclusiva';

  @override
  String rewardTitle(String title) {
    return 'Titolo: $title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$n× $item';
  }

  @override
  String get rewardGot => 'Premio ricevuto!';

  @override
  String titleMaster(String game) {
    return 'Maestro di $game';
  }

  @override
  String get titleExplorer => 'Esploratore';

  @override
  String get titleMarathon => 'Maratoneta';

  @override
  String get titleDailyHero => 'Eroe del giorno';

  @override
  String get titleSpeedster => 'Velocista';

  @override
  String get titlePerfectionist => 'Perfezionista';

  @override
  String get titleUnstoppable => 'Inarrestabile';

  @override
  String get titleCollector => 'Collezionista';

  @override
  String get titleLegend => 'Leggenda';

  @override
  String get titleNightOwl => 'Nottambulo';

  @override
  String get titleLightning => 'Fulmine';

  @override
  String get titleChoose => 'Titolo';

  @override
  String get titleNone => 'Nessun titolo';

  @override
  String get titlesEmpty => 'Sblocca titoli con gli obiettivi.';

  @override
  String get avatarChoose => 'Icona del profilo';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$n su $total icone';
  }

  @override
  String get avatarByAchievement => 'Si sblocca con un obiettivo';

  @override
  String get avatarUse => 'Usa';

  @override
  String get avatarInUse => 'In uso';

  @override
  String get avatarFilterAll => 'Tutte';

  @override
  String get avatarGroupAnimals => 'Animali';

  @override
  String get avatarGroupCharacters => 'Personaggi';

  @override
  String get avatarGroupObjects => 'Oggetti';

  @override
  String get avatarGroupFood => 'Cibo';

  @override
  String get avatarGroupNature => 'Natura';

  @override
  String get avatarGroupSports => 'Sport';

  @override
  String get avatarGroupSymbols => 'Simboli';

  @override
  String get avatarGroupDrawings => 'Disegni';

  @override
  String get shopAvatars => 'Icone del profilo';

  @override
  String shopAvatarsDesc(int n) {
    return '$n icone: animali, personaggi, disegni e altro';
  }

  @override
  String shopAdLimit(int n) {
    return 'Pubblicità con premio: ne restano $n oggi';
  }

  @override
  String get shopAdLimitReached =>
      'Hai visto tutte le pubblicità con premio di oggi. Torna domani!';

  @override
  String get backupIntro =>
      'I tuoi progressi sono salvati su questo dispositivo e nel backup automatico di Google, se attivo. Per reinstallare o cambiare telefono in sicurezza, esporta un file e conservalo su Drive, via e-mail o dove preferisci.';

  @override
  String get backupExport => 'Esporta progressi';

  @override
  String get backupExportSub =>
      'File con obiettivi, diamanti, icone, record, livelli e impostazioni';

  @override
  String get backupImport => 'Importa progressi';

  @override
  String get backupImportSub =>
      'Sostituisce i progressi di questo dispositivo con quelli del file';

  @override
  String get backupImportConfirmTitle => 'Importare i progressi?';

  @override
  String get backupImportConfirm =>
      'I progressi attuali di questo dispositivo saranno sostituiti da quelli del file. Se cambi idea, puoi annullare in questa schermata.';

  @override
  String get backupImportAction => 'Importa';

  @override
  String get backupUndo => 'Annulla ultima importazione';

  @override
  String get backupUndoSub => 'Torna ai progressi di prima dell\'importazione';

  @override
  String get backupExported => 'File salvato';

  @override
  String get backupImported => 'Progressi ripristinati';

  @override
  String get backupUndone => 'Importazione annullata';

  @override
  String get backupInvalid => 'File non valido o danneggiato';

  @override
  String get backupNewer =>
      'Questo file proviene da una versione più recente dell\'app. Aggiorna l\'app e riprova.';

  @override
  String get backupError => 'Impossibile accedere al file';

  @override
  String get backupCopyTitle => 'Codice dei tuoi progressi';

  @override
  String get backupCopyText =>
      'Copia questo codice e conservalo in un posto sicuro (e-mail, note, Drive).';

  @override
  String get backupCopy => 'Copia';

  @override
  String get backupCopied => 'Copiato';

  @override
  String get backupPasteTitle => 'Incolla il codice dei progressi';

  @override
  String get backupOnlineNote =>
      'Il trasferimento tra telefoni che disattiva il vecchio dispositivo arriverà con l\'account online. Fino ad allora, il file serve a ripristinare i tuoi progressi.';

  @override
  String get itemUpgrade => 'Evolvi';

  @override
  String get itemUpgradeDesc => 'Scegli una tessera: sale di un livello.';

  @override
  String get itemLine => 'Fulmine';

  @override
  String get itemLineDesc =>
      'Scegli una casella: libera la sua riga e colonna.';

  @override
  String get itemReshuffle => 'Mescola';

  @override
  String get itemReshuffleDesc => 'Sposta le tessere del tabellone a caso.';

  @override
  String aimPrompt(String item) {
    return 'Tocca dove usare: $item';
  }

  @override
  String get aimConfirm => 'Usa';

  @override
  String get aimNothingHere => 'Qui non colpisce niente. Tocca altrove.';

  @override
  String dailyGoalTile(String target, int moves) {
    return 'Obiettivo: crea la tessera $target in massimo $moves mosse';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return 'Obiettivo: libera $target righe in massimo $moves pezzi';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now su $target · restano $left mosse';
  }

  @override
  String get dailyGoalDone => 'Obiettivo raggiunto!';

  @override
  String get dailyGoalMissed => 'Obiettivo mancato';

  @override
  String dailyGoalScoreDone(int left) {
    return '1000 punti per l’obiettivo + bonus per $left mosse avanzate';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return 'Sei arrivato al $percent% dell’obiettivo';
  }

  @override
  String get dailyGoalNoItems =>
      'Nella sfida del giorno niente oggetti né rinascita: tutti uguali.';

  @override
  String get dailyGiveUpConfirm =>
      'Ricominciare chiude questo tentativo, che vale come risultato di oggi. I prossimi saranno allenamento.';

  @override
  String get somaHintOver =>
      'Alcuni totali superano l’obiettivo (in rosso). Correggili prima di chiedere un aiuto.';

  @override
  String get somaHintRevealed =>
      'L’aiuto ha corretto una casella (bordo blu). Resta bloccata.';

  @override
  String get sobeRuleIma => 'Calamita';

  @override
  String get sobeRuleDobroDesc =>
      'Due blocchi uguali a contatto si uniscono e raddoppiano: 2+2=4';

  @override
  String get sobeRuleTrioDesc =>
      'Si uniscono solo tre o più blocchi uguali collegati: 3,3,3 → 9';

  @override
  String get sobeRuleImaDesc =>
      'Come Doppio, ma a volte arriva una calamita: copia il blocco che tocca e attira gli uguali della stessa riga e colonna';

  @override
  String get calendarTooltip => 'Calendario e sfide';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarTabPresence => 'Presenza';

  @override
  String get calendarTabChallenges => 'Sfide';

  @override
  String get checkInButton => 'Segna la presenza di oggi';

  @override
  String get checkInDone => 'Presenza di oggi confermata ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return 'Ogni giorno: $diamonds 💎 e $xp XP';
  }

  @override
  String get claimChecking => 'Verifica della data…';

  @override
  String get claimOffline =>
      'Nessuna connessione. Collegati per confermare la data e ricevere il premio.';

  @override
  String get claimWrongDate =>
      'La data del dispositivo non corrisponde a quella di internet. Attiva data e ora automatiche.';

  @override
  String presenceStreak(int n) {
    return 'Serie: $n giorni';
  }

  @override
  String newDayAt(String time) {
    return 'Nuovo giorno alle $time (uguale per tutti)';
  }

  @override
  String get weekTitle => 'Questa settimana';

  @override
  String get weekChestHint =>
      'La presenza in tutti i 7 giorni (lun.–dom.) apre il forziere settimanale.';

  @override
  String get monthChestHint =>
      'La presenza ogni giorno del mese apre il forziere grande.';

  @override
  String get chestReady => 'Forziere pronto! Tocca per aprire';

  @override
  String get chestOpened => 'Forziere aperto ✓';

  @override
  String get chestMissed => 'Manca un giorno: questo forziere resta chiuso.';

  @override
  String get prizeTitle => 'Hai ottenuto';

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
  String get challengesDaily => 'Sfide del giorno';

  @override
  String get challengesMonthly => 'Sfide del mese';

  @override
  String get challengesDailyNote => 'Uguali per tutti. Ognuna dà oggetti.';

  @override
  String dailyTrioBonus(int diamonds) {
    return 'Completa tutte e 3: +$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return 'Completa tutte e 4: +$diamonds 💎 e oggetti';
  }

  @override
  String get claimButton => 'Ritira';

  @override
  String chStages(int n) {
    return 'Vinci $n livelli del percorso';
  }

  @override
  String chStagesIn(int n, String game) {
    return 'Vinci $n livelli in $game';
  }

  @override
  String chStars3(int n) {
    return 'Vinci $n livelli con 3 stelle';
  }

  @override
  String chPure(int n) {
    return 'Vinci $n livelli senza aiuti né oggetti';
  }

  @override
  String chDailies(int n) {
    return 'Completa la sfida giornaliera di $n giochi';
  }

  @override
  String chEndless(int n, String mode) {
    return 'Termina $n partite in modalità $mode';
  }

  @override
  String chScore(int n) {
    return 'Gioca $n partite ai giochi a punti';
  }

  @override
  String chGames(int n) {
    return 'Gioca a $n giochi diversi';
  }

  @override
  String chXp(int n) {
    return 'Guadagna $n XP giocando';
  }

  @override
  String chTrios(int n) {
    return 'Completa le 3 sfide del giorno in $n giorni';
  }

  @override
  String chAchievements(int n) {
    return 'Riscatta $n obiettivi';
  }

  @override
  String chLogins(int n) {
    return 'Segna la presenza in $n giorni';
  }

  @override
  String levelLabel(int n) {
    return 'Livello $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => 'Livello massimo';

  @override
  String levelUp(int n) {
    return 'Sei salito al livello $n!';
  }

  @override
  String rankUp(String name, int diamonds) {
    return 'Nuovo grado: $name (+$diamonds 💎)';
  }

  @override
  String get ranksTitle => 'Gradi';

  @override
  String nextRankAt(String name, int n) {
    return 'Prossimo: $name al livello $n';
  }

  @override
  String rankPrize(int n) {
    return 'Premio: $n 💎';
  }

  @override
  String get xpHowTitle => 'Come guadagnare XP';

  @override
  String get xpHowStages =>
      'Nuovo livello: da 10 a 40 XP (più difficile, più XP; +15% per stella in più)';

  @override
  String get xpHowDaily =>
      'Sfida giornaliera di ogni gioco: 40 XP (+10 senza aiuti)';

  @override
  String get xpHowPlays =>
      'Sfida QI e giochi a punti: da 5 a 50 XP in base al punteggio';

  @override
  String get xpHowAchievements => 'Obiettivi: da 40 a 600 XP';

  @override
  String get xpHowCalendar => 'Presenze, forzieri e sfide: da 10 a 500 XP';

  @override
  String dailyDoubleAd(int n) {
    return 'Raddoppia con un annuncio (+$n 💎)';
  }

  @override
  String get dailyDoubled => 'Premio raddoppiato ✓';
}
