# Jogo Cell: hub de jogos casuais

Plataforma em Flutter, 100% offline e sem servidor (Etapa 2), com o primeiro jogo, o Trama (Etapa 3).
O nome "Jogo Cell" é provisório (chave `appTitle` nos arquivos de idioma).

## Como rodar

```bash
flutter pub get
flutter test            # 42 testes
flutter run             # celular ou emulador conectado
flutter run -d chrome   # no navegador
```

Feito com Flutter 3.50.1 (Dart 3.14). Nesta versão, o Material vem do pacote `material_ui`.

## Estrutura

```
lib/
  main.dart                  monta os serviços locais e abre o app
  app/                       app raiz, tema, navegação, utilitários de idioma
  core/                      plataforma, sem telas
    games/                   contrato GameModule, dificuldades e modos
    scoring/                 GameResult (já com replay) e ScoringRule
    services/                INTERFACES: identidade, progresso, rankings, configurações
    local/                   implementações locais dessas interfaces
    storage/                 KeyValueStore (SharedPreferences hoje; SQLite depois)
    nickname/                regras de nickname (mesmas que o servidor usará)
    random/                  PCG32, gerador determinístico para seeds
  features/                  telas: início, jogos, fases, rankings, perfil, configurações
  games/catalog.dart         registro de jogos
  games/trama/logic/         regras, gerador, fases e pontuação do Trama (Dart puro)
  games/trama/ui/            tabuleiro e tela de partida
  l10n/                      9 idiomas em ARB; o código gerado fica em l10n/gen
test/                        regras, serviços, idiomas e fluxo das telas
```

## Sem servidor, por enquanto

Todas as telas falam só com as interfaces em `core/services`. Hoje `Services.local()` liga
as implementações locais. Quando houver servidor, basta criar implementações online
(ex.: `OnlineLeaderboardService`) e uma montagem `Services.online()`; nenhuma tela muda.

O ranking local mostra apenas resultados reais deste aparelho e avisa que é offline.
Não há jogadores simulados.

## Regras de idioma

- Nenhum texto de interface no código: o teste `l10n_test.dart` falha se encontrar `Text('...')`.
- Todo idioma precisa ter todas as chaves do inglês (`app_en.arb` é o modelo).
- PT-BR, EN e ES foram escritos com cuidado; FR, DE, IT, JA, KO e ZH precisam de revisão nativa antes do lançamento.

## Adicionar um jogo

1. Criar `lib/games/<jogo>/` com uma classe que implementa `GameModule`.
2. Colocar os textos do jogo nos arquivos ARB.
3. Registrar em `lib/games/catalog.dart`.

## Trama

Ligar cada par de pontos da mesma cor, sem cruzar caminhos e preenchendo todas as casas.

- **Fases sempre solucionáveis:** o gerador parte de um caminho que cobre o tabuleiro inteiro, embaralha com movimentos "backbite" e o corta em pedaços; cada pedaço vira um par. Um teste joga a solução das fases pelas regras reais.
- **Campanha congelada:** as fases vêm de seeds fixas. O teste "campanha congelada" falha se o gerador mudar; nesse caso, suba `tramaGeneratorVersion` em vez de alterar fases publicadas.
- **Trilha única:** não há tela de dificuldade. As 1000 fases de cada jogo (Soma: 300) formam uma sequência só (1 a 200 equivalem ao fácil, 201 a 400 ao médio, e assim por diante; `levelsPerDifficulty` em `game_types.dart`); a próxima fase abre ao concluir a anterior. O Desafio QI (modo infinito) fica liberado desde o início e sobe um degrau a cada 6 desafios; o diário tem dificuldade fixa (médio).
- **Dificuldade:** cresce em tamanho (5x5 até 10x10), em casas por cor e numa nota de "planejamento" (quanto da fase não se resolve só com jogadas óbvias). É uma heurística; ainda não há um resolvedor completo que mede a dificuldade real.
- **Pontuação:** `base × (0,5 + 0,3 × eficiência + 0,2 × velocidade) × combo`. Estrelas: 3 com um traço por cor.
- **Desafio QI (infinito):** 60 s iniciais; cada desafio resolvido devolve tempo e, se for rápido, aumenta o combo (até ×2).
- **Diário:** mesma fase para todos no dia (o dia vira à meia-noite de Brasília, UTC−3; `core/time/game_day.dart`). Só a primeira conclusão conta; as seguintes são treino. Dá para copiar o resultado.
- **Replay:** todo resultado guarda os traços, para um servidor futuro reexecutar e validar.

