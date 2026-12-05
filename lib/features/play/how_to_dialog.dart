import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../../games/catalog.dart';
import '../game_art.dart';

/// Mostra o "Como jogar" na primeira vez de cada jogo. Os testes desligam
/// (test/flutter_test_config.dart) para não ter um diálogo em cada teste.
bool firstTimeHelpEnabled = true;

/// "Como jogar" com o desenho do jogo, texto grande e um botão grande:
/// pensado para crianças pequenas e pessoas idosas.
Future<void> showHowTo(BuildContext context, {required String gameId, required String text}) {
  final l = context.l10n;
  final game = gameById(gameId);
  return showDialog<void>(
    context: context,
    builder: (c) {
      final theme = Theme.of(c);
      return AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (game != null) GameArt(game: game, size: 120),
              const SizedBox(height: 16),
              Text(
                game?.name(c) ?? l.howToPlay,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(l.howToPlay, style: theme.textTheme.labelLarge),
              const SizedBox(height: 16),
              Text(text, style: theme.textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.4)),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: () => Navigator.pop(c),
              child: Text(l.gotIt, style: const TextStyle(fontSize: 18)),
            ),
          ),
        ],
      );
    },
  );
}

/// Abre o "Como jogar" se o jogador ainda não viu este jogo ([key] separa
/// modos especiais, ex.: "saida:cube").
Future<void> maybeShowFirstHowTo(
  BuildContext context, {
  required String gameId,
  required String text,
  String? key,
}) async {
  if (!firstTimeHelpEnabled) return;
  final settings = ServicesScope.read(context).settings;
  final id = key ?? gameId;
  if (settings.helpSeen(id)) return;
  await settings.setHelpSeen(id);
  if (!context.mounted) return;
  await showHowTo(context, gameId: gameId, text: text);
}
