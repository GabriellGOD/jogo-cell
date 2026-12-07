# CLAUDE.md: Massive IQ (repo jogo-cell)

Resumo para não reler o projeto inteiro. Gabriel escreve em PT-BR; responder em PT-BR.
Estado de 07/12/2026. ⚠️ = não confirmado no código/PRs.

## O que é
Hub mobile de jogos de raciocínio em Flutter, offline, sem servidor, anônimo (nickname, sem e-mail),
9 idiomas. Nome: **Massive IQ: desafios da mente** (`appTitle`/`appSubtitle` nos ARB; label Android
"Massive IQ"; `applicationId` ainda `com.jogocell.jogo_cell`). Jogos originais nos gêneros de
referência, nunca clones de jogos existentes.

**Branches:** `main` só tem a plataforma básica (Etapa 2). Todo o resto está em PRs encadeados,
nenhum mergeado: #1 ← #2 ← … ← #7 ← #8 ← (#9, #10, #11). O código mais completo é a branch do
**PR #11** (`claude/project-thread-w7smgv`), que já mescla #9 e #10. Comece novas branches dela.

## Jogos (`lib/games/catalog.dart`, ordem do catálogo)
Fases (trilha de 1000 fases, `PuzzleDefinition` + `PuzzlePlayScreen`):
- `trama`: ligar pares de cores sem cruzar (`lib/games/trama/`, tem `trama_round.dart`)
- `saida`: blocos com seta saem do tabuleiro cheio (`lib/games/saida/`)
- `desmonta`: bloco 3D de cubinhos com setas (`lib/games/desmonta/`, giro em `core/play/rot3.dart`)
- `pinos`: nome visível "Parafusos" (`lib/games/pinos/`)
- `pilha`: nome visível "Mahjong Pilha" (`lib/games/pilha/`)
- `soma`: pintar casas até bater os totais; **300 fases** (`GameManifest.levels`) (`lib/games/soma/`)

Pontuação, sem fases (`ScoreGameModule` + `ScoreDefinition` + `ScorePlayScreen`, recorde por variante
`"regra:tamanho"`, `core/play/score_variant.dart`):
- `quadra`: grade de símbolos 4–25, sem vidas (`lib/games/quadra/`)
- `funde`: deslizar e juntar números, regras Dobro/Trio/Fibo/Muralha (`lib/games/funde/`)
- `encaixe`: peças na grade, giros limitados (`lib/games/encaixe/`)
- `sobe`: blocos sobem nas colunas e juntam iguais; só regra Dobro (`lib/games/sobe/`)

Cada jogo: `<jogo>_module.dart` (módulo + definição + Round), `logic/` (Dart puro, testável),
`ui/board.dart`; fases em `logic/levels.dart`. Miniatura desenhada em código: `lib/features/game_art.dart`.

