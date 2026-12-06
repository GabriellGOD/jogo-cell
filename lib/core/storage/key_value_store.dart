import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Armazenamento local simples. Toda a persistência passa por aqui, então
/// trocar por SQLite (quando a campanha tiver centenas de registros) não
/// muda nenhum serviço.
abstract interface class KeyValueStore {
  String? getString(String key);

  /// Todas as chaves guardadas (para backup/exportação).
  Set<String> get keys;

  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

extension JsonStore on KeyValueStore {
  Object? getJson(String key) {
    final raw = getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      // Dado corrompido: trata como ausente, nunca derruba o app. Guarda o
      // original à parte antes que a próxima gravação o substitua, para dar
      // para recuperar à mão (fica fora do arquivo de backup).
      final keep = 'backup.corrupt.$key';
      if (getString(keep) == null) setString(keep, raw);
      return null;
    }
  }

  Future<void> setJson(String key, Object? value) => setString(key, jsonEncode(value));
}

class SharedPrefsStore implements KeyValueStore {
  SharedPrefsStore._(this._prefs);
  final SharedPreferencesWithCache _prefs;

  static Future<SharedPrefsStore> open() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    return SharedPrefsStore._(prefs);
  }

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Set<String> get keys => _prefs.keys;

  @override
  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Usado nos testes.
class MemoryStore implements KeyValueStore {
  final Map<String, String> data = {};

  @override
  String? getString(String key) => data[key];

  @override
  Set<String> get keys => data.keys.toSet();

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}
