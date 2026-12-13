# Progressão: XP, patentes, calendário e desafios

Tudo local (chave `progression.v1`, entra no backup sozinha). Números no código:
`lib/core/progression/` (`xp.dart`, `ranks.dart`, `challenges.dart`).
Datas no **dia do jogo**: vira à meia-noite de Brasília (UTC−3), igual para todos e igual ao desafio diário (`core/time/game_day.dart`; a tela mostra o horário local da virada).

## Ideia geral

| Prazo | O que puxa o jogador de volta |
|---|---|
| Hoje | presença do dia, 3 desafios do dia (+ bônus dos 3), diário de cada jogo |
| Semana | baú da semana (7 presenças de seg. a dom.) |
| Mês | 4 desafios do mês (+ bônus dos 4), baú grande (presença todos os dias) |
| Sempre | XP → nível → patente (76 patentes, cada uma com prêmio) |

## XP

| Fonte | XP |
|---|---|
| Fase nova da trilha | fácil 10 · médio 14 · difícil 20 · extremo 28 · massivo 40; +15% por estrela acima de 1 |
| Fase repetida | 2 |
| Desafio diário de um jogo (1º do dia naquele jogo) | 40, +10 sem dica/item/reviver |
| Desafio QI (jogos de fases) | 5 + até 45 pela pontuação comparada ao par |
| Jogos de pontuação | 5 + até 35 pela pontuação/par, ×0,5 a ×1,5 pelo tamanho (comparado ao tamanho do diário) |
| Conquista resgatada | bronze 40 · prata 100 · ouro 250 · diamante 600 · secreta 150 |
| Presença do dia | 10 |
| Baú da semana / do mês | 100 / 400 |
| Desafio do dia (fácil/médio/difícil) | 25 / 50 / 90; bônus dos 3: 60 |
| Desafio do mês | 300 cada; bônus dos 4: 500 |

Repetir fase fácil quase não rende (2 XP), então não vale "farmar"; o XP grande vem de avançar
na trilha (mais difícil = mais XP), dos diários e das conquistas.

**Primeira abertura com esta versão:** o jogador recebe o XP das fases que já venceu e das
conquistas já resgatadas, sem os diamantes das patentes (as conquistas já deram diamantes).

## Níveis

Passar do nível N para N+1 custa `100 + 20·(N−1)` XP. Nível máximo: 200.

| Nível | 5 | 10 | 20 | 30 | 50 | 75 | 100 | 150 | 200 |
|---|---|---|---|---|---|---|---|---|---|
| XP total | 520 | 1.620 | 5.320 | 11.020 | 28.420 | 61.420 | 106.920 | 235.420 | 413.920 |

Ritmo estimado ⚠ (estimativa, sem dados reais de jogadores):
* **Casual (~15 min/dia):** presença + ~5 fases + 1 diário + 1–2 desafios ≈ 200 XP/dia →
  nível 10 em ~1 semana, nível 30 em ~2 meses.
* **Dedicado (~1 h/dia):** ~25 fases, 5 diários, 3 desafios, conquistas ≈ 800–1.000 XP/dia →
  nível 50 em ~1 mês, nível 100 em ~4 meses, nível 200 em ~1 ano e meio.

## Patentes (76)

25 nomes × 3 graus (I, II, III) + **Massivo** no nível 200. Sobem rápido no começo (uma por nível
até o 6) e espaçam depois (nível = 1 + 198·(k/75)^1,35). Insígnia desenhada em código: escudo na
cor do grupo (bronze, prata, ouro, esmeralda, safira, roxo), pontos = posição no grupo, divisas = grau.

| Patente | Níveis (I / II / III) |
|---|---|
| Novato | 1 / 2 / 3 |
| Aprendiz | 4 / 5 / 6 |
| Curioso | 8 / 9 / 11 |
| Observador | 12 / 14 / 16 |
| Estudante | 18 / 20 / 22 |
| Pensador | 24 / 26 / 28 |
| Analista | 30 / 32 / 34 |
| Lógico | 37 / 39 / 41 |
| Tático | 44 / 46 / 48 |
| Estrategista | 51 / 53 / 56 |
| Engenhoso | 58 / 61 / 64 |
| Perspicaz | 66 / 69 / 72 |
| Sagaz | 75 / 77 / 80 |
| Brilhante | 83 / 86 / 89 |
| Erudito | 92 / 94 / 97 |
| Sábio | 100 / 103 / 106 |
| Mestre | 109 / 112 / 116 |
| Grão-mestre | 119 / 122 / 125 |
| Gênio | 128 / 131 / 134 |
| Visionário | 138 / 141 / 144 |
| Prodígio | 147 / 151 / 154 |
| Oráculo | 157 / 161 / 164 |
| Imortal | 168 / 171 / 174 |
| Mito | 178 / 181 / 185 |
| Titã | 188 / 192 / 195 |
| Massivo | 200 |

