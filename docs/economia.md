# Economia de diamantes (MEL-010)

Moeda única: **diamantes (💎)**. Tudo é local e simulado até haver loja e servidor;
o extrato da carteira (`wallet.v1`) guarda cada entrada e saída para conferência futura.

## Entradas

| Fonte | Valor | Limite |
|---|---|---|
| Boas-vindas | 30 | uma vez |
| Desafio diário (por jogo) | 3, +1 por dia seguido naquele jogo, até 6 | 1 por jogo por dia |
| Fase múltipla de 10 da trilha (10, 20, 30…) | 5 | só na 1ª vez de cada fase |
| Novo recorde pessoal (Desafio QI ou jogo de pontuação) | 3 | 1 por jogo por dia |
| Anúncio com prêmio na loja | 5 | 5 por dia |
| Conquistas | bronze 10 · prata 25 · ouro 60 · diamante 150 · secreta 40 | uma vez cada (184 conquistas, 7.800 💎 no total) |
| Presença, baús, desafios do dia/mês, patentes | veja `docs/progressao.md` | presença e desafios só com data confirmada pela internet |

Antes o diário dava 5 → 10 por jogo; com 10 jogos isso chegava a 100 💎/dia só de diários,
o que tornava itens (15 💎) quase de graça. Agora o diário é a principal renda diária, mas
não a única, e o resto vem de jogar (fases, recordes, conquistas), não de repetir.

## Saídas

| Uso | Preço |
|---|---|
| Item especial | 15 |
| Dica (fora das grátis do diário) | 10 |
| Reviver | 1º por anúncio; depois 20, 40, 80… na mesma partida |
| Ícone de perfil comum / raro / épico | 40 / 100 / 250 |
| Ícones lendários e exclusivos | só por conquista |

## Ritmo esperado

* **Jogador casual (~15 min/dia):** 1–2 diários + algumas fases ≈ 10–15 💎/dia
  → um item por dia ou um ícone comum a cada 3–4 dias.
* **Jogador dedicado (~1 h/dia):** 4–6 diários, fases, um recorde, anúncios ≈ 45–60 💎/dia.
* **Longo prazo:** conquistas (7.800 💎), 118 ícones da loja (9.670 💎) e 23 ícones
  exclusivos + 15 títulos por conquista. Ninguém completa a coleção em poucas semanas.

Curto prazo: diário do dia, próxima fase múltipla de 10, próximo jogador a passar no ranking.
Médio: conquistas de prata/ouro, ícones raros, títulos. Longo: trilha inteira (diamante),
ícones lendários, "Lenda" (100 conquistas resgatadas).

## Onde mudar

* Diário: `lib/features/shop/daily_reward.dart`
* Itens, dica, reviver, anúncio: `lib/features/shop/items.dart`
* Fases, recordes, limite de anúncios, prêmios de conquista: `lib/core/rewards/economy.dart`
* Preço dos ícones: `lib/core/rewards/avatars.dart` (`avatarPrice`)
* Metas de pontos/tempo (ranking de demonstração e conquistas): `lib/core/rewards/pars.dart`
