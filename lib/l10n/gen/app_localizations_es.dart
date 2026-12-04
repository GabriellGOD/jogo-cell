// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Jogo Cell';

  @override
  String get navHome => 'Inicio';

  @override
  String get navGames => 'Juegos';

  @override
  String get navRankings => 'Clasificaciones';

  @override
  String get navProfile => 'Perfil';

  @override
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeWelcome => 'Te damos la bienvenida';

  @override
  String get homeDailyTitle => 'Desafío diario';

  @override
  String get homeDailySubtitle => 'El mismo desafío para todos hoy';

  @override
  String get homeAllGames => 'Todos los juegos';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get play => 'Jugar';

  @override
  String get gameTramaName => 'Trama';

  @override
  String get gameTramaTagline =>
      'Une los puntos iguales y llena todo el tablero';

  @override
  String get gameSaidaName => 'Salida';

  @override
  String get gameSaidaTagline =>
      'Desliza cada bloque hacia fuera según su flecha';

  @override
  String get gamePinosName => 'Pernos';

  @override
  String get gamePinosTagline => 'Quita los pernos y libera las tablas';

  @override
  String get gamePilhaName => 'Pila';

  @override
  String get gamePilhaTagline => 'Junta parejas libres, capa por capa';

  @override
  String get gameSomaName => 'Suma';

  @override
  String get gameSomaTagline =>
      'Llena la cuadrícula para que cuadren todos los totales';

  @override
  String get modeCampaign => 'Campaña';

  @override
  String get modeEndless => 'Infinito';

  @override
  String get modeDaily => 'Diario';

  @override
  String get modeCampaignDesc =>
      '250 niveles en un solo camino, cada vez más difíciles';

  @override
  String get modeEndlessDesc =>
      'Desafíos sin fin que se vuelven más difíciles con cada acierto';

  @override
  String get modeDailyDesc => 'Un desafío al día, igual para todos';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyMedium => 'Medio';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get difficultyExtreme => 'Extremo';

  @override
  String get difficultyCompetitive => 'Competitivo';

  @override
  String get levelSelectTitle => 'Niveles';

  @override
  String get levelLocked => 'Bloqueado';

  @override
  String get gameInDevelopment =>
      'Este juego todavía está en construcción. Llega en la próxima etapa.';

  @override
  String get rankingsTitle => 'Clasificaciones';

  @override
  String get rankingsOfflineBanner =>
      'Las clasificaciones en línea aún no están disponibles. Estos son tus mejores resultados en este dispositivo.';

  @override
  String get rankingsEmpty =>
      'Aún no hay resultados. Juega una partida para ver tus puntuaciones aquí.';

  @override
  String get periodDaily => 'Hoy';

  @override
  String get periodWeekly => 'Esta semana';

  @override
  String get periodMonthly => 'Este mes';

  @override
  String get periodAllTime => 'Histórico';

  @override
  String get rankingsAllGames => 'Todos los juegos';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString movimientos',
      one: '1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String pointsCount(int points) {
    return '$points pts';
  }

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profilePlayerId => 'ID de jugador';

  @override
  String get profileNicknameLocalNote =>
      'Reservado en este dispositivo. Se confirmará a nivel mundial cuando lleguen las funciones en línea.';

  @override
  String get statGamesPlayed => 'Partidas jugadas';

  @override
  String get statLevelsCompleted => 'Niveles completados';

  @override
  String get statPlayTime => 'Tiempo de juego';

  @override
  String get statBestEndless => 'Mejor puntuación en infinito';

  @override
  String get statDailyStreak => 'Racha diaria';

  @override
  String get achievementsTitle => 'Logros';

  @override
  String get achievementsEmpty => 'Los logros llegan con el primer juego.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del dispositivo';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Automático';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsSound => 'Sonido';

  @override
  String get settingsHaptics => 'Vibración';

  @override
  String get settingsBackup => 'Copia de seguridad y transferencia';

  @override
  String get settingsBackupSoon =>
      'Exportar e importar llegarán en una próxima etapa.';

  @override
  String get settingsPrivacy => 'Privacidad';

  @override
  String get settingsPrivacyText =>
      'No recopilamos correo, teléfono ni nombre. Tu progreso se queda en este dispositivo.';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get nicknameTitle => 'Elige tu apodo';

  @override
  String get nicknameSubtitle =>
      'Así te verán los demás jugadores. Sin correo ni contraseña.';

  @override
  String get nicknameHint => 'Apodo';

  @override
  String get nicknameRules => 'De 3 a 16 letras, números, _ o .';

  @override
  String get nicknameConfirm => 'Empezar a jugar';

  @override
  String get nicknameAvailable => 'Disponible';

  @override
  String get nicknameErrorTooShort => 'Demasiado corto';

  @override
  String get nicknameErrorTooLong => 'Demasiado largo';

  @override
  String get nicknameErrorInvalidChars => 'Usa solo letras, números, _ y .';

  @override
  String get nicknameErrorMixedScripts =>
      'No mezcles alfabetos en un mismo nombre';

  @override
  String get nicknameErrorReserved => 'Este nombre está reservado';

  @override
  String get nicknameErrorOffensive => 'Este nombre no está permitido';

  @override
  String get nicknameErrorTaken => 'Ya está en uso';

  @override
  String get nicknameChange => 'Cambiar apodo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get tramaMoves => 'Movimientos';

  @override
  String get tramaFilled => 'Relleno';

  @override
  String get tramaPairs => 'Parejas';

  @override
  String get tramaTime => 'Tiempo';

  @override
  String get undo => 'Deshacer';

  @override
  String get restart => 'Reiniciar';

  @override
  String get levelComplete => '¡Nivel completado!';

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String get back => 'Volver';

  @override
  String get scoreLabel => 'Puntuación';

  @override
  String levelTitle(int level) {
    return 'Nivel $level';
  }

  @override
  String get endlessRunOver => '¡Se acabó el tiempo!';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString desafíos resueltos',
      one: '1 desafío resuelto',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => 'Combo';

  @override
  String get dailyPracticeNote =>
      'Ya jugaste el desafío de hoy. Esta ronda es de práctica y no cambia tu resultado.';

  @override
  String get copyResult => 'Copiar resultado';

  @override
  String get copied => 'Copiado';

  @override
  String dailyShareText(
    String game,
    String difficulty,
    int score,
    int moves,
    String time,
  ) {
    return '$game diario · $difficulty: $score pts, $moves movimientos, $time';
  }

  @override
  String get playAgain => 'Jugar otra vez';

  @override
  String seedLabel(String seed) {
    return 'Semilla $seed';
  }

  @override
  String get tramaHowTo =>
      'Une cada pareja de puntos iguales. Los caminos no pueden cruzarse y hay que llenar todas las casillas.';

  @override
  String starsLabel(int count) {
    return '$count de 3 estrellas';
  }

  @override
  String get outOfLives => 'Te quedaste sin vidas';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get livesLabel => 'Vidas';

  @override
  String get saidaHowTo =>
      'Toca un bloque para que se deslice según su flecha. Solo sale si el camino hasta el borde está libre. Los bloques morados giran cada vez que sale un bloque.';

  @override
  String get saidaBlocksLeft => 'Bloques';

  @override
  String get mistakesLabel => 'Errores';

  @override
  String continueStage(int stage) {
    return 'Continuar · Nivel $stage';
  }

  @override
  String trailProgress(int done, int total) {
    return '$done de $total niveles completados';
  }

  @override
  String get allLevels => 'Todos los niveles';

  @override
  String get pinosHowTo =>
      'Toca un perno para sacarlo. Los pernos bajo una tabla tienen que esperar. Sin pernos, la tabla cae. Tres pernos del mismo color en la bandeja desaparecen; si la bandeja se llena, pierdes.';

  @override
  String get pinosPinsLeft => 'Pernos';

  @override
  String get pinosTrayFull => '¡Bandeja llena!';

  @override
  String get pilhaHowTo =>
      'Toca dos fichas libres con el mismo símbolo para quitarlas. Una ficha está libre si no tiene nada encima y su lado izquierdo o derecho está vacío. Las fichas atenuadas siguen bloqueadas.';

  @override
  String get pilhaTilesLeft => 'Fichas';

  @override
  String get pilhaStuck => '¡No quedan parejas libres!';

  @override
  String get somaHowTo =>
      'Toca las casillas para pintarlas. En cada fila y columna, los números pintados deben sumar el total del extremo. Vale cualquier combinación que cuadre todos los totales.';

  @override
  String get somaLines => 'Totales';
}
