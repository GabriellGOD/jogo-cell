import 'package:material_ui/material_ui.dart';

import '../core/games/game_types.dart';
import '../core/nickname/nickname_policy.dart';
import '../l10n/gen/app_localizations.dart';

export '../l10n/gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Nomes de idiomas no próprio idioma (autônimos). Não são traduzidos de
/// propósito: quem procura "日本語" num menu em português precisa achá-lo.
const languageAutonyms = {
  'pt': 'Português (Brasil)',
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'de': 'Deutsch',
  'it': 'Italiano',
  'ja': '日本語',
  'ko': '한국어',
  'zh': '简体中文',
};

extension DifficultyText on Difficulty {
  String label(AppLocalizations l) => switch (this) {
        Difficulty.easy => l.difficultyEasy,
        Difficulty.medium => l.difficultyMedium,
        Difficulty.hard => l.difficultyHard,
        Difficulty.extreme => l.difficultyExtreme,
        Difficulty.competitive => l.difficultyCompetitive,
      };
}

extension ModeText on GameMode {
  String label(AppLocalizations l) => switch (this) {
        GameMode.campaign => l.modeCampaign,
        GameMode.endless => l.modeEndless,
        GameMode.daily => l.modeDaily,
      };

  /// [levels]: fases da trilha do jogo (Soma tem menos).
  String description(AppLocalizations l, {int levels = trailLength}) => switch (this) {
        GameMode.campaign => l.modeCampaignDesc(levels),
        GameMode.endless => l.modeEndlessDesc,
        GameMode.daily => l.modeDailyDesc,
      };

  IconData get icon => switch (this) {
        GameMode.campaign => Icons.flag_outlined,
        GameMode.endless => Icons.all_inclusive,
        GameMode.daily => Icons.today_outlined,
      };
}

extension NicknameProblemText on NicknameProblem {
  String label(AppLocalizations l) => switch (this) {
        NicknameProblem.tooShort => l.nicknameErrorTooShort,
        NicknameProblem.tooLong => l.nicknameErrorTooLong,
        NicknameProblem.invalidCharacters => l.nicknameErrorInvalidChars,
        NicknameProblem.mixedScripts => l.nicknameErrorMixedScripts,
        NicknameProblem.reserved => l.nicknameErrorReserved,
        NicknameProblem.offensive => l.nicknameErrorOffensive,
      };
}
