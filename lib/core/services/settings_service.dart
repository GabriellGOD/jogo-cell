import 'package:material_ui/material_ui.dart';

/// Idiomas suportados, na ordem em que aparecem nas configurações.
const supportedLanguageCodes = [
  'pt', 'en', 'es', 'fr', 'de', 'it', 'ja', 'ko', 'zh',
];

abstract interface class SettingsService implements Listenable {
  /// `null` = seguir o idioma do aparelho.
  Locale? get locale;
  ThemeMode get themeMode;
  bool get sound;
  bool get haptics;

  Future<void> setLocale(Locale? locale);
  Future<void> setThemeMode(ThemeMode mode);
  Future<void> setSound(bool value);
  Future<void> setHaptics(bool value);

  /// Última opção (regra/tamanho) escolhida num jogo de pontuação.
  String? gameVariant(String gameId);
  Future<void> setGameVariant(String gameId, String variant);

  /// Inverte o sentido do giro dos tabuleiros 3D.
  bool get invertRotation;
  Future<void> setInvertRotation(bool value);

  /// Se o jogador já viu o "Como jogar" deste jogo/modo.
  bool helpSeen(String id);
  Future<void> setHelpSeen(String id);
}
