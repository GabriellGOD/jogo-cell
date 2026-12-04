import 'package:flutter/services.dart';

import '../services/settings_service.dart';
import '../services/sound_service.dart';

export '../services/sound_service.dart' show Sfx;

/// Som e vibração de uma jogada, respeitando os ajustes do jogador.
class GameFeedback {
  const GameFeedback({required this.sound, required this.settings});

  /// Sem som e sem vibração (testes).
  static const GameFeedback none = GameFeedback(sound: SilentSound(), settings: null);

  final SoundService sound;
  final SettingsService? settings;

  void call(Sfx sfx) {
    final s = settings;
    if (s == null) return;
    if (s.sound) sound.play(sfx);
    if (s.haptics) {
      switch (sfx) {
        case Sfx.error:
          HapticFeedback.mediumImpact();
        case Sfx.win:
          HapticFeedback.lightImpact();
        case Sfx.fail:
          HapticFeedback.heavyImpact();
        case Sfx.tap || Sfx.link || Sfx.exit:
          HapticFeedback.selectionClick();
      }
    }
  }
}
