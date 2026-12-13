# Economia de diamantes (MEL-010)

Moeda única: **diamantes (💎)**. Tudo é local e simulado até haver loja e servidor;
o extrato da carteira (`wallet.v1`) guarda cada entrada e saída para conferência futura.

## Entradas

| Fonte | Valor | Limite |
|---|---|---|
| Boas-vindas | 30 | uma vez |
| Desafio diário (por jogo) | 2, +1 por dia seguido naquele jogo, até 4 | 1 por jogo por dia |
| Dobrar o prêmio do diário com anúncio | +2 a +4 (o mesmo valor) | 1 por jogo por dia |
| Fase múltipla de 10 da trilha (10, 20, 30…) | 5 | só na 1ª vez de cada fase |
| Novo recorde pessoal (Desafio QI ou jogo de pontuação) | 3 | 1 por jogo por dia |
| Anúncio com prêmio na loja | 5 | 5 por dia |
| Conquistas | bronze 10 · prata 25 · ouro 60 · diamante 150 · secreta 40 | uma vez cada (184 conquistas, 7.800 💎 no total) |
| Presença, baús, desafios do dia/mês, patentes | veja `docs/progressao.md` | presença e desafios só com data confirmada pela internet |

Histórico: o diário dava 5 → 10 por jogo (até 100 💎/dia), depois 3 → 6 (até 60 💎/dia).
Na versão 0.2.1 caiu para 2 → 4 (até 40 💎/dia com os 10 jogos), e o jogador pode **dobrar
com um anúncio**. Assim a renda grátis continua motivando, mas quem quer mais vê anúncio ou compra.

## Saídas

| Uso | Preço |
|---|---|
| Item especial | 15 |
| Dica (fora das grátis do diário) | 10 |
| Reviver | 1º da partida por anúncio; depois 1, 2, 4, 8, 16… 💎 (dobra a cada uso, sem limite) |
| Ícone de perfil comum / raro / épico | 40 / 100 / 250 |
| Ícones lendários e exclusivos | só por conquista |

## Balanço 0.2.1 (13/12)

Objetivo: no futuro haverá compras reais e anúncios com prêmio. O que é grátis precisa motivar
sem tornar desnecessário ver anúncio ou comprar.

| Mudança | Antes | Agora | Por quê |
|---|---|---|---|
| Reviver | 1º anúncio; 20, 40, 80, 160, 320 💎 | 1º anúncio; 1, 2, 4, 8, 16… 💎 | Pedido do Gabriel: começar barato e dobrar sem limite. Os primeiros saem quase de graça; correr muito longe fica caro. |
| Diário por jogo | 3 → 6 💎 | 2 → 4 💎 | Era a maior renda grátis (até 60 💎/dia). |
| Dobrar diário | — | anúncio dá o mesmo valor de novo | Novo lugar de anúncio opcional, na hora em que o jogador está feliz. |
| Itens dos desafios do dia | 1 por desafio (3/dia, ~90/mês) | só o difícil (1/dia, ~30/mês) | Item grátis demais tornava a compra (15 💎) inútil. |
| Desafio do mês | 30 💎 cada, +60 pelos 4 | 20 💎 cada, +40 pelos 4 | Corte leve (180 → 120 💎/mês). |

Sem mudança: boas-vindas 30, presença 2/dia, baús (20 e 80), bônus dos 3 desafios do dia (10),
fase múltipla de 10 (5), recorde (3), conquistas, patentes, anúncio da loja (5 💎, 5 por dia),
preços (item 15, dica 10, ícones 40/100/250) e pacotes (100 / 550 / 1.200 💎).

## Ritmo esperado ⚠ (estimativa, sem dados reais)

| Perfil | Grátis sem anúncio | Com anúncios (loja + dobrar) | Antes (grátis) |
|---|---|---|---|
| Casual (~15 min/dia) | ≈ 7–10 💎/dia | ≈ 20–35 💎/dia | ≈ 10–15 |
| Dedicado (~1 h/dia) | ≈ 40–45 💎/dia | ≈ 80–90 💎/dia | ≈ 70–80 |

Gasto típico do dedicado: 2–3 dicas (20–30 💎), 1–2 itens (15–30 💎) e revivers no Desafio QI
(cada partida que vai até o 4º reviver custa 1+2+4 = 7 💎; até o 6º, 31 💎). Sem anúncio ou
compra, ele fica no limite; com anúncios, sobra. O pacote de 100 💎 (R$ 4,90) equivale a
~2–3 dias de jogo grátis de um dedicado.

* **Longo prazo:** conquistas (7.800 💎), 118 ícones da loja (9.670 💎) e 23 ícones
  exclusivos + 15 títulos por conquista. Ninguém completa a coleção em poucas semanas.

Primeiros ajustes se os números reais mostrarem excesso: `dailyRewardMax`, `dailyTrioPrize`,
`adDiamonds`. Se faltar: `adsPerDay` ou um pacote pequeno de entrada na loja.

Curto prazo: diário do dia, próxima fase múltipla de 10, próximo jogador a passar no ranking.
Médio: conquistas de prata/ouro, ícones raros, títulos. Longo: trilha inteira (diamante),
ícones lendários, "Lenda" (100 conquistas resgatadas).

## Onde mudar

* Diário e dobrar com anúncio: `lib/features/shop/daily_reward.dart`
* Itens, dica, reviver, anúncio: `lib/features/shop/items.dart`
* Desafios do dia/mês: `lib/core/progression/challenges.dart`
* Fases, recordes, limite de anúncios, prêmios de conquista: `lib/core/rewards/economy.dart`
* Preço dos ícones: `lib/core/rewards/avatars.dart` (`avatarPrice`)
* Metas de pontos/tempo (ranking de demonstração e conquistas): `lib/core/rewards/pars.dart`
