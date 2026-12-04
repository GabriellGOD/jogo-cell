import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/local/local_settings_service.dart';
import 'package:jogo_cell/core/play/feedback.dart';
import 'package:jogo_cell/core/services/sound_service.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';

class _Recorder implements SoundService {
  final played = <Sfx>[];
  @override
  void play(Sfx sfx) => played.add(sfx);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('som respeita o ajuste "Som"', () async {
    final settings = LocalSettingsService.load(MemoryStore());
    final rec = _Recorder();
    final fb = GameFeedback(sound: rec, settings: settings);
    await settings.setHaptics(false);
    fb(Sfx.link);
    expect(rec.played, [Sfx.link]);
    await settings.setSound(false);
    fb(Sfx.win);
    expect(rec.played, [Sfx.link]);
  });

  test('sem ajustes, nada toca', () {
    GameFeedback.none(Sfx.error); // não lança
  });
}
