// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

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
  String get gamePinosName => 'Tornillos';

  @override
  String get gamePinosTagline => 'Quita los tornillos y suelta las tablas';

  @override
  String get gamePilhaName => 'Mahjong Pila';

  @override
  String get gamePilhaTagline =>
      'Mahjong de parejas: libera la mesa capa por capa';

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
  String get modeDailyDesc => 'Un desafío masivo al día, igual para todos';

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
  String get settingsBackupSoon => 'Exporta e importa tu progreso';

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
      'Toca un bloque para que se deslice en la dirección de la flecha. Solo sale si el camino hasta el borde está libre. Los bloques azules tienen otro debajo; los morados giran cada vez que sale un bloque.';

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
      'Toca un tornillo para sacarlo. Los tornillos bajo una tabla tienen que esperar. Sin tornillos, la tabla cae. Tres tornillos del mismo color en la caja desaparecen; si la caja se llena, pierdes.';

  @override
  String get pinosPinsLeft => 'Tornillos';

  @override
  String get pinosTrayFull => '¡Caja llena!';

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

  @override
  String get gameQuadraName => 'Cuadra';

  @override
  String get gameQuadraTagline =>
      'Cada símbolo una vez por fila, columna y bloque';

  @override
  String get gameFundeName => 'Fusión';

  @override
  String get gameFundeTagline =>
      'Desliza y une números con cuatro reglas distintas';

  @override
  String get gameEncaixeName => 'Encaje';

  @override
  String get gameEncaixeTagline => 'Encaja piezas y completa filas y columnas';

  @override
  String get fundeRuleDobro => 'Doble';

  @override
  String get fundeRuleTrio => 'Trío';

  @override
  String get fundeRuleFibo => 'Fibo';

  @override
  String get fundeRuleMuralha => 'Muralla';

  @override
  String get fundeRuleDobroDesc =>
      'Dos fichas iguales se duplican: 1+1=2, 2+2=4…';

  @override
  String get fundeRuleTrioDesc =>
      'Solo se unen tres iguales en línea: 1,1,1 → 3; 3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc =>
      'Vecinos en la secuencia 1, 1, 2, 3, 5, 8… se suman';

  @override
  String get fundeRuleMuralhaDesc =>
      'Como Doble, pero con piedras fijas que bloquean el paso';

  @override
  String get fundeHowTo =>
      'Desliza para mover todas las fichas. Las que encajan con la regla elegida se unen y dan puntos. Aparecen fichas nuevas en cada jugada; el juego termina cuando nada se mueve.';

  @override
  String get fundeBestTile => 'Mayor ficha';

  @override
  String get encaixeHowTo =>
      'Arrastra las piezas a la cuadrícula. Filas y columnas completas desaparecen y dan puntos; varias a la vez valen mucho más. Toca una pieza para girarla (gasta un giro; limpiar dos líneas a la vez da otro). Termina cuando ninguna pieza cabe.';

  @override
  String get encaixeLines => 'Líneas';

  @override
  String get encaixeTurns => 'Giros';

  @override
  String get quadraHowTo =>
      'Toca una casilla vacía y elige un símbolo. Cada fila, columna y bloque debe tener cada símbolo una sola vez. Los aciertos seguidos suben el combo; un error cuesta puntos y reinicia el combo. Usa las notas para marcar opciones.';

  @override
  String get quadraNotes => 'Notas';

  @override
  String get quadraErase => 'Borrar notas';

  @override
  String get sizeMassive => 'Masivo';

  @override
  String get boardSizeLabel => 'Tamaño del tablero';

  @override
  String get ruleLabel => 'Regla';

  @override
  String get bestLabel => 'Récord';

  @override
  String get newRecord => '¡Nuevo récord!';

  @override
  String get gameOverTitle => 'Fin del juego';

  @override
  String get boardCleared => '¡Cuadrícula completa!';

  @override
  String get newGame => 'Nuevo juego';

  @override
  String get newGameConfirm =>
      '¿Empezar otro juego? Esta partida no se guardará.';

  @override
  String get generatingBoard => 'Preparando el tablero…';

  @override
  String get howToPlay => 'Cómo jugar';

  @override
  String get scoreModeTitle => 'Partida libre';

  @override
  String get scoreModeDesc =>
      'Sin niveles: juega hasta quedarte sin jugadas y supera tu récord. Cada tamaño tiene su récord.';

  @override
  String get adTestTitle => 'Anuncio de prueba';

  @override
  String get adTestBody =>
      'Aquí aparecerá un anuncio real cuando se publique la app.';

  @override
  String get adCollect => 'Recibir';

  @override
  String get storeTestTitle => 'Compra de prueba';

  @override
  String storeTestBody(int count) {
    return 'La tienda aún no está conectada. No se cobra nada: recibes $count diamantes de prueba.';
  }

  @override
  String get storeTestConfirm => 'Recibir';

  @override
  String get storeTestBanner =>
      'Tienda y anuncios en modo de prueba: no se cobra nada. Los pagos reales llegan con la publicación.';

  @override
  String get itemNoEffect => 'Este objeto no tiene efecto ahora';

  @override
  String get gameSettings => 'Ajustes de la partida';

  @override
  String get itemReveal => 'Revelar';

  @override
  String get itemRevealDesc =>
      'Rellena la casilla elegida con la respuesta correcta.';

  @override
  String get itemUndo => 'Deshacer';

  @override
  String get itemUndoDesc => 'Deshace la última jugada.';

  @override
  String get itemHammer => 'Martillo';

  @override
  String get itemHammerDesc => 'Rompe las tres fichas más pequeñas.';

  @override
  String get itemShuffle => 'Nueva mano';

  @override
  String get itemShuffleDesc => 'Cambia las tres piezas de la mano.';

  @override
  String get itemBomb => 'Bomba';

  @override
  String get itemBombDesc => 'Limpia la zona más llena del tablero.';

  @override
  String get shopTitle => 'Tienda';

  @override
  String get shopDiamonds => 'Diamantes';

  @override
  String get shopItems => 'Objetos especiales';

  @override
  String shopWatchAd(int count) {
    return 'Ver anuncio: +$count diamantes';
  }

  @override
  String diamondsCount(int count) {
    return '$count diamantes';
  }

  @override
  String get getWithAd => 'Conseguir con anuncio';

  @override
  String buyForDiamonds(int cost, int have) {
    return 'Usar $cost diamantes (tienes $have)';
  }

  @override
  String get reviveQuestion => '¿Quieres seguir donde lo dejaste?';

  @override
  String get reviveWithAd => 'Seguir con un anuncio';

  @override
  String get reviveNo => 'Terminar';

  @override
  String get sessionResumed => 'Partida retomada donde la dejaste';

  @override
  String get gotIt => '¡Entendido, a jugar!';

  @override
  String dailyReward(int n) {
    return 'Premio del día: +$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '¡$days días seguidos! Mañana vale más.';
  }

  @override
  String dailyRewardHint(int n) {
    return 'Complétalo y gana $n 💎';
  }

  @override
  String get dailyRewardDone => 'Premio de hoy ya ganado ✓';

  @override
  String get gameDesmontaName => 'Desarma';

  @override
  String get gameDesmontaTagline =>
      'Saca los cubitos por su flecha hasta que el bloque desaparezca';

  @override
  String get desmontaHowTo =>
      'Arrastra el dedo para girar el bloque. Toca un cubito: sale por su flecha si no hay nada delante. Ojo: se cuentan las jugadas y el tiempo.';

  @override
  String get desmontaLeft => 'Cubitos';

  @override
  String get movesLeftLabel => 'Jugadas';

  @override
  String get outOfTime => 'Se acabó el tiempo';

  @override
  String get outOfMoves => 'Sin jugadas';

  @override
  String get invertRotation => 'Invertir el giro';

  @override
  String get resetView => 'Volver a la posición inicial';

  @override
  String get itemPick => 'Pinza';

  @override
  String get itemPickDesc =>
      'Toca una pieza para sacarla, aunque esté bloqueada.';

  @override
  String get itemMix => 'Mezclar';

  @override
  String get itemMixDesc =>
      'Cambia las flechas de las piezas que quedan, siempre con salida.';

  @override
  String get pickPrompt => 'Toca la pieza que quieres sacar';

  @override
  String get appSubtitle => 'Desafíos mentales';

  @override
  String get hintButton => 'Pista';

  @override
  String get hintFree => 'gratis';

  @override
  String get hintAdShort => 'anuncio';

  @override
  String get hintTitle => '¿Usar una pista?';

  @override
  String get hintDesc =>
      'La pista muestra una jugada correcta o marca lo que está mal. Cada pista quita una estrella.';

  @override
  String get hintDailyNote =>
      'Desafío diario: 1ª pista gratis, 2ª con anuncio.';

  @override
  String get hintWatchAd => 'Ver anuncio y usar la pista';

  @override
  String get hintFreeUsed => 'Pista gratis del desafío diario';

  @override
  String hintWrongMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count casillas en rojo están mal',
      one: '1 casilla en rojo está mal',
    );
    return '$_temp0';
  }

  @override
  String get hintAllRight =>
      'Nada mal hasta ahora. La mano muestra el siguiente paso.';

  @override
  String hintsUsedNote(int count) {
    return 'Pistas usadas: $count (−$count ⭐)';
  }

  @override
  String get zoomReset => 'Tamaño normal';

  @override
  String get gameSobeName => 'Sube';

  @override
  String get gameSobeTagline =>
      'Lanza bloques hacia arriba y junta los iguales';

  @override
  String get sobeHowTo =>
      'Toca una columna para lanzar el siguiente bloque: sube hasta tocar el último de esa columna. Bloques iguales que se tocan (arriba o al lado) se juntan y se duplican, y pueden encadenarse. Termina cuando el siguiente bloque no cabe en ninguna columna.';

  @override
  String get modeDailyHardDesc => 'Un desafío difícil al día, igual para todos';

  @override
  String get backupIntro =>
      'Tu progreso se guarda en este dispositivo y en la copia automática de Google, si está activada. Para reinstalar o cambiar de móvil con seguridad, exporta un archivo y guárdalo en Drive, en el correo o donde prefieras.';

  @override
  String get backupExport => 'Exportar progreso';

  @override
  String get backupExportSub =>
      'Archivo con logros, diamantes, iconos, récords, niveles y ajustes';

  @override
  String get backupImport => 'Importar progreso';

  @override
  String get backupImportSub =>
      'Reemplaza el progreso de este dispositivo por el del archivo';

  @override
  String get backupImportConfirmTitle => '¿Importar progreso?';

  @override
  String get backupImportConfirm =>
      'El progreso actual de este dispositivo será reemplazado por el del archivo. Si cambias de idea, puedes deshacerlo en esta pantalla.';

  @override
  String get backupImportAction => 'Importar';

  @override
  String get backupUndo => 'Deshacer última importación';

  @override
  String get backupUndoSub => 'Vuelve al progreso de antes de importar';

  @override
  String get backupExported => 'Archivo guardado';

  @override
  String get backupImported => 'Progreso restaurado';

  @override
  String get backupUndone => 'Importación deshecha';

  @override
  String get backupInvalid => 'Archivo inválido o dañado';

  @override
  String get backupNewer =>
      'Este archivo es de una versión más nueva de la app. Actualiza la app e inténtalo de nuevo.';

  @override
  String get backupError => 'No se pudo acceder al archivo';

  @override
  String get backupCopyTitle => 'Código de tu progreso';

  @override
  String get backupCopyText =>
      'Copia este código y guárdalo en un lugar seguro (correo, notas, Drive).';

  @override
  String get backupCopy => 'Copiar';

  @override
  String get backupCopied => 'Copiado';

  @override
  String get backupPasteTitle => 'Pega el código del progreso';

  @override
  String get backupOnlineNote =>
      'La transferencia entre móviles que desactiva el dispositivo antiguo llegará con la cuenta online. Hasta entonces, el archivo sirve para restaurar tu propio progreso.';
}
