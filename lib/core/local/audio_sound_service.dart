import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../services/sound_service.dart';

/// Sons com o audioplayers, em modo de baixa latência. Cada efeito tem um
/// player já carregado. Não pede foco de áudio: a música de outro app
/// continua tocando por baixo.
class AudioSoundService implements SoundService {
  AudioSoundService() {
    unawaited(_load());
  }

  final Map<Sfx, AudioPlayer> _players = {};

  Future<void> _load() async {
    try {
      await AudioPlayer.global.setAudioContext(
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build());
      for (final s in Sfx.values) {
        final p = AudioPlayer();
        await p.setPlayerMode(PlayerMode.lowLatency);
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setSource(AssetSource('sfx/${s.name}.wav'));
        _players[s] = p;
      }
    } catch (_) {
      // Sem áudio no aparelho: o jogo segue em silêncio.
    }
  }

  @override
  void play(Sfx sfx) {
    final p = _players[sfx];
    if (p == null) return;
    unawaited(() async {
      try {
        await p.stop();
        await p.resume();
      } catch (_) {}
    }());
  }
}