## Onde fica cada coisa
| Assunto | Arquivos |
|---|---|
| Entrada / app / abas | `lib/main.dart`, `lib/app/app.dart` (`HubApp`, `HubApp.reload`), `lib/app/shell.dart` (Início, Jogos, Rankings, Perfil) |
| Contratos de jogo | `lib/core/games/game_module.dart`, `lib/core/games/game_types.dart` (trilha, `StagePoint`, curvas) |
| Partida de fases / pontuação | `lib/core/play/puzzle_round.dart`, `lib/core/play/score_round.dart`, `lib/features/play/puzzle_play_screen.dart`, `lib/features/play/score_play_screen.dart` |
| Página do jogo / fases / opções | `lib/features/library/` (`open_game.dart`, `game_detail_screen.dart`, `level_select_screen.dart`, `score_options.dart`) |
| Dicas | `int? hint()` em `PuzzleRound`/`ScoreRound` (Soma e Quadra próprias), `HasWrongMarks`, `core/play/hint_hand.dart`; preço `hintPrice` em `features/shop/items.dart`; compra em `features/shop/shop_screen.dart` |
| Itens / reviver | `features/shop/items.dart`, `features/play/item_bar.dart`, alvo/prévia `core/play/item_aim.dart` |
| Diários | rodízio em `features/home/home_screen.dart`; metas `core/play/daily_goal.dart` (robô `*BotMove`); prêmio `features/shop/daily_reward.dart`; `dailyVariant/dailySeed` nas definições |
| Rankings | `core/services/leaderboard_service.dart`, `core/local/local_leaderboard_service.dart`, demo `core/demo/demo_rankings.dart`, telas `features/rankings/` (`competition.dart`), tempo `core/scoring/race_time.dart` |
| Conquistas / ícones / títulos | `core/rewards/` (`achievements.dart`, `avatars.dart`, `pars.dart`, `economy.dart`), `core/local/local_rewards_service.dart` |
| Perfil | `features/profile/` (perfil, conquistas, escolher ícone), nickname `features/onboarding/nickname_screen.dart`, regras `core/nickname/nickname_policy.dart` |
| Diamantes / loja / anúncios | `core/services/wallet_service.dart` (+ `AdService`/`StoreService` simulados), `core/local/local_wallet_service.dart`, `features/shop/` |
| Partida salva | `core/services/saved_game_service.dart`, `core/local/local_saved_game_service.dart` (refaz por replay) |
| Backup / importar | `core/backup/`, `features/backup/backup_screen.dart`, canal Kotlin `massive_iq/backup_files` em `android/.../MainActivity.kt` |
| Configurações / som | `features/settings/`, `core/local/local_settings_service.dart`, `core/play/feedback.dart` (`GameFeedback`), `assets/sfx/` |
| Pontuação | `core/scoring/score.dart` (`GameResult`, `boosts`, `durationMs`, replay) |
| Textos | `lib/l10n/app_*.arb` (modelo `app_en.arb`), gerado em `lib/l10n/gen/` |
| Economia | `docs/economia.md` |

## Padrões do código
- **Jogo novo:** criar `lib/games/<id>/` com módulo que implementa `GameModule` (fases) ou
  `ScoreGameModule` (pontuação); uma `PuzzleDefinition`/`ScoreDefinition` com `gameId`, `seedPrefix`
  (`'XX$<id>GeneratorVersion'`), `createRound(..., replay)`, diário e `howTo`; um `PuzzleRound`/`ScoreRound`
  que embrulha um controller (`ChangeNotifier`). Registrar em `catalog.dart`, textos nos 9 ARB,
  desenho em `game_art.dart`, testes em `test/<id>_*_test.dart`. Modos extras: `HasExtraModes`.
- **Estado:** sem Provider/Riverpod/Bloc. Serviços atrás de interfaces (`core/services/`), montados em
  `Services.local()` e acessados com `ServicesScope.of/read(context)`. Serviços e rounds são
  `ChangeNotifier` + `ListenableBuilder`; o resto é `setState`. Online no futuro = `Services.online()`.
- **Persistência:** `KeyValueStore` (`core/storage/key_value_store.dart`, SharedPreferencesWithCache).
  Chaves versionadas: `identity.v1`, `wallet.v1`, `settings.v1`, `rewards.v1`, `progress.levels.v1`,
  `progress.stats.v1`, `leaderboard.local.v1`, `backup.*`.
- **Navegação:** `Navigator.push(MaterialPageRoute)` direto, sem rotas nomeadas. Todo jogo abre a
  página do jogo (`openGame`) antes da partida.
- **Determinismo:** fases e diários vêm de seeds (`core/random/pcg32.dart`); todo resultado guarda replay.
- **Nomes:** pastas/arquivos/ids em português e minúsculo (`soma`, `daily_goal.dart`); ids internos não
  mudam quando o nome visível muda (`pinos` = Parafusos). Comentários em português.
- **Textos:** nada de texto de interface fixo no código (`test/l10n_test.dart` falha com `Text('...')`).
- Material vem de `package:material_ui/material_ui.dart`, **não** de `flutter/material.dart`.

## Rodar e testar
- Flutter **3.50.1** (Dart 3.14), mesmo do CI. Não vem no container: clonar stable em `/opt/flutter`.
- `flutter pub get && flutter analyze && flutter test`. Testes desligam "Como jogar" e mãozinha em
  `test/flutter_test_config.dart`.
