import 'package:material_ui/material_ui.dart';

import '../services/settings_service.dart';
import '../storage/key_value_store.dart';

class LocalSettingsService extends ChangeNotifier implements SettingsService {
  LocalSettingsService._(this._store, Map<String, Object?> j)
    : _locale = j['locale'] is String ? Locale(j['locale'] as String) : null,
      _themeMode = ThemeMode.values.asNameMap()[j['theme']] ?? ThemeMode.system,
      _sound = (j['sound'] as bool?) ?? true,
      _haptics = (j['haptics'] as bool?) ?? true,
      _invertRotation = (j['invertRotation'] as bool?) ?? false,
      _variants = {
        if (j['variants'] case final Map<String, Object?> m)
          for (final e in m.entries)
            if (e.value is String) e.key: e.value as String,
      },
      _helpSeen = {
        if (j['helpSeen'] case final List<Object?> l)
          for (final e in l)
            if (e is String) e,
      };

  static const _key = 'settings.v1';
  final KeyValueStore _store;
  Locale? _locale;
  ThemeMode _themeMode;
  bool _sound;
  bool _haptics;
  bool _invertRotation;
  final Map<String, String> _variants;
  final Set<String> _helpSeen;

  static LocalSettingsService load(KeyValueStore store) {
    final j = store.getJson(_key);
    return LocalSettingsService._(store, j is Map<String, Object?> ? j : {});
  }

  @override
  Locale? get locale => _locale;
  @override
  ThemeMode get themeMode => _themeMode;
  @override
  bool get sound => _sound;
  @override
  bool get haptics => _haptics;

  Future<void> _save() async {
    await _store.setJson(_key, {
      'locale': _locale?.languageCode,
      'theme': _themeMode.name,
      'sound': _sound,
      'haptics': _haptics,
      'variants': _variants,
      'helpSeen': _helpSeen.toList(),
      'invertRotation': _invertRotation,
    });
    notifyListeners();
  }

  @override
  Future<void> setLocale(Locale? locale) {
    _locale = locale;
    return _save();
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    return _save();
  }

  @override
  Future<void> setSound(bool value) {
    _sound = value;
    return _save();
  }

  @override
  String? gameVariant(String gameId) => _variants[gameId];

  @override
  Future<void> setGameVariant(String gameId, String variant) {
    _variants[gameId] = variant;
    return _save();
  }

  @override
  bool get invertRotation => _invertRotation;

  @override
  Future<void> setInvertRotation(bool value) {
    _invertRotation = value;
    return _save();
  }

  @override
  bool helpSeen(String id) => _helpSeen.contains(id);

  @override
  Future<void> setHelpSeen(String id) {
    _helpSeen.add(id);
    return _save();
  }

  @override
  Future<void> setHaptics(bool value) {
    _haptics = value;
    return _save();
  }
}