## Sons e ilustrações

- **Sons:** seis efeitos curtos em `assets/sfx` (cerca de 60 KB no total), sintetizados para o projeto, sem direitos de terceiros. Tocam pelo `audioplayers` em modo de baixa latência, sem pausar a música de outros apps. O ajuste "Som" desliga tudo; a vibração tem ajuste próprio. Os jogos pedem o efeito por `GameFeedback`, que já confere os dois ajustes.
- **Ilustrações:** cada jogo tem uma miniatura desenhada em código (`lib/features/game_art.dart`), sem imagens no APK.

## Pinos

- **Regras:** pranchas empilhadas em camadas, presas por pinos coloridos. Um pino só sai se nenhuma prancha mais alta cobrir a casa dele; sem pinos, a prancha cai. Os pinos retirados vão para uma bandeja pequena, e três da mesma cor somem. Bandeja cheia é derrota (dá para desfazer ou recomeçar).
- **Fases sempre solucionáveis:** o gerador põe as pranchas, acha uma ordem válida de retirada e só então pinta os pinos em trincas ao longo dessa ordem, misturando as cores apenas enquanto a bandeja dessa solução nunca enche. Um teste joga a solução das fases.
- **Dificuldade:** mais pranchas, mais cores, bandeja menor e cores mais misturadas. Medido com jogadas aleatórias: as primeiras fases não têm como perder; nas últimas, quem escolhe pinos ao acaso perde sempre.
- **Cuidado no web:** operações de bits em Dart compilado para JavaScript são de 32 bits sem sinal. Evite `-1 << 30` e afins na lógica dos jogos.

## Pilha

- **Regras:** peças em camadas numa grade. Uma peça está livre quando nada está em cima e o lado esquerdo ou o direito está vazio. Duas peças livres com o mesmo símbolo saem juntas. Sem pares livres, a partida trava (dá para desfazer ou recomeçar). Peças presas aparecem apagadas.
- **Fases sempre solucionáveis:** o gerador monta a forma, tira pares de peças livres ao acaso até esvaziar e só então dá o mesmo símbolo a cada par tirado. Um teste joga a solução das fases.
- **Dificuldade:** mais peças e camadas e, a partir do médio, símbolos repetidos em mais de um par (juntar o par errado pode travar o jogo).
- **Símbolos:** cor e forma mudam juntas (56 combinações), para quem não distingue cores.

## Soma

- **Regras:** uma grade de números com um total em cada linha e coluna. Toque para pintar casas; vence quando os números pintados batem todos os totais. Qualquer combinação que bata vale, não só a do gerador.
- **Fases:** o gerador sorteia os números e as casas pintadas e calcula os totais, então sempre há solução. Toda linha e coluna tem ao menos uma casa pintada e uma em branco. A grade cresce de 3x3 até 8x8.
- **Totais:** ficam verdes quando batem e vermelhos quando passam; embaixo aparece a soma atual.

## Jogos de pontuação (sem fases)

Implementam `ScoreGameModule`: o jogador escolhe o tamanho do tabuleiro (e a regra, quando há) e joga até travar. Cada tamanho/regra tem seu próprio recorde (o resultado guarda `variant`, ex.: `trio:8`). A tela comum é `ScorePlayScreen`.

