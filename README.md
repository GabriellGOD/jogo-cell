# Jogo Cell: hub de jogos casuais

Etapa 2 do plano: a plataforma básica, em Flutter, funcionando 100% offline e sem servidor.
O nome "Jogo Cell" é provisório (chave `appTitle` nos arquivos de idioma).

## Como rodar

```bash
flutter pub get
flutter test            # 25 testes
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
  games/catalog.dart         registro de jogos (todos "em breve" nesta etapa)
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