Prêmio ao chegar: novo grau 10 💎 · novo nome 25 💎 · Massivo 200 💎 (1.300 💎 no total, a maior
parte espalhada por meses). Nomes nos 9 idiomas em `ranks.dart` (⚠ FR/DE/IT/JA/KO/ZH sem revisão nativa).

## Calendário de presença

* Botão "Marcar presença de hoje" (ícone de calendário no Início, com marca quando há prêmio).
  Dá **2 💎 + 10 XP** por dia. Só funciona com internet (veja "Antifraude de data").
* **Baú da semana:** presença nos 7 dias de segunda a domingo → 20 💎 + 2 itens + 100 XP.
  Faltou um dia, o baú daquela semana fica fechado. Dá para abrir o da semana passada depois.
* **Baú do mês:** presença em todos os dias do mês → 80 💎 + 4 itens + 400 XP.
* Baú pronto balança; ao abrir, balança, a tampa sobe, brilha e mostra o prêmio.

## Desafios

* **Do dia (3):** um fácil, um médio, um difícil, iguais para todos (saem da data). Cada um dá
  XP (o difícil também dá 1 item); completar os 3 dá **+10 💎 + 60 XP**. Tipos: vencer N fases (em geral ou num jogo),
  com 3 estrelas, sem ajuda, diários de N jogos, partidas no Desafio QI ou em jogos de pontos,
  N jogos diferentes, ganhar N XP.
* **Do mês (4, sorteados de 10):** ex.: 100 fases, 25 diários, 3 desafios do dia em 12 dias,
  8 conquistas, presença em 20 dias, 6.000 XP, todos os 10 jogos. Cada um **20 💎 + 300 XP**;
  os 4 dão **+40 💎 + 2 itens + 500 XP**.
* Itens dados: os 5 que servem em mais jogos (revelar, desfazer, martelo, embaralhar, bomba).

## Quanto isso soma na economia

Jogador que faz tudo, todo dia, num mês de 30 dias:

| Fonte | 💎/mês | Itens/mês |
|---|---|---|
| Presença | 60 | — |
| Baús da semana (~4) | 80 | 8 |
| Baú do mês | 80 | 4 |
| Desafios do dia (3/dia + bônus) | 300 | 30 |
| Desafios do mês | 120 | 2 |
| **Total** | **~640 (~21/dia)** | **~44** |

Somado ao resto (veja o balanço 0.2.1 em `docs/economia.md`), o jogador muito assíduo chega
a ~40–45 💎/dia sem anúncios. Um casual que só marca presença e faz 1–2 desafios ganha ~3 💎/dia
e até 1 item. ⚠ Se itens ficarem fáceis demais, o primeiro ajuste é o item dos desafios do dia
(`dailyChallengeItems`) ou o bônus dos 3 (`dailyTrioPrize`).

## Antifraude de data

Pedido: não deixar ganhar prêmio mudando a data do celular.

* Presença, desafios (dia e mês) e bônus só são entregues depois de conferir a data pela
  internet (`TimeService`). Sem servidor próprio, a hora vem do cabeçalho `Date` de um HEAD em
  HTTPS para `google.com/generate_204` (reserva: `cloudflare.com`). O certificado HTTPS é
  conferido, então a data vem mesmo desses serviços.
* Se a data do aparelho for outra (dia diferente no horário de Brasília), o prêmio é recusado com o aviso para
  ligar data e hora automáticas. Sem internet, aviso para conectar.
* O progresso dos desafios é contado no dia do aparelho; se o relógio foi adiantado, o progresso
  cai num dia que a internet não confirma e não vira prêmio.

**Limites (sem servidor):** quem tem root ou modifica o APK pode instalar um certificado próprio
e falsificar a resposta, ou editar os dados salvos. Isso só se resolve com servidor (validar
prêmios lá). Para o jogador comum, mudar a data nas configurações não funciona mais.
O app passou a pedir a permissão INTERNET (permissão normal do Android, sem pergunta ao usuário).

## Onde mudar

* XP e níveis: `lib/core/progression/xp.dart`
* Patentes, nomes e prêmios: `lib/core/progression/ranks.dart`
* Desafios, prêmios de presença/baús: `lib/core/progression/challenges.dart`
* Serviço: `lib/core/services/progression_service.dart`, `lib/core/local/local_progression_service.dart`
* Hora confiável: `lib/core/services/time_service.dart`
* Telas: `lib/features/progression/` (calendário, baú, patentes)
