// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Jogo Cell';

  @override
  String get navHome => 'Início';

  @override
  String get navGames => 'Jogos';

  @override
  String get navRankings => 'Rankings';

  @override
  String get navProfile => 'Perfil';

  @override
  String homeGreeting(String name) {
    return 'Olá, $name';
  }

  @override
  String get homeWelcome => 'Boas-vindas';

  @override
  String get homeDailyTitle => 'Desafio diário';

  @override
  String get homeDailySubtitle => 'O mesmo desafio para todos hoje';

  @override
  String get homeAllGames => 'Todos os jogos';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get play => 'Jogar';

  @override
  String get gameTramaName => 'Trama';

  @override
  String get gameTramaTagline =>
      'Ligue os pontos iguais e preencha o tabuleiro inteiro';

  @override
  String get gameSaidaName => 'Saída';

  @override
  String get gameSaidaTagline =>
      'Deslize cada bloco para fora na direção da seta';

  @override
  String get gamePinosName => 'Pinos';

  @override
  String get gamePinosTagline => 'Tire os pinos e solte as pranchas';

  @override
  String get gamePilhaName => 'Pilha';

  @override
  String get gamePilhaTagline => 'Junte pares livres, camada por camada';

  @override
  String get gameSomaName => 'Soma';

  @override
  String get gameSomaTagline => 'Preencha a grade para todos os totais baterem';

  @override
  String get modeCampaign => 'Campanha';

  @override
  String get modeEndless => 'Infinito';

  @override
  String get modeDaily => 'Diário';

  @override
  String get modeCampaignDesc =>
      '250 fases em uma trilha só, cada vez mais difíceis';

  @override
  String get modeEndlessDesc =>
      'Desafios sem fim que ficam mais difíceis a cada acerto';

  @override
  String get modeDailyDesc => 'Um desafio por dia, igual para todos';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyMedium => 'Médio';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get difficultyExtreme => 'Extremo';

  @override
  String get difficultyCompetitive => 'Competitivo';

  @override
  String get levelSelectTitle => 'Fases';

  @override
  String get levelLocked => 'Bloqueada';

  @override
  String get gameInDevelopment =>
      'Este jogo ainda está sendo construído. Ele chega na próxima etapa.';

  @override
  String get rankingsTitle => 'Rankings';

  @override
  String get rankingsOfflineBanner =>
      'Os rankings online ainda não estão disponíveis. Aqui estão seus melhores resultados neste aparelho.';

  @override
  String get rankingsEmpty =>
      'Nenhum resultado ainda. Jogue uma partida para ver suas pontuações aqui.';

  @override
  String get periodDaily => 'Hoje';

  @override
  String get periodWeekly => 'Esta semana';

  @override
  String get periodMonthly => 'Este mês';

  @override
  String get periodAllTime => 'Geral';

  @override
  String get rankingsAllGames => 'Todos os jogos';

  @override
  String movesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jogadas',
      one: '1 jogada',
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
  String get profilePlayerId => 'ID do jogador';

  @override
  String get profileNicknameLocalNote =>
      'Reservado neste aparelho. Será confirmado mundialmente quando as funções online chegarem.';

  @override
  String get statGamesPlayed => 'Partidas jogadas';

  @override
  String get statLevelsCompleted => 'Fases concluídas';

  @override
  String get statPlayTime => 'Tempo de jogo';

  @override
  String get statBestEndless => 'Melhor pontuação no infinito';

  @override
  String get statDailyStreak => 'Sequência diária';

  @override
  String get achievementsTitle => 'Conquistas';

  @override
  String get achievementsEmpty => 'As conquistas chegam com o primeiro jogo.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma do aparelho';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Automático';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsSound => 'Som';

  @override
  String get settingsHaptics => 'Vibração';

  @override
  String get settingsBackup => 'Backup e transferência';

  @override
  String get settingsBackupSoon =>
      'Exportar e importar chegam numa próxima etapa.';

  @override
  String get settingsPrivacy => 'Privacidade';

  @override
  String get settingsPrivacyText =>
      'Não coletamos e-mail, telefone nem nome. Seu progresso fica neste aparelho.';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String settingsVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get nicknameTitle => 'Escolha seu nickname';

  @override
  String get nicknameSubtitle =>
      'É assim que os outros jogadores vão ver você. Sem e-mail nem senha.';

  @override
  String get nicknameHint => 'Nickname';

  @override
  String get nicknameRules => '3 a 16 letras, números, _ ou .';

  @override
  String get nicknameConfirm => 'Começar a jogar';

  @override
  String get nicknameAvailable => 'Disponível';

  @override
  String get nicknameErrorTooShort => 'Curto demais';

  @override
  String get nicknameErrorTooLong => 'Longo demais';

  @override
  String get nicknameErrorInvalidChars => 'Use só letras, números, _ e .';

  @override
  String get nicknameErrorMixedScripts => 'Não misture alfabetos no mesmo nome';

  @override
  String get nicknameErrorReserved => 'Este nome é reservado';

  @override
  String get nicknameErrorOffensive => 'Este nome não é permitido';

  @override
  String get nicknameErrorTaken => 'Já está em uso';

  @override
  String get nicknameChange => 'Trocar nickname';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get tramaMoves => 'Jogadas';

  @override
  String get tramaFilled => 'Preenchido';

  @override
  String get tramaPairs => 'Pares';

  @override
  String get tramaTime => 'Tempo';

  @override
  String get undo => 'Desfazer';

  @override
  String get restart => 'Recomeçar';

  @override
  String get levelComplete => 'Fase concluída!';

  @override
  String get nextLevel => 'Próxima fase';

  @override
  String get back => 'Voltar';

  @override
  String get scoreLabel => 'Pontuação';

  @override
  String levelTitle(int level) {
    return 'Fase $level';
  }

  @override
  String get endlessRunOver => 'Acabou o tempo!';

  @override
  String endlessSolved(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString desafios resolvidos',
      one: '1 desafio resolvido',
    );
    return '$_temp0';
  }

  @override
  String get comboLabel => 'Combo';

  @override
  String get dailyPracticeNote =>
      'Você já jogou o desafio de hoje. Esta rodada é treino e não muda seu resultado.';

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
    return '$game diário · $difficulty: $score pts, $moves jogadas, $time';
  }

  @override
  String get playAgain => 'Jogar de novo';

  @override
  String seedLabel(String seed) {
    return 'Seed $seed';
  }

  @override
  String get tramaHowTo =>
      'Ligue cada par de pontos iguais. Os caminhos não podem se cruzar, e todas as casas precisam ser preenchidas.';

  @override
  String starsLabel(int count) {
    return '$count de 3 estrelas';
  }

  @override
  String get outOfLives => 'Acabaram as vidas';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get livesLabel => 'Vidas';

  @override
  String get saidaHowTo =>
      'Toque num bloco para ele deslizar na direção da seta. Ele só sai se o caminho até a borda estiver livre. Blocos roxos giram sempre que um bloco sai.';

  @override
  String get saidaBlocksLeft => 'Blocos';

  @override
  String get mistakesLabel => 'Erros';

  @override
  String continueStage(int stage) {
    return 'Continuar · Fase $stage';
  }

  @override
  String trailProgress(int done, int total) {
    return '$done de $total fases concluídas';
  }

  @override
  String get allLevels => 'Todas as fases';

  @override
  String get pinosHowTo =>
      'Toque num pino para tirá-lo. Pinos embaixo de uma prancha precisam esperar. Sem pinos, a prancha cai. Três pinos da mesma cor na bandeja somem; se a bandeja encher, você perde.';

  @override
  String get pinosPinsLeft => 'Pinos';

  @override
  String get pinosTrayFull => 'Bandeja cheia!';

  @override
  String get pilhaHowTo =>
      'Toque em duas peças livres com o mesmo símbolo para tirá-las. Uma peça está livre quando nada está em cima dela e o lado esquerdo ou o direito está vazio. Peças apagadas ainda estão presas.';

  @override
  String get pilhaTilesLeft => 'Peças';

  @override
  String get pilhaStuck => 'Sem pares livres!';

  @override
  String get somaHowTo =>
      'Toque nas casas para pintá-las. Em cada linha e coluna, os números pintados precisam somar o total da ponta. Qualquer combinação que bata todos os totais vale.';

  @override
  String get somaLines => 'Totais';
}