- **Quadra:** grade de símbolos (4x4 até 25x25; 16 e 25 são massivos, com pinça para aproximar). Toda grade sai resolvível só com deduções diretas, o que garante solução única. Acerto vale pontos com combo; não há vidas: erro custa pontos e zera o combo.
- **Funde:** deslizar e juntar números, com quatro regras: Dobro (pares iguais), Trio (três iguais), Fibo (vizinhos na sequência 1, 1, 2, 3, 5…) e Muralha (Dobro com pedras fixas). 4x4 até 12x12.
- **Encaixe:** arrastar peças para a grade e limpar linhas e colunas. 8x8 até 20x20. Diferencial: giros limitados (toque na peça), e limpar duas linhas de uma vez dá mais um giro.
- **Sobe:** colunas presas no teto; o próximo bloco sobe até encostar no último da coluna e iguais encostados se juntam, em cadeia. 4 a 12 colunas. Três regras:
  - **Dobro:** dois iguais encostados juntam e dobram (3 de uma vez = ×4).
  - **Trio:** blocos são potências de 3 (3, 9, 27…) e só um grupo de três ou mais iguais ligados junta (3 = ×3, 4 = ×9). Numa coluna cheia o bloco só entra se fechar um grupo.
  - **Ímã:** como o Dobro, mas cerca de 1 a cada 16 blocos é um ímã (nunca dois seguidos). Ele pega o valor do bloco em que encosta e puxa os iguais da mesma linha e coluna para um só, valendo a soma arredondada para baixo numa potência de 2 (2 ou 3 blocos = ×2, 4 a 7 = ×4); depois some. Cabe em qualquer coluna, então serve para sair de aperto, não para multiplicar pontos.
  - Variante antiga sem regra (ex.: o diário, `5`) é o Dobro.

## Desmonta (bloco 3D)

Jogo próprio (separado do Saída): um bloco cheio de cubinhos, cada um com uma seta em 3D. Tocar tira o cubinho se nada estiver no caminho; o bloco vai sumindo. Sem vidas: limite de jogadas (toque travado também gasta) e de tempo; reviver dá mais jogadas ou +30 s. Itens: Desfazer, Pinça (tira uma peça escolhida) e Misturar (setas novas, sempre com saída). Gerador monta de dentro para fora, então todo bloco tem solução. Arrastar segura o bloco (a frente vai com o dedo); o botão ⇅ inverte e fica salvo nos ajustes.

## Saída

O tabuleiro começa cheio. Blocos azuis têm outro embaixo; roxos giram. Item Misturar dá setas novas com saída garantida.

## Primeira vez (crianças e idosos)

Cada jogo abre o "Como jogar" na primeira vez (desenho, texto grande, botão grande). As duas primeiras fases da campanha mostram uma mãozinha animada com a jogada (`HintHand`, `PuzzleRound.showHint`); nas outras fases ela aparece depois de 20 s parado. Jogos de pontuação mostram a mãozinha nas 3 primeiras jogadas da primeira partida.

## Prêmio do diário

Completar o desafio diário dá 10 💎, +2 por dia seguido, até 20 (um por dia; extrato `daily:AAAA-MM-DD`).

## Partida salva

Sair no meio de uma partida guarda seed, variante e replay (`SavedGameService`, local). Ao voltar no mesmo modo, a partida é refeita jogada por jogada e o relógio continua de onde parou. Vale para todos os jogos, inclusive a corrida do Desafio QI (pontos, combo e tempo restante).

## Desafio diário

O jogo do desafio diário muda a cada dia, em rodízio entre todos os jogos, e é sempre massivo: Trama 12x12, Saída 15x15, Pinos com 24 pranchas, Pilha 8x8 com 4 camadas, Soma 10x10, Quadra 16x16, Funde 10x10 (regra em rodízio) e Encaixe 16x16.
