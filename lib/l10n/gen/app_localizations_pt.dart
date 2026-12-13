// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Massive IQ';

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
  String get gamePinosName => 'Parafusos';

  @override
  String get gamePinosTagline => 'Solte os parafusos e derrube as pranchas';

  @override
  String get gamePilhaName => 'Mahjong Pilha';

  @override
  String get gamePilhaTagline =>
      'Mahjong de pares: libere a mesa camada por camada';

  @override
  String get gameSomaName => 'Soma';

  @override
  String get gameSomaTagline => 'Preencha a grade para todos os totais baterem';

  @override
  String get modeCampaign => 'Campanha';

  @override
  String get modeEndless => 'Desafio QI';

  @override
  String get modeDaily => 'Diário';

  @override
  String modeCampaignDesc(int count) {
    return '$count fases em uma trilha só, cada vez mais difíceis';
  }

  @override
  String get modeEndlessDesc =>
      'Desafios sem fim que ficam mais difíceis a cada acerto';

  @override
  String get modeDailyDesc => 'Um desafio massivo por dia, igual para todos';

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
  String get statBestEndless => 'Melhor pontuação no Desafio QI';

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
  String get settingsBackupSoon => 'Exportar e importar seu progresso';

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
      'Toque num bloco para ele deslizar na direção da seta. Ele só sai se o caminho até a borda estiver livre. Blocos azuis têm outro embaixo; roxos giram sempre que um bloco sai.';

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
      'Toque num parafuso para soltá-lo. Parafusos embaixo de uma prancha precisam esperar. Sem parafusos, a prancha cai. Três parafusos da mesma cor na caixa somem; se a caixa encher, você perde.';

  @override
  String get pinosPinsLeft => 'Parafusos';

  @override
  String get pinosTrayFull => 'Caixa cheia!';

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

  @override
  String get gameQuadraName => 'Quadra';

  @override
  String get gameQuadraTagline =>
      'Cada símbolo uma vez por linha, coluna e bloco';

  @override
  String get gameFundeName => 'Funde';

  @override
  String get gameFundeTagline =>
      'Deslize e junte números em quatro regras diferentes';

  @override
  String get gameEncaixeName => 'Encaixe';

  @override
  String get gameEncaixeTagline => 'Encaixe peças e complete linhas e colunas';

  @override
  String get fundeRuleDobro => 'Dobro';

  @override
  String get fundeRuleTrio => 'Trio';

  @override
  String get fundeRuleFibo => 'Fibo';

  @override
  String get fundeRuleMuralha => 'Muralha';

  @override
  String get fundeRuleDobroDesc =>
      'Duas peças iguais viram o dobro: 1+1=2, 2+2=4…';

  @override
  String get fundeRuleTrioDesc =>
      'Só três iguais em linha se juntam: 1,1,1 → 3; 3,3,3 → 9';

  @override
  String get fundeRuleFiboDesc =>
      'Vizinhos na sequência 1, 1, 2, 3, 5, 8… se somam';

  @override
  String get fundeRuleMuralhaDesc =>
      'Como o Dobro, mas com pedras fixas que bloqueiam o caminho';

  @override
  String get fundeHowTo =>
      'Deslize o dedo para mover todas as peças. Peças que combinam pela regra escolhida viram uma só e valem pontos. Novas peças aparecem a cada jogada; o jogo acaba quando nada mais se move.';

  @override
  String get fundeBestTile => 'Maior peça';

  @override
  String get encaixeHowTo =>
      'Arraste as peças para a grade. Linhas e colunas completas somem e valem pontos; várias de uma vez valem muito mais. Toque numa peça para girá-la (gasta um giro; limpar duas linhas de uma vez dá outro). Acaba quando nenhuma peça cabe.';

  @override
  String get encaixeLines => 'Linhas';

  @override
  String get encaixeTurns => 'Giros';

  @override
  String get quadraHowTo =>
      'Toque numa casa vazia e escolha um símbolo. Cada linha, coluna e bloco precisa ter cada símbolo uma vez só. Acertos seguidos aumentam o combo; um erro custa pontos e zera o combo. Use as anotações para marcar possibilidades.';

  @override
  String get quadraNotes => 'Anotar';

  @override
  String get quadraErase => 'Apagar notas';

  @override
  String get sizeMassive => 'Massivo';

  @override
  String get boardSizeLabel => 'Tamanho do tabuleiro';

  @override
  String get ruleLabel => 'Regra';

  @override
  String get bestLabel => 'Recorde';

  @override
  String get newRecord => 'Novo recorde!';

  @override
  String get gameOverTitle => 'Fim de jogo';

  @override
  String get boardCleared => 'Grade completa!';

  @override
  String get newGame => 'Novo jogo';

  @override
  String get newGameConfirm =>
      'Começar outro jogo? Esta partida não será salva.';

  @override
  String get generatingBoard => 'Montando o tabuleiro…';

  @override
  String get howToPlay => 'Como jogar';

  @override
  String get scoreModeTitle => 'Partida livre';

  @override
  String get scoreModeDesc =>
      'Sem fases: jogue até travar e bata seu recorde. Cada tamanho tem seu próprio recorde.';

  @override
  String get adTestTitle => 'Anúncio de teste';

  @override
  String get adTestBody =>
      'Aqui vai aparecer um anúncio de verdade quando o app for publicado.';

  @override
  String get adCollect => 'Receber';

  @override
  String get storeTestTitle => 'Compra de teste';

  @override
  String storeTestBody(int count) {
    return 'A loja ainda não está ligada. Nada será cobrado: você recebe $count diamantes de teste.';
  }

  @override
  String get storeTestConfirm => 'Receber';

  @override
  String get storeTestBanner =>
      'Loja e anúncios em modo de teste: nada é cobrado. Os pagamentos de verdade chegam com a publicação na loja.';

  @override
  String get itemNoEffect => 'Este item não tem efeito agora';

  @override
  String get gameSettings => 'Configurações da partida';

  @override
  String get itemReveal => 'Revelar';

  @override
  String get itemRevealDesc =>
      'Preenche a casa selecionada com a resposta certa.';

  @override
  String get itemUndo => 'Desfazer';

  @override
  String get itemUndoDesc => 'Volta a última jogada.';

  @override
  String get itemHammer => 'Martelo';

  @override
  String get itemHammerDesc => 'Escolha uma peça para quebrar.';

  @override
  String get itemShuffle => 'Nova mão';

  @override
  String get itemShuffleDesc => 'Troca as três peças da mão.';

  @override
  String get itemBomb => 'Bomba';

  @override
  String get itemBombDesc => 'Escolha onde explodir: limpa a área em volta.';

  @override
  String get shopTitle => 'Loja';

  @override
  String get shopDiamonds => 'Diamantes';

  @override
  String get shopItems => 'Itens especiais';

  @override
  String shopWatchAd(int count) {
    return 'Assistir anúncio: +$count diamantes';
  }

  @override
  String diamondsCount(int count) {
    return '$count diamantes';
  }

  @override
  String get getWithAd => 'Ganhar com anúncio';

  @override
  String buyForDiamonds(int cost, int have) {
    return 'Usar $cost diamantes (você tem $have)';
  }

  @override
  String get reviveQuestion => 'Quer continuar de onde parou?';

  @override
  String get reviveWithAd => 'Continuar com um anúncio';

  @override
  String get reviveNo => 'Encerrar';

  @override
  String get sessionResumed => 'Partida retomada de onde você parou';

  @override
  String get gotIt => 'Entendi, vamos jogar!';

  @override
  String dailyReward(int n) {
    return 'Prêmio do dia: +$n 💎';
  }

  @override
  String dailyStreak(int days) {
    return '$days dias seguidos! Amanhã vale mais.';
  }

  @override
  String dailyRewardHint(int n) {
    return 'Complete e ganhe $n 💎';
  }

  @override
  String get dailyRewardDone => 'Prêmio de hoje já ganho ✓';

  @override
  String get gameDesmontaName => 'Desmonta';

  @override
  String get gameDesmontaTagline =>
      'Tire os cubinhos pela seta até o bloco sumir';

  @override
  String get desmontaHowTo =>
      'Arraste o dedo para girar o bloco. Toque num cubinho: ele sai pela seta se não houver nada na frente. Cuidado: as jogadas e o tempo são contados.';

  @override
  String get desmontaLeft => 'Cubinhos';

  @override
  String get movesLeftLabel => 'Jogadas';

  @override
  String get outOfTime => 'Acabou o tempo';

  @override
  String get outOfMoves => 'Acabaram as jogadas';

  @override
  String get invertRotation => 'Inverter o giro';

  @override
  String get resetView => 'Voltar à posição inicial';

  @override
  String get itemPick => 'Pinça';

  @override
  String get itemPickDesc => 'Toque numa peça para tirá-la, mesmo travada.';

  @override
  String get itemMix => 'Misturar';

  @override
  String get itemMixDesc =>
      'Troca as setas das peças que sobraram, sempre com saída.';

  @override
  String get pickPrompt => 'Toque na peça que quer tirar';

  @override
  String get appSubtitle => 'Desafios da mente';

  @override
  String get hintButton => 'Dica';

  @override
  String get hintFree => 'grátis';

  @override
  String get hintAdShort => 'anúncio';

  @override
  String get hintTitle => 'Usar uma dica?';

  @override
  String get hintDesc =>
      'A dica mostra uma jogada certa ou marca o que está errado. Cada dica tira uma estrela da fase.';

  @override
  String get hintDailyNote =>
      'No desafio diário: 1ª dica grátis, 2ª com anúncio.';

  @override
  String get hintWatchAd => 'Ver anúncio e usar a dica';

  @override
  String get hintFreeUsed => 'Dica grátis do desafio diário';

  @override
  String hintWrongMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count casas em vermelho estão erradas',
      one: '1 casa em vermelho está errada',
    );
    return '$_temp0';
  }

  @override
  String get hintAllRight =>
      'Nada errado até aqui. A mãozinha mostra o próximo passo.';

  @override
  String hintsUsedNote(int count) {
    return 'Dicas usadas: $count (−$count ⭐)';
  }

  @override
  String get zoomReset => 'Tamanho normal';

  @override
  String get gameSobeName => 'Sobe';

  @override
  String get gameSobeTagline => 'Lance blocos para cima e junte os iguais';

  @override
  String get sobeHowTo =>
      'Toque numa coluna para lançar o próximo bloco: ele sobe até encostar no último daquela coluna. Blocos iguais encostados (em cima ou do lado) se juntam e dobram, e podem fazer reação em cadeia. Acaba quando o próximo bloco não cabe em nenhuma coluna.';

  @override
  String get modeDailyHardDesc =>
      'Um desafio difícil por dia, igual para todos';

  @override
  String get rankingsTabDemo => 'Demonstração';

  @override
  String get rankingsTabMine => 'Meus resultados';

  @override
  String get rankingsDemoBanner =>
      'Ranking de demonstração: jogadores fictícios para você treinar a competição. Seus resultados reais ficam separados; o ranking real chega com o modo online.';

  @override
  String get rankingsDailyBoard => 'Desafio de hoje';

  @override
  String get rankingsRecordsBoard => 'Recordes';

  @override
  String get rankingsByTime => 'Melhores tempos';

  @override
  String get rankingsByScore => 'Maiores pontuações';

  @override
  String get rankingsEndlessNote => 'Melhor corrida no Desafio QI';

  @override
  String get rankingsYou => 'Você';

  @override
  String rankingsPosition(int rank, int total) {
    return 'Sua posição: #$rank de $total';
  }

  @override
  String get rankingsNotPlayed =>
      'Você ainda não está neste quadro. Jogue para entrar!';

  @override
  String goalNext(String name, String value) {
    return 'Próxima meta: passar $name ($value)';
  }

  @override
  String get goalTop => 'Você é o nº 1 do ranking de demonstração!';

  @override
  String goalEnter(String value) {
    return 'Meta: entrar no quadro ($value)';
  }

  @override
  String yourRecord(String value) {
    return 'Seu recorde: $value';
  }

  @override
  String yourBestTime(String value) {
    return 'Seu melhor tempo: $value';
  }

  @override
  String demoRankShort(int rank) {
    return '#$rank no ranking de demonstração';
  }

  @override
  String get competeTitle => 'Competição';

  @override
  String bonusRecord(int n) {
    return 'Novo recorde pessoal: +$n 💎';
  }

  @override
  String bonusMilestone(int n, int stage) {
    return 'Fase $stage alcançada: +$n 💎';
  }

  @override
  String achUnlocked(String name) {
    return 'Conquista: $name';
  }

  @override
  String get achClaimInProfile => 'Resgate o prêmio em Perfil › Conquistas';

  @override
  String get achClaim => 'Resgatar';

  @override
  String achClaimAll(int n) {
    return 'Resgatar todas ($n)';
  }

  @override
  String achSummary(int done, int total) {
    return '$done de $total desbloqueadas';
  }

  @override
  String achToClaim(int n) {
    return '$n para resgatar';
  }

  @override
  String get achGeneral => 'Gerais';

  @override
  String get achSecretName => 'Conquista secreta';

  @override
  String get achSecretHint => 'Continue jogando para descobrir';

  @override
  String get achFirst => 'Conclua sua primeira partida';

  @override
  String achPlays(int n) {
    return 'Conclua $n partidas';
  }

  @override
  String achScore(String points) {
    return 'Faça $points pontos numa partida';
  }

  @override
  String achScoreEndless(String points) {
    return 'Faça $points pontos numa corrida do Desafio QI';
  }

  @override
  String achDailyTime(String time) {
    return 'Conclua um desafio diário em menos de $time';
  }

  @override
  String achStreak(int n) {
    return 'Passe $n fases seguidas sem perder';
  }

  @override
  String achDaily(int n) {
    return 'Conclua $n desafios diários';
  }

  @override
  String achStages(int n) {
    return 'Conclua $n fases da trilha';
  }

  @override
  String achStagesAll(int n) {
    return 'Conclua a trilha inteira ($n fases)';
  }

  @override
  String achPerfect(int n) {
    return 'Faça 3 estrelas sem dica em $n fases';
  }

  @override
  String achTotalPlays(int n) {
    return 'Conclua $n partidas no total';
  }

  @override
  String achExplorer(int n) {
    return 'Jogue todos os $n jogos';
  }

  @override
  String achDailyDays(int n) {
    return 'Faça um desafio diário em $n dias diferentes';
  }

  @override
  String get achDailyFull => 'Conclua todos os desafios diários no mesmo dia';

  @override
  String achAvatars(int n) {
    return 'Junte $n ícones de perfil';
  }

  @override
  String achClaimed(int n) {
    return 'Resgate $n conquistas';
  }

  @override
  String get achSecretOwl => 'Coruja: jogue entre meia-noite e 5 da manhã';

  @override
  String get achSecretFlash =>
      'Relâmpago: passe uma fase a partir da 10 em menos de 5 segundos';

  @override
  String get achSecretLucky => 'Sortudo: termine com pontos terminando em 777';

  @override
  String get achSecretPure =>
      'Mente pura: conclua um diário sem dicas, itens ou reviver';

  @override
  String get achSecretComeback =>
      'Virada: conclua uma partida depois de reviver';

  @override
  String get achSecretBirthday => 'Aniversário: jogue um ano depois de começar';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Prata';

  @override
  String get tierGold => 'Ouro';

  @override
  String get tierDiamond => 'Diamante';

  @override
  String get rewardAvatar => 'Ícone exclusivo';

  @override
  String rewardTitle(String title) {
    return 'Título: $title';
  }

  @override
  String rewardItems(int n, String item) {
    return '$n× $item';
  }

  @override
  String get rewardGot => 'Prêmio recebido!';

  @override
  String titleMaster(String game) {
    return 'Mestre em $game';
  }

  @override
  String get titleExplorer => 'Explorador';

  @override
  String get titleMarathon => 'Maratonista';

  @override
  String get titleDailyHero => 'Herói do dia';

  @override
  String get titleSpeedster => 'Velocista';

  @override
  String get titlePerfectionist => 'Perfeccionista';

  @override
  String get titleUnstoppable => 'Imparável';

  @override
  String get titleCollector => 'Colecionador';

  @override
  String get titleLegend => 'Lenda';

  @override
  String get titleNightOwl => 'Coruja';

  @override
  String get titleLightning => 'Relâmpago';

  @override
  String get titleChoose => 'Título';

  @override
  String get titleNone => 'Sem título';

  @override
  String get titlesEmpty => 'Desbloqueie títulos com conquistas.';

  @override
  String get avatarChoose => 'Ícone de perfil';

  @override
  String avatarOwnedCount(int n, int total) {
    return '$n de $total ícones';
  }

  @override
  String get avatarByAchievement => 'Desbloqueado por uma conquista';

  @override
  String get avatarUse => 'Usar';

  @override
  String get avatarInUse => 'Em uso';

  @override
  String get avatarFilterAll => 'Todos';

  @override
  String get avatarGroupAnimals => 'Animais';

  @override
  String get avatarGroupCharacters => 'Personagens';

  @override
  String get avatarGroupObjects => 'Objetos';

  @override
  String get avatarGroupFood => 'Comidas';

  @override
  String get avatarGroupNature => 'Natureza';

  @override
  String get avatarGroupSports => 'Esportes';

  @override
  String get avatarGroupSymbols => 'Símbolos';

  @override
  String get avatarGroupDrawings => 'Desenhos';

  @override
  String get shopAvatars => 'Ícones de perfil';

  @override
  String shopAvatarsDesc(int n) {
    return '$n ícones: animais, personagens, desenhos e mais';
  }

  @override
  String shopAdLimit(int n) {
    return 'Anúncios com prêmio: faltam $n hoje';
  }

  @override
  String get shopAdLimitReached =>
      'Você já viu todos os anúncios com prêmio de hoje. Volte amanhã!';

  @override
  String get backupIntro =>
      'Seu progresso fica salvo neste aparelho e no backup automático do Google, se estiver ligado no celular. Para reinstalar ou trocar de celular com segurança, exporte um arquivo e guarde no Drive, no e-mail ou onde preferir.';

  @override
  String get backupExport => 'Exportar progresso';

  @override
  String get backupExportSub =>
      'Arquivo com conquistas, diamantes, ícones, recordes, fases e configurações';

  @override
  String get backupImport => 'Importar progresso';

  @override
  String get backupImportSub =>
      'Substitui o progresso deste aparelho pelo do arquivo';

  @override
  String get backupImportConfirmTitle => 'Importar progresso?';

  @override
  String get backupImportConfirm =>
      'O progresso atual deste aparelho será substituído pelo do arquivo. Se mudar de ideia, dá para desfazer nesta mesma tela.';

  @override
  String get backupImportAction => 'Importar';

  @override
  String get backupUndo => 'Desfazer última importação';

  @override
  String get backupUndoSub => 'Volta ao progresso de antes de importar';

  @override
  String get backupExported => 'Arquivo salvo';

  @override
  String get backupImported => 'Progresso restaurado';

  @override
  String get backupUndone => 'Importação desfeita';

  @override
  String get backupInvalid => 'Arquivo inválido ou corrompido';

  @override
  String get backupNewer =>
      'Este arquivo é de uma versão mais nova do app. Atualize o app e tente de novo.';

  @override
  String get backupError => 'Não foi possível acessar o arquivo';

  @override
  String get backupCopyTitle => 'Código do seu progresso';

  @override
  String get backupCopyText =>
      'Copie este código e guarde num lugar seguro (e-mail, notas, Drive).';

  @override
  String get backupCopy => 'Copiar';

  @override
  String get backupCopied => 'Copiado';

  @override
  String get backupPasteTitle => 'Cole o código do progresso';

  @override
  String get backupOnlineNote =>
      'A transferência entre celulares que desativa o aparelho antigo chega com a conta online. Até lá, o arquivo serve para restaurar o seu próprio progresso.';

  @override
  String get itemUpgrade => 'Evoluir';

  @override
  String get itemUpgradeDesc => 'Escolha uma peça: ela sobe um nível.';

  @override
  String get itemLine => 'Raio';

  @override
  String get itemLineDesc => 'Escolha uma casa: limpa a linha e a coluna dela.';

  @override
  String get itemReshuffle => 'Embaralhar';

  @override
  String get itemReshuffleDesc =>
      'Troca as peças do tabuleiro de lugar ao acaso.';

  @override
  String aimPrompt(String item) {
    return 'Toque onde usar: $item';
  }

  @override
  String get aimConfirm => 'Usar';

  @override
  String get aimNothingHere => 'Aqui não atinge nada. Toque em outro lugar.';

  @override
  String dailyGoalTile(String target, int moves) {
    return 'Meta: faça a peça $target em até $moves jogadas';
  }

  @override
  String dailyGoalLines(int target, int moves) {
    return 'Meta: limpe $target linhas em até $moves peças';
  }

  @override
  String dailyGoalStatus(String now, String target, int left) {
    return '$now de $target · restam $left jogadas';
  }

  @override
  String get dailyGoalDone => 'Meta cumprida!';

  @override
  String get dailyGoalMissed => 'Meta não cumprida';

  @override
  String dailyGoalScoreDone(int left) {
    return '1000 pts pela meta + bônus de $left jogadas que sobraram';
  }

  @override
  String dailyGoalScoreMissed(int percent) {
    return 'Você chegou a $percent% da meta';
  }

  @override
  String get dailyGoalNoItems =>
      'No desafio diário não há itens nem reviver: todos jogam igual.';

  @override
  String get dailyGiveUpConfirm =>
      'Recomeçar encerra esta tentativa, e ela vale como seu resultado de hoje. As próximas serão treino.';

  @override
  String get somaHintOver =>
      'Há totais passando do alvo (em vermelho). Corrija antes de pedir uma dica.';

  @override
  String get somaHintRevealed =>
      'A dica corrigiu uma casa (contorno azul). Ela fica travada.';

  @override
  String get sobeRuleIma => 'Ímã';

  @override
  String get sobeRuleDobroDesc =>
      'Dois iguais encostados já juntam e dobram: 2+2=4';

  @override
  String get sobeRuleTrioDesc =>
      'Só três ou mais iguais ligados juntam: 3,3,3 → 9';

  @override
  String get sobeRuleImaDesc =>
      'Como o Dobro, mas às vezes vem um ímã: ele copia o bloco em que encosta e puxa os iguais da mesma linha e coluna';

  @override
  String get calendarTooltip => 'Calendário e desafios';

  @override
  String get calendarTitle => 'Calendário';

  @override
  String get calendarTabPresence => 'Presença';

  @override
  String get calendarTabChallenges => 'Desafios';

  @override
  String get checkInButton => 'Marcar presença de hoje';

  @override
  String get checkInDone => 'Presença de hoje confirmada ✓';

  @override
  String checkInPrize(int diamonds, int xp) {
    return 'Todo dia: $diamonds 💎 e $xp XP';
  }

  @override
  String get claimChecking => 'Confirmando a data…';

  @override
  String get claimOffline =>
      'Sem internet. Conecte para confirmar a data e pegar o prêmio.';

  @override
  String get claimWrongDate =>
      'A data do aparelho não confere com a da internet. Ligue data e hora automáticas.';

  @override
  String presenceStreak(int n) {
    return 'Sequência: $n dias';
  }

  @override
  String newDayAt(String time) {
    return 'Novo dia às $time (igual para todos)';
  }

  @override
  String get weekTitle => 'Esta semana';

  @override
  String get weekChestHint =>
      'Presença nos 7 dias (seg. a dom.) abre o baú da semana.';

  @override
  String get monthChestHint =>
      'Presença em todos os dias do mês abre o baú grande.';

  @override
  String get chestReady => 'Baú pronto! Toque para abrir';

  @override
  String get chestOpened => 'Baú aberto ✓';

  @override
  String get chestMissed => 'Faltou um dia: o baú desta vez ficou fechado.';

  @override
  String get prizeTitle => 'Você ganhou';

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
  String get challengesDaily => 'Desafios do dia';

  @override
  String get challengesMonthly => 'Desafios do mês';

  @override
  String get challengesDailyNote => 'Iguais para todos. Cada um dá itens.';

  @override
  String dailyTrioBonus(int diamonds) {
    return 'Complete os 3: +$diamonds 💎';
  }

  @override
  String monthlyAllBonus(int diamonds) {
    return 'Complete os 4: +$diamonds 💎 e itens';
  }

  @override
  String get claimButton => 'Pegar';

  @override
  String chStages(int n) {
    return 'Vença $n fases da trilha';
  }

  @override
  String chStagesIn(int n, String game) {
    return 'Vença $n fases em $game';
  }

  @override
  String chStars3(int n) {
    return 'Vença $n fases com 3 estrelas';
  }

  @override
  String chPure(int n) {
    return 'Vença $n fases sem dica nem item';
  }

  @override
  String chDailies(int n) {
    return 'Complete o desafio diário de $n jogos';
  }

  @override
  String chEndless(int n, String mode) {
    return 'Termine $n partidas no modo $mode';
  }

  @override
  String chScore(int n) {
    return 'Jogue $n partidas de jogos de pontos';
  }

  @override
  String chGames(int n) {
    return 'Jogue $n jogos diferentes';
  }

  @override
  String chXp(int n) {
    return 'Ganhe $n XP jogando';
  }

  @override
  String chTrios(int n) {
    return 'Complete os 3 desafios do dia em $n dias';
  }

  @override
  String chAchievements(int n) {
    return 'Resgate $n conquistas';
  }

  @override
  String chLogins(int n) {
    return 'Marque presença em $n dias';
  }

  @override
  String levelLabel(int n) {
    return 'Nível $n';
  }

  @override
  String xpProgress(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String get levelMax => 'Nível máximo';

  @override
  String levelUp(int n) {
    return 'Subiu para o nível $n!';
  }

  @override
  String rankUp(String name, int diamonds) {
    return 'Nova patente: $name (+$diamonds 💎)';
  }

  @override
  String get ranksTitle => 'Patentes';

  @override
  String nextRankAt(String name, int n) {
    return 'Próxima: $name no nível $n';
  }

  @override
  String rankPrize(int n) {
    return 'Prêmio: $n 💎';
  }

  @override
  String get xpHowTitle => 'Como ganhar XP';

  @override
  String get xpHowStages =>
      'Fase nova da trilha: 10 a 40 XP (quanto mais difícil, mais XP; +15% por estrela extra)';

  @override
  String get xpHowDaily => 'Desafio diário de cada jogo: 40 XP (+10 sem ajuda)';

  @override
  String get xpHowPlays =>
      'Desafio QI e jogos de pontos: 5 a 50 XP pela pontuação';

  @override
  String get xpHowAchievements => 'Conquistas: 40 a 600 XP';

  @override
  String get xpHowCalendar => 'Presença, baús e desafios: 10 a 500 XP';

  @override
  String dailyDoubleAd(int n) {
    return 'Dobrar com anúncio (+$n 💎)';
  }

  @override
  String get dailyDoubled => 'Prêmio dobrado ✓';
}
