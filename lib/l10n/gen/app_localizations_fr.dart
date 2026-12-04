// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Jogo Cell';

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
  String get homeDailySubtitle =>
      'Le même défi pour tout le monde aujourd\'hui';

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
  String get gamePinosName => 'Goupilles';

  @override
  String get gamePinosTagline =>
      'Retirez les goupilles et libérez les planches';

  @override
  String get gamePilhaName => 'Pile';

  @override
  String get gamePilhaTagline =>
      'Associez les paires libres, couche par couche';

  @override
  String get gameSomaName => 'Somme';

  @override
  String get gameSomaTagline =>
      'Remplissez la grille pour que chaque total soit juste';

  @override
  String get modeCampaign => 'Campagne';

  @override
  String get modeEndless => 'Infini';

  @override
  String get modeDaily => 'Quotidien';

  @override
  String get modeCampaignDesc =>
      '250 niveaux sur un seul parcours, de plus en plus difficiles';

  @override
  String get modeEndlessDesc =>
      'Des défis sans fin, de plus en plus difficiles à chaque réussite';

  @override
  String get modeDailyDesc => 'Un défi par jour, le même pour tous';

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
  String get statBestEndless => 'Meilleur score en infini';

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
  String get settingsBackupSoon =>
      'L\'export et l\'import arrivent à une prochaine étape.';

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
      'Touchez un bloc pour le faire glisser dans le sens de sa flèche. Il ne sort que si le chemin jusqu\'au bord est libre. Les blocs violets tournent à chaque sortie d\'un bloc.';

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
      'Touchez une goupille pour la retirer. Celles sous une planche doivent attendre. Sans goupilles, la planche tombe. Trois goupilles de même couleur dans le plateau disparaissent ; si le plateau est plein, vous perdez.';

  @override
  String get pinosPinsLeft => 'Goupilles';

  @override
  String get pinosTrayFull => 'Plateau plein !';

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
}
