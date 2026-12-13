// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

  @override
  String get navHome => 'Accueil';

  @override
  String get navGames => 'Jeux';

  @override
  String get navRankings => 'Classements';

  @override
  String get navProfile => 'Profil';

  @override
  String homeGreeting(String name) {
    return 'Bonjour, $name';
  }

  @override
  String get homeWelcome => 'Bienvenue';

  @override
  String get homeDailyTitle => 'Défi du jour';

  @override
  String get homeDailySubtitle => 'Le même défi pour tous aujourd’hui';

  @override
  String get homeAllGames => 'Tous les jeux';

  @override
  String get comingSoon => 'Bientôt';

  @override
  String get play => 'Jouer';

  @override
  String get gameTramaName => 'Trama';

  @override
  String get gameTramaTagline =>
      'Reliez les points identiques et remplissez tout le plateau';

  @override
  String get gameSaidaName => 'Sortie';

  @override
  String get gameSaidaTagline =>
      'Faites glisser chaque bloc dans le sens de sa flèche';

  @override
  String get gamePinosName => 'Vis';

  @override
  String get gamePinosTagline => 'Dévissez et faites tomber les planches';

  @override
  String get gamePilhaName => 'Mahjong Pile';

  @override
  String get gamePilhaTagline =>
      'Mahjong de paires : videz la table couche par couche';

  @override
  String get gameSomaName => 'Somme';

  @override
  String get gameSomaTagline =>
      'Remplissez la grille pour que chaque total soit juste';

  @override
  String get modeCampaign => 'Campagne';

  @override
  String get modeEndless => 'Défi QI';

  @override
  String get modeDaily => 'Quotidien';

  @override
  String modeCampaignDesc(int count) {
    return '$count niveaux sur un seul parcours, de plus en plus difficiles';
  }

  @override
  String get modeEndlessDesc =>
      'Des défis sans fin, de plus en plus difficiles à chaque réussite';

  @override
  String get modeDailyDesc => 'Un défi massif par jour, le même pour tous';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Moyen';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get difficultyExtreme => 'Extrême';

  @override
  String get difficultyCompetitive => 'Compétitif';

  @override
  String get levelSelectTitle => 'Niveaux';

  @override
  String get levelLocked => 'Verrouillé';

  @override
  String get gameInDevelopment =>
      'Ce jeu est encore en construction. Il arrive à la prochaine étape.';

  @override
  String get rankingsTitle => 'Classements';

  @override
  String get rankingsOfflineBanner =>
      'Les classements en ligne ne sont pas encore disponibles. Voici vos meilleurs résultats sur cet appareil.';

  @override
  String get rankingsEmpty =>
      'Aucun résultat pour l\'instant. Jouez une partie pour voir vos scores ici.';

  @override
  String get periodDaily => 'Aujourd\'hui';

  @override
  String get periodWeekly => 'Cette semaine';

  @override
  String get periodMonthly => 'Ce mois-ci';

  @override
  String get periodAllTime => 'Depuis toujours';

  @override
  String get rankingsAllGames => 'Tous les jeux';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString coups',
      one: '1 coup',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points pts';
  }

  @override
  String get profileTitle => 'Profil';

  @override
  String get profilePlayerId => 'ID joueur';

  @override
  String get profileNicknameLocalNote =>
      'Réservé sur cet appareil. Il sera confirmé dans le monde entier à l\'arrivée des fonctions en ligne.';

  @override
  String get statGamesPlayed => 'Parties jouées';

  @override
  String get statLevelsCompleted => 'Niveaux terminés';

  @override
  String get statPlayTime => 'Temps de jeu';

  @override
  String get statBestEndless => 'Meilleur score au Défi QI';

  @override
  String get statDailyStreak => 'Série quotidienne';

  @override
  String get achievementsTitle => 'Succès';

  @override
  String get achievementsEmpty => 'Les succès arrivent avec le premier jeu.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue de l\'appareil';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Automatique';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsSound => 'Son';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsBackup => 'Sauvegarde et transfert';

  @override
  String get settingsBackupSoon => 'Exporter et importer ta progression';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsPrivacyText =>
      'Nous ne collectons ni e-mail, ni téléphone, ni nom. Votre progression reste sur cet appareil.';

  @override
  String get settingsAbout => 'À propos';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get nicknameTitle => 'Choisissez votre pseudo';

  @override
  String get nicknameSubtitle =>
      'C\'est ainsi que les autres joueurs vous verront. Ni e-mail ni mot de passe.';

  @override
  String get nicknameHint => 'Pseudo';

  @override
  String get nicknameRules => '3 à 16 lettres, chiffres, _ ou .';

  @override
  String get nicknameConfirm => 'Commencer à jouer';

  @override
  String get nicknameAvailable => 'Disponible';

  @override
  String get nicknameErrorTooShort => 'Trop court';

  @override
  String get nicknameErrorTooLong => 'Trop long';

  @override
  String get nicknameErrorInvalidChars =>
      'Utilisez seulement des lettres, chiffres, _ et .';

  @override
  String get nicknameErrorMixedScripts =>
      'Ne mélangez pas les alphabets dans un nom';

  @override
  String get nicknameErrorReserved => 'Ce nom est réservé';

  @override
  String get nicknameErrorOffensive => 'Ce nom n\'est pas autorisé';

  @override
  String get nicknameErrorTaken => 'Déjà pris';

  @override
  String get nicknameChange => 'Changer de pseudo';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get tramaMoves => 'Coups';

  @override
  String get tramaFilled => 'Rempli';

  @override
  String get tramaPairs => 'Paires';

  @override
  String get tramaTime => 'Temps';

  @override
  String get undo => 'Annuler';

  @override
  String get restart => 'Recommencer';

  @override
  String get levelComplete => 'Niveau terminé !';

  @override
  String get nextLevel => 'Niveau suivant';

  @override
  String get back => 'Retour';

  @override
  String get scoreLabel => 'Score';

  @override
  String levelTitle(int level) {
    return 'Niveau $level';
  }

  @override
  String get endlessRunOver => 'Temps écoulé !';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString défis résolus',
      one: '1 défi résolu',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => 'Combo';

  @override
  String get dailyPracticeNote =>
      'Vous avez déjà joué le défi du jour. Cette partie est un entraînement et ne change pas votre résultat.';

  @override
  String get copyResult => 'Copier le résultat';

  @override
  String get copied => 'Copié';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game du jour · $difficulty : $score pts, $moves coups, $time';
  }

  @override
  String get playAgain => 'Rejouer';

  @override
  String seedLabel(String seed) {
    return 'Graine $seed';
  }

  @override
  String get tramaHowTo =>
      'Reliez chaque paire de points identiques. Les chemins ne peuvent pas se croiser et toutes les cases doivent être remplies.';

  @override
  String starsLabel(int count) {
    return '$count étoiles sur 3';
  }

  @override
  String get outOfLives => 'Plus de vies';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get livesLabel => 'Vies';

  @override
  String get saidaHowTo =>
      'Touchez un bloc pour le faire glisser dans le sens de la flèche. Il ne sort que si le chemin jusqu’au bord est libre. Les blocs bleus en cachent un autre ; les violets tournent à chaque sortie.';

  @override
  String get saidaBlocksLeft => 'Blocs';

  @override
  String get mistakesLabel => 'Erreurs';

  @override
  String continueStage(int stage) {
    return 'Continuer · Niveau $stage';
  }

  @override
  String trailProgress(int done, int total) {
    return '$done niveaux terminés sur $total';
  }

  @override
  String get allLevels => 'Tous les niveaux';

  @override
  String get pinosHowTo =>
      'Touchez une vis pour la retirer. Les vis sous une planche doivent attendre. Sans vis, la planche tombe. Trois vis de même couleur dans la boîte disparaissent ; si la boîte est pleine, vous perdez.';

  @override
  String get pinosPinsLeft => 'Vis';

  @override
  String get pinosTrayFull => 'Boîte pleine !';

  @override
  String get pilhaHowTo =>
      'Touchez deux tuiles libres avec le même symbole pour les retirer. Une tuile est libre si rien n\'est posé dessus et que son côté gauche ou droit est dégagé. Les tuiles pâles sont encore bloquées.';

  @override
  String get pilhaTilesLeft => 'Tuiles';

  @override
  String get pilhaStuck => 'Plus de paires libres !';

  @override
  String get somaHowTo =>
      'Touchez les cases pour les colorier. Dans chaque ligne et colonne, les nombres coloriés doivent faire le total indiqué au bout. Toute combinaison qui respecte tous les totaux gagne.';

  @override
  String get somaLines => 'Totaux';

  @override
  String get gameQuadraName => 'Quadra';

  @override
  String get gameQuadraTagline =>
      'Chaque symbole une fois par ligne, colonne et bloc';

  @override
  String get gameFundeName => 'Fusion';

  @override
  String get gameFundeTagline =>
      'Glissez et fusionnez des nombres avec quatre règles';

  @override
  String get gameEncaixeName => 'Emboîte';

  @override
  String get gameEncaixeTagline =>
      'Placez des pièces et complétez lignes et colonnes';

  @override
  String get fundeRuleDobro => 'Double';

  @override
  String get fundeRuleTrio => 'Trio';

  @override
  String get fundeRuleFibo => 'Fibo';

  @override
  String get fundeRuleMuralha => 'Remparts';

  @override
  String get fundeRuleDobroDesc =>
      'Deux tuiles égales doublent : 1+1=2, 2+2=4…';

  @override
  String get fundeRuleTrioDesc =>
      'Seules trois tuiles égales alignées fusionnent : 1,1,1 → 3 ; 3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc =>
      'Les voisins dans la suite 1, 1, 2, 3, 5, 8… s’additionnent';

  @override
  String get fundeRuleMuralhaDesc =>
      'Comme Double, mais des pierres fixes bloquent le passage';

  @override
  String get fundeHowTo =>
      'Glissez pour déplacer toutes les tuiles. Celles qui respectent la règle choisie fusionnent et rapportent des points. De nouvelles tuiles apparaissent à chaque coup ; la partie finit quand plus rien ne bouge.';

  @override
  String get fundeBestTile => 'Meilleure tuile';

  @override
  String get encaixeHowTo =>
      'Faites glisser les pièces sur la grille. Les lignes et colonnes pleines disparaissent et rapportent des points ; plusieurs d’un coup valent bien plus. Touchez une pièce pour la tourner (utilise un tour ; vider deux lignes d’un coup en rend un). La partie finit quand aucune pièce ne rentre.';

  @override
  String get encaixeLines => 'Lignes';

  @override
  String get encaixeTurns => 'Tours';

  @override
  String get quadraHowTo =>
      'Touchez une case vide et choisissez un symbole. Chaque ligne, colonne et bloc doit contenir chaque symbole une seule fois. Les bonnes réponses d’affilée augmentent le combo ; une erreur coûte des points et remet le combo à zéro. Utilisez les notes pour marquer les candidats.';

  @override
  String get quadraNotes => 'Notes';

  @override
  String get quadraErase => 'Effacer notes';

  @override
  String get sizeMassive => 'Massif';

  @override
  String get boardSizeLabel => 'Taille du plateau';

  @override
  String get ruleLabel => 'Règle';

  @override
  String get bestLabel => 'Record';

  @override
  String get newRecord => 'Nouveau record !';

  @override
  String get gameOverTitle => 'Partie terminée';

  @override
  String get boardCleared => 'Grille complète !';

  @override
  String get newGame => 'Nouvelle partie';

  @override
  String get newGameConfirm =>
      'Commencer une autre partie ? Celle-ci ne sera pas enregistrée.';

  @override
  String get generatingBoard => 'Préparation du plateau…';

  @override
  String get howToPlay => 'Comment jouer';

  @override
  String get scoreModeTitle => 'Partie libre';

  @override
  String get scoreModeDesc =>
      'Sans niveaux : jouez jusqu’au blocage et battez votre record. Chaque taille a son propre record.';

  @override
  String get adTestTitle => 'Pub de test';

  @override
  String get adTestBody =>
      'Une vraie pub apparaîtra ici à la publication de l’app.';

  @override
  String get adCollect => 'Récupérer';

  @override
  String get storeTestTitle => 'Achat de test';

  @override
  String storeTestBody(int count) {
    return 'La boutique n’est pas encore reliée. Rien n’est facturé : vous recevez $count diamants de test.';
  }

  @override
  String get storeTestConfirm => 'Recevoir';

  @override
  String get storeTestBanner =>
      'Boutique et pubs en mode test : rien n’est facturé. Les vrais paiements arriveront à la publication.';

  @override
  String get itemNoEffect => 'Cet objet n’a pas d’effet maintenant';

  @override
  String get gameSettings => 'Réglages de la partie';

  @override
  String get itemReveal => 'Révéler';

  @override
  String get itemRevealDesc => 'Remplit la case choisie avec la bonne réponse.';

  @override
  String get itemUndo => 'Annuler';

  @override
  String get itemUndoDesc => 'Annule le dernier coup.';

  @override
  String get itemHammer => 'Marteau';

  @override
  String get itemHammerDesc => 'Choisissez une tuile à casser.';

  @override
  String get itemShuffle => 'Nouvelle main';

  @override
  String get itemShuffleDesc => 'Remplace les trois pièces en main.';

  @override
  String get itemBomb => 'Bombe';

  @override
  String get itemBombDesc => 'Choisissez où exploser : vide la zone autour.';

  @override
  String get shopTitle => 'Boutique';

  @override
  String get shopDiamonds => 'Diamants';

  @override
  String get shopItems => 'Objets spéciaux';

  @override
  String shopWatchAd(int count) {
    return 'Regarder une pub : +$count diamants';
  }

  @override
  String diamondsCount(int count) {
    return '$count diamants';
  }

  @override
  String get getWithAd => 'Obtenir avec une pub';

  @override
  String buyForDiamonds(int cost, int have) {
    return 'Utiliser $cost diamants (vous en avez $have)';
  }

  @override
  String get reviveQuestion => 'Continuer là où vous en étiez ?';

  @override
  String get reviveWithAd => 'Continuer avec une pub';

  @override
  String get reviveNo => 'Terminer';

  @override
  String get sessionResumed => 'Partie reprise là où vous l’aviez laissée';

  @override
  String get gotIt => 'Compris, on joue !';

  @override
  String dailyReward(int n) {
    return 'Prix du jour : +$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '$days jours d’affilée ! Demain vaut plus.';
  }

  @override
  String dailyRewardHint(int n) {
    return 'Terminez-le et gagnez $n 💎';
  }

  @override
  String get dailyRewardDone => 'Prix du jour déjà gagné ✓';

  @override
  String get gameDesmontaName => 'Démonte';

  @override
  String get gameDesmontaTagline =>
      'Sortez les petits cubes par leur flèche jusqu’à ce que le bloc disparaisse';

  @override
  String get desmontaHowTo =>
      'Glissez le doigt pour tourner le bloc. Touchez un cube : il sort par sa flèche si rien ne le gêne. Attention : les coups et le temps sont comptés.';

  @override
  String get desmontaLeft => 'Cubes';

  @override
  String get movesLeftLabel => 'Coups';

  @override
  String get outOfTime => 'Temps écoulé';

  @override
  String get outOfMoves => 'Plus de coups';

  @override
  String get invertRotation => 'Inverser la rotation';

  @override
  String get resetView => 'Revenir à la position de départ';

  @override
  String get itemPick => 'Pince';

  @override
  String get itemPickDesc => 'Touchez une pièce pour la retirer, même bloquée.';

  @override
  String get itemMix => 'Mélanger';

  @override
  String get itemMixDesc =>
      'Change les flèches des pièces restantes, toujours avec une sortie.';

  @override
  String get pickPrompt => 'Touchez la pièce à retirer';

  @override
  String get appSubtitle => 'Défis de l’esprit';

  @override
  String get hintButton => 'Indice';

  @override
  String get hintFree => 'gratuit';

  @override
  String get hintAdShort => 'pub';

  @override
  String get hintTitle => 'Utiliser un indice ?';

  @override
  String get hintDesc =>
      'L\'indice montre un bon coup ou marque ce qui est faux. Chaque indice retire une étoile.';

  @override
  String get hintDailyNote =>
      'Défi du jour : 1er indice gratuit, 2e avec une pub.';

  @override
  String get hintWatchAd => 'Voir une pub et utiliser l\'indice';

  @override
  String get hintFreeUsed => 'Indice gratuit du défi du jour';

  @override
  String hintWrongMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cases en rouge sont fausses',
      one: '1 case en rouge est fausse',
    );
    return '$_temp0';
  }

  @override
  String get hintAllRight =>
      'Rien de faux pour l\'instant. La main montre la suite.';

  @override
  String hintsUsedNote(int count) {
    return 'Indices utilisés : $count (−$count ⭐)';
  }

  @override
  String get zoomReset => 'Taille normale';

  @override
  String get gameSobeName => 'Monte';

  @override
  String get gameSobeTagline => 'Lancez des blocs vers le haut et fusionnez';

  @override
  String get sobeHowTo =>
      'Touchez une colonne pour lancer le bloc suivant : il monte jusqu\'au dernier bloc de la colonne. Les blocs égaux qui se touchent (dessus ou à côté) fusionnent et doublent, parfois en chaîne. La partie finit quand le bloc ne rentre plus nulle part.';

  @override
  String get modeDailyHardDesc =>
      'Un défi difficile par jour, le même pour tous';

  @override
  String get rankingsTabDemo => 'Démo';

  @override
  String get rankingsTabMine => 'Mes résultats';

  @override
  String get rankingsDemoBanner =>
      'Classement de démonstration : joueurs fictifs pour s\'entraîner à la compétition. Vos vrais résultats restent à part ; le vrai classement arrivera avec le mode en ligne.';

  @override
  String get rankingsDailyBoard => 'Défi du jour';

  @override
  String get rankingsRecordsBoard => 'Records';

  @override
  String get rankingsByTime => 'Meilleurs temps';

  @override
  String get rankingsByScore => 'Meilleurs scores';

  @override
  String get rankingsEndlessNote => 'Meilleure partie au Défi QI';

  @override
  String get rankingsYou => 'Vous';

  @override
  String rankingsPosition(int rank, int total) {
    return 'Votre position : n°$rank sur $total';
  }

  @override
  String get rankingsNotPlayed =>
      'Vous n\'êtes pas encore dans ce tableau. Jouez pour y entrer !';

  @override
  String goalNext(String name, String value) {
    return 'Prochain objectif : battre $name ($value)';
  }

  @override
  String get goalTop => 'Vous êtes n°1 du classement de démo !';

  @override
  String goalEnter(String value) {
    return 'Objectif : entrer dans le tableau ($value)';
  }

  @override
  String yourRecord(String value) {
    return 'Votre record : $value';
  }

  @override
  String yourBestTime(String value) {
    return 'Votre meilleur temps : $value';
  }

  @override
  String demoRankShort(int rank) {
    return 'n°$rank du classement de démo';
  }

  @override
  String get competeTitle => 'Compétition';

  @override
  String bonusRecord(int n) {
    return 'Nouveau record perso : +$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return 'Niveau $stage atteint : +$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return 'Succès : $name';
  }

  @override
  String get achClaimInProfile => 'Récupérez le prix dans Profil › Succès';

  @override
  String get achClaim => 'Récupérer';

  @override
  String achClaimAll(int n) {
    return 'Tout récupérer ($n)';
  }

  @override
  String achSummary(int done, int total) {
    return '$done sur $total débloqués';
  }

  @override
  String achToClaim(int n) {
    return '$n à récupérer';
  }

  @override
  String get achGeneral => 'Généraux';

  @override
  String get achSecretName => 'Succès secret';

  @override
  String get achSecretHint => 'Continuez à jouer pour le découvrir';

  @override
  String get achFirst => 'Terminez votre première partie';

  @override
  String achPlays(int n) {
    return 'Terminez $n parties';
  }

  @override
  String achScore(String points) {
    return 'Marquez $points points en une partie';
  }

  @override
  String achScoreEndless(String points) {
    return 'Marquez $points points en une partie de Défi QI';
  }

  @override
  String achDailyTime(String time) {
    return 'Terminez un défi du jour en moins de $time';
  }

  @override
  String achStreak(int n) {
    return 'Réussissez $n niveaux d\'affilée sans perdre';
  }

  @override
  String achDaily(int n) {
    return 'Terminez $n défis du jour';
  }

  @override
  String achStages(int n) {
    return 'Réussissez $n niveaux du parcours';
  }

  @override
  String achStagesAll(int n) {
    return 'Terminez tout le parcours ($n niveaux)';
  }

  @override
  String achPerfect(int n) {
    return 'Obtenez 3 étoiles sans indice dans $n niveaux';
  }

  @override
  String achTotalPlays(int n) {
    return 'Terminez $n parties au total';
  }

  @override
  String achExplorer(int n) {
    return 'Jouez aux $n jeux';
  }

  @override
  String achDailyDays(int n) {
    return 'Faites un défi du jour sur $n jours différents';
  }

  @override
  String get achDailyFull => 'Terminez tous les défis du jour le même jour';

  @override
  String achAvatars(int n) {
    return 'Collectionnez $n icônes de profil';
  }

  @override
  String achClaimed(int n) {
    return 'Récupérez $n succès';
  }

  @override
  String get achSecretOwl => 'Oiseau de nuit : jouez entre minuit et 5 h';

  @override
  String get achSecretFlash =>
      'Éclair : réussissez un niveau à partir du 10 en moins de 5 secondes';

  @override
  String get achSecretLucky =>
      'Chanceux : finissez avec un score qui se termine par 777';

  @override
  String get achSecretPure =>
      'Esprit pur : terminez un défi du jour sans indice, objet ni relance';

  @override
  String get achSecretComeback =>
      'Retour gagnant : finissez une partie après avoir continué';

  @override
  String get achSecretBirthday => 'Anniversaire : jouez un an après vos débuts';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Argent';

  @override
  String get tierGold => 'Or';

  @override
  String get tierDiamond => 'Diamant';

  @override
  String get rewardAvatar => 'Icône exclusive';

  @override
  String rewardTitle(String title) {
    return 'Titre : $title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$n× $item';
  }

  @override
  String get rewardGot => 'Prix reçu !';

  @override
  String titleMaster(String game) {
    return 'Maître de $game';
  }

  @override
  String get titleExplorer => 'Explorateur';

  @override
  String get titleMarathon => 'Marathonien';

  @override
  String get titleDailyHero => 'Héros du jour';

  @override
  String get titleSpeedster => 'Bolide';

  @override
  String get titlePerfectionist => 'Perfectionniste';

  @override
  String get titleUnstoppable => 'Inarrêtable';

  @override
  String get titleCollector => 'Collectionneur';

  @override
  String get titleLegend => 'Légende';

  @override
  String get titleNightOwl => 'Oiseau de nuit';

  @override
  String get titleLightning => 'Éclair';

  @override
  String get titleChoose => 'Titre';

  @override
  String get titleNone => 'Sans titre';

  @override
  String get titlesEmpty => 'Débloquez des titres avec les succès.';

  @override
  String get avatarChoose => 'Icône de profil';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$n sur $total icônes';
  }

  @override
  String get avatarByAchievement => 'Débloqué par un succès';

  @override
  String get avatarUse => 'Utiliser';

  @override
  String get avatarInUse => 'Utilisée';

  @override
  String get avatarFilterAll => 'Toutes';

  @override
  String get avatarGroupAnimals => 'Animaux';

  @override
  String get avatarGroupCharacters => 'Personnages';

  @override
  String get avatarGroupObjects => 'Objets';

  @override
  String get avatarGroupFood => 'Nourriture';

  @override
  String get avatarGroupNature => 'Nature';

  @override
  String get avatarGroupSports => 'Sports';

  @override
  String get avatarGroupSymbols => 'Symboles';

  @override
  String get avatarGroupDrawings => 'Dessins';

  @override
  String get shopAvatars => 'Icônes de profil';

  @override
  String shopAvatarsDesc(int n) {
    return '$n icônes : animaux, personnages, dessins et plus';
  }

  @override
  String shopAdLimit(int n) {
    return 'Pubs récompensées : encore $n aujourd\'hui';
  }

  @override
  String get shopAdLimitReached =>
      'Vous avez vu toutes les pubs récompensées du jour. Revenez demain !';

  @override
  String get backupIntro =>
      'Ta progression est enregistrée sur cet appareil et dans la sauvegarde automatique de Google, si elle est activée. Pour réinstaller ou changer de téléphone en toute sécurité, exporte un fichier et garde-le dans Drive, par e-mail ou ailleurs.';

  @override
  String get backupExport => 'Exporter la progression';

  @override
  String get backupExportSub =>
      'Fichier avec succès, diamants, icônes, records, niveaux et réglages';

  @override
  String get backupImport => 'Importer la progression';

  @override
  String get backupImportSub =>
      'Remplace la progression de cet appareil par celle du fichier';

  @override
  String get backupImportConfirmTitle => 'Importer la progression ?';

  @override
  String get backupImportConfirm =>
      'La progression actuelle de cet appareil sera remplacée par celle du fichier. Si tu changes d\'avis, tu peux annuler sur cet écran.';

  @override
  String get backupImportAction => 'Importer';

  @override
  String get backupUndo => 'Annuler le dernier import';

  @override
  String get backupUndoSub => 'Revient à la progression d\'avant l\'import';

  @override
  String get backupExported => 'Fichier enregistré';

  @override
  String get backupImported => 'Progression restaurée';

  @override
  String get backupUndone => 'Import annulé';

  @override
  String get backupInvalid => 'Fichier invalide ou endommagé';

  @override
  String get backupNewer =>
      'Ce fichier vient d\'une version plus récente de l\'app. Mets l\'app à jour et réessaie.';

  @override
  String get backupError => 'Impossible d\'accéder au fichier';

  @override
  String get backupCopyTitle => 'Code de ta progression';

  @override
  String get backupCopyText =>
      'Copie ce code et garde-le en lieu sûr (e-mail, notes, Drive).';

  @override
  String get backupCopy => 'Copier';

  @override
  String get backupCopied => 'Copié';

  @override
  String get backupPasteTitle => 'Colle le code de progression';

  @override
  String get backupOnlineNote =>
      'Le transfert entre téléphones qui désactive l\'ancien appareil arrivera avec le compte en ligne. D\'ici là, le fichier sert à restaurer ta propre progression.';

  @override
  String get itemUpgrade => 'Évoluer';

  @override
  String get itemUpgradeDesc =>
      'Choisissez une tuile : elle monte d’un niveau.';

  @override
  String get itemLine => 'Éclair';

  @override
  String get itemLineDesc =>
      'Choisissez une case : vide sa ligne et sa colonne.';

  @override
  String get itemReshuffle => 'Mélanger';

  @override
  String get itemReshuffleDesc => 'Déplace les tuiles du plateau au hasard.';

  @override
  String aimPrompt(String item) {
    return 'Touchez où utiliser : $item';
  }

  @override
  String get aimConfirm => 'Utiliser';

  @override
  String get aimNothingHere => 'Rien à toucher ici. Touchez ailleurs.';

  @override
  String dailyGoalTile(String target, int moves) {
    return 'Objectif : faire la tuile $target en $moves coups max';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return 'Objectif : effacer $target lignes en $moves pièces max';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now sur $target · $left coups restants';
  }

  @override
  String get dailyGoalDone => 'Objectif atteint !';

  @override
  String get dailyGoalMissed => 'Objectif manqué';

  @override
  String dailyGoalScoreDone(int left) {
    return '1000 pts pour l’objectif + bonus pour $left coups restants';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return 'Vous avez fait $percent % du chemin';
  }

  @override
  String get dailyGoalNoItems =>
      'Pas d’objets ni de relance dans le défi du jour : même règles pour tous.';

  @override
  String get dailyGiveUpConfirm =>
      'Recommencer termine cet essai, qui compte comme votre résultat du jour. Les suivants seront de l’entraînement.';

  @override
  String get somaHintOver =>
      'Des totaux dépassent la cible (en rouge). Corrigez-les avant de demander un indice.';

  @override
  String get somaHintRevealed =>
      'L’indice a corrigé une case (contour bleu). Elle reste verrouillée.';

  @override
  String get sobeRuleIma => 'Aimant';

  @override
  String get sobeRuleDobroDesc =>
      'Deux blocs égaux qui se touchent fusionnent et doublent : 2+2=4';

  @override
  String get sobeRuleTrioDesc =>
      'Seuls trois blocs égaux reliés ou plus fusionnent : 3,3,3 → 9';

  @override
  String get sobeRuleImaDesc =>
      'Comme Double, mais parfois un aimant arrive : il copie le bloc qu\'il touche et attire les blocs égaux de la même ligne et colonne';

  @override
  String get calendarTooltip => 'Calendrier et défis';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String get calendarTabPresence => 'Présence';

  @override
  String get calendarTabChallenges => 'Défis';

  @override
  String get checkInButton => 'Valider ma présence du jour';

  @override
  String get checkInDone => 'Présence du jour validée ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return 'Chaque jour : $diamonds 💎 et $xp XP';
  }

  @override
  String get claimChecking => 'Vérification de la date…';

  @override
  String get claimOffline =>
      'Pas d\'internet. Connectez-vous pour confirmer la date et recevoir le prix.';

  @override
  String get claimWrongDate =>
      'La date de l\'appareil ne correspond pas à celle d\'internet. Activez la date et l\'heure automatiques.';

  @override
  String presenceStreak(int n) {
    return 'Série : $n jours';
  }

  @override
  String newDayAt(String time) {
    return 'Nouveau jour à $time (pareil pour tous)';
  }

  @override
  String get weekTitle => 'Cette semaine';

  @override
  String get weekChestHint =>
      'Une présence les 7 jours (lun. à dim.) ouvre le coffre de la semaine.';

  @override
  String get monthChestHint =>
      'Une présence tous les jours du mois ouvre le grand coffre.';

  @override
  String get chestReady => 'Coffre prêt ! Touchez pour ouvrir';

  @override
  String get chestOpened => 'Coffre ouvert ✓';

  @override
  String get chestMissed => 'Un jour manqué : ce coffre reste fermé.';

  @override
  String get prizeTitle => 'Vous avez gagné';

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
  String get challengesDaily => 'Défis du jour';

  @override
  String get challengesMonthly => 'Défis du mois';

  @override
  String get challengesDailyNote =>
      'Les mêmes pour tous. Chacun donne des objets.';

  @override
  String dailyTrioBonus(int diamonds) {
    return 'Terminez les 3 : +$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return 'Terminez les 4 : +$diamonds 💎 et des objets';
  }

  @override
  String get claimButton => 'Récupérer';

  @override
  String chStages(int n) {
    return 'Gagnez $n niveaux du parcours';
  }

  @override
  String chStagesIn(int n, String game) {
    return 'Gagnez $n niveaux dans $game';
  }

  @override
  String chStars3(int n) {
    return 'Gagnez $n niveaux avec 3 étoiles';
  }

  @override
  String chPure(int n) {
    return 'Gagnez $n niveaux sans indice ni objet';
  }

  @override
  String chDailies(int n) {
    return 'Terminez le défi quotidien de $n jeux';
  }

  @override
  String chEndless(int n, String mode) {
    return 'Terminez $n parties en mode $mode';
  }

  @override
  String chScore(int n) {
    return 'Jouez $n parties de jeux à points';
  }

  @override
  String chGames(int n) {
    return 'Jouez à $n jeux différents';
  }

  @override
  String chXp(int n) {
    return 'Gagnez $n XP en jouant';
  }

  @override
  String chTrios(int n) {
    return 'Terminez les 3 défis du jour pendant $n jours';
  }

  @override
  String chAchievements(int n) {
    return 'Récupérez $n succès';
  }

  @override
  String chLogins(int n) {
    return 'Validez votre présence $n jours';
  }

  @override
  String levelLabel(int n) {
    return 'Niveau $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => 'Niveau maximum';

  @override
  String levelUp(int n) {
    return 'Niveau $n atteint !';
  }

  @override
  String rankUp(String name, int diamonds) {
    return 'Nouveau grade : $name (+$diamonds 💎)';
  }

  @override
  String get ranksTitle => 'Grades';

  @override
  String nextRankAt(String name, int n) {
    return 'Suivant : $name au niveau $n';
  }

  @override
  String rankPrize(int n) {
    return 'Prix : $n 💎';
  }

  @override
  String get xpHowTitle => 'Comment gagner de l\'XP';

  @override
  String get xpHowStages =>
      'Nouveau niveau : 10 à 40 XP (plus c\'est dur, plus ça rapporte ; +15 % par étoile en plus)';

  @override
  String get xpHowDaily =>
      'Défi quotidien de chaque jeu : 40 XP (+10 sans aide)';

  @override
  String get xpHowPlays =>
      'Défi QI et jeux à points : 5 à 50 XP selon le score';

  @override
  String get xpHowAchievements => 'Succès : 40 à 600 XP';

  @override
  String get xpHowCalendar => 'Présence, coffres et défis : 10 à 500 XP';

  @override
  String dailyDoubleAd(int n) {
    return 'Doubler avec une pub (+$n 💎)';
  }

  @override
  String get dailyDoubled => 'Prix doublé ✓';
}
