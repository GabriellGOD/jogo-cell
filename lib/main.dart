import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/local/audio_sound_service.dart';
import 'core/games/game_types.dart';
import 'core/services/services.dart';
import 'games/catalog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await Services.local(
    sound: AudioSoundService(),
    trailLengthOf: (id) => gameById(id)?.manifest.levels ?? trailLength,
  );
  runApp(HubApp(services: services));
}