- `dart format -l 100` **só nos arquivos tocados** (formatar tudo quebra o analyze).
- **CI:** `.github/workflows/apk.yml` roda em todo PR: analyze, test, APKs release arm64/armv7
  (`massive-iq-*.apk`) e debug, com tamanho no resumo. Gabriel instala o APK do run no celular/BlueStacks.
- Daqui não dá para baixar artefatos (blob.core.windows.net bloqueado): entregar o link da página do run.
- Capturas: `flutter build web --no-web-resources-cdn` + Playwright; desligar semântica para tocar no
  tabuleiro; pré-preencher localStorage com `flutter.<chave>` (JSON duplamente codificado).

## Decisões
- Sem servidor até o jogo dar lucro; rankings reais só locais. Ranking de **demonstração** (240
  jogadores fictícios) nunca é salvo nem entra no `LeaderboardService`.
- Recuperação de conta só por código (futuro, com servidor). Nicknames liberados após 12 meses.
- Trilha única por jogo sem escolher dificuldade: 1000 fases (`levelsPerDifficulty = 200` × 5).
  Infinito sobe um degrau a cada 6 desafios.
- Diário igual para todos (UTC). Fases: massivo. Quadra 12×12, Funde 5×5, Encaixe 8×8, Sobe 5: difíceis,
  não massivos. Funde/Encaixe/Sobe têm meta (robô +25%); com meta, sem itens/reviver, prêmio só ao cumprir.
- Dica: 10 💎, tira 1 estrela; no diário 1ª grátis, 2ª por anúncio. Item 15 💎 ou anúncio. Reviver: 1º
  por anúncio, depois 20/40/80 💎. Partidas com item/reviver valem no ranking, marcadas em `boosts`.
- Economia (diário 3→6 💎, boas-vindas 30, etc.): `docs/economia.md` e `core/rewards/economy.dart`.
- Anúncios (ideia, não implementada): intersticial só entre fases, no máximo a cada 3 min. Não prometer
  "aumentar QI".
- Visual limpo, sons leves desligáveis, atenção ao tamanho do APK (~11 MB é o motor Flutter).

## Armadilhas
- Mudou gerador ou curva de fases? Suba `<jogo>GeneratorVersion` (muda seeds) e, no Trama, atualize
  `_frozenHash` em `test/trama_logic_test.dart` (teste "campanha congelada").
- Mudou robô ou gerador de Funde/Encaixe/Sobe? A meta do diário muda (`daily_goal.dart`).
- Mudou pontuação? Ajuste os pars do ranking demo em `core/rewards/pars.dart`.
- Itens no replay: códigos com base 1.000.000 por item (Sobe/Encaixe negativos); dica da Soma `-2-i`.
- Web/JS: bits são 32 bits sem sinal; evitar `-1 << 30` na lógica.
- Zoom: `core/play/board_zoom.dart` (Listener de dois dedos); `InteractiveViewer` roubava o deslizar do Funde.
- Tempo com `Stopwatch` e ms inteiros (`durationMs`, `msPrecise`); comparar sempre pelos ms inteiros.
- Giro 3D: Gabriel achou invertido nos dois sentidos; ficou a opção `invertRotation` nos ajustes.
- APK com chave diferente não instala por cima (perdia progresso). CI usa chave fixa dos segredos
  `TEST_KEYSTORE_BASE64`/`TEST_KEYSTORE_PASSWORD` (`android/app/build.gradle.kts`); a chave da loja será outra.
- Backup/exportação pega o store inteiro por prefixo; chave nova entra sozinha, não listar à mão.
- ⚠️ `README.md` está desatualizado (diz 250 fases, 42 testes, diário 10 💎 +2 até 20, diário sempre
  massivo). O ARB `modeCampaignDesc` ainda diz "250 fases". Confie neste arquivo e no código.
- ⚠️ FR, DE, IT, JA, KO e ZH precisam de revisão nativa. iOS nunca foi testado.
