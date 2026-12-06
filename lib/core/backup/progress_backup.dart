import 'dart:convert';

import '../storage/key_value_store.dart';

/// Arquivo de progresso: exporta e importa TUDO o que o app guarda no
/// aparelho (conquistas, diamantes, ícones, recordes, estatísticas, fases,
/// configurações, partidas salvas). Funciona offline.
///
/// Formato (texto):
/// ```
/// MASSIVE-IQ-BACKUP 1
/// <base64 do JSON {"v":1,"at":"…","data":{chave: valor}}>
/// <crc32 em hex>
/// ```
/// O base64 e o CRC só evitam edição casual e arquivo corrompido; não são
/// proteção forte. Antifraude de verdade (e a regra de um só celular por
/// progresso) fica com o servidor, quando existir.
class ProgressBackup {
  ProgressBackup._();

  static const header = 'MASSIVE-IQ-BACKUP 1';
  static const formatVersion = 1;

  /// Chaves internas do próprio backup; nunca vão para o arquivo.
  static const internalPrefix = 'backup.';

  /// Cópia automática do progresso de antes da última importação.
  static const beforeImportKey = 'backup.before-import.v1';

  static const _salt = 'massive-iq/backup/v1';

  static Map<String, String> snapshot(KeyValueStore kv) => {
    for (final k in kv.keys.toList()..sort())
      if (!k.startsWith(internalPrefix) && kv.getString(k) != null) k: kv.getString(k)!,
  };

  static String export(KeyValueStore kv, {DateTime? now}) {
    final json = jsonEncode({
      'v': formatVersion,
      'at': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'data': snapshot(kv),
    });
    final body = base64.encode(utf8.encode(json));
    return '$header\n$body\n${_crcHex(body)}\n';
  }

  /// Lê o arquivo. Lança [BackupFormatException] se não for válido.
  static BackupContents parse(String text) {
    final lines = text
        .replaceAll('\r', '')
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length != 3 || lines[0] != header) {
      throw const BackupFormatException('header');
    }
    final body = lines[1];
    if (_crcHex(body) != lines[2].toLowerCase()) {
      throw const BackupFormatException('checksum');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(base64.decode(body)));
    } on FormatException {
      throw const BackupFormatException('body');
    }
    if (decoded is! Map || decoded['data'] is! Map) {
      throw const BackupFormatException('body');
    }
    final v = decoded['v'];
    if (v is! int || v > formatVersion) throw const BackupFormatException('version');
    final data = <String, String>{};
    for (final e in (decoded['data'] as Map).entries) {
      if (e.key is String && e.value is String && !(e.key as String).startsWith(internalPrefix)) {
        data[e.key as String] = e.value as String;
      }
    }
    return BackupContents(data: data, exportedAt: DateTime.tryParse('${decoded['at']}'));
  }

  /// Troca todo o progresso do aparelho pelo do arquivo. Antes, guarda o
  /// progresso atual em [beforeImportKey] para dar para desfazer.
  static Future<void> restore(KeyValueStore kv, BackupContents contents) async {
    await kv.setString(beforeImportKey, export(kv));
    for (final k in kv.keys.toList()) {
      if (!k.startsWith(internalPrefix) && !contents.data.containsKey(k)) await kv.remove(k);
    }
    for (final e in contents.data.entries) {
      await kv.setString(e.key, e.value);
    }
  }

  /// Volta ao progresso de antes da última importação, se houver.
  static Future<bool> undoImport(KeyValueStore kv) async {
    final raw = kv.getString(beforeImportKey);
    if (raw == null) return false;
    final contents = parse(raw);
    for (final k in kv.keys.toList()) {
      if (!k.startsWith(internalPrefix) && !contents.data.containsKey(k)) await kv.remove(k);
    }
    for (final e in contents.data.entries) {
      await kv.setString(e.key, e.value);
    }
    await kv.remove(beforeImportKey);
    return true;
  }

  static String fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'massive-iq-progresso-${now.year}-${two(now.month)}-${two(now.day)}.txt';
  }

  static String _crcHex(String body) =>
      _crc32(utf8.encode('$_salt|$body')).toRadixString(16).padLeft(8, '0');

  static final List<int> _table = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
    }
    return c;
  });

  static int _crc32(List<int> bytes) {
    var crc = 0xFFFFFFFF;
    for (final b in bytes) {
      crc = _table[(crc ^ b) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }
}

class BackupContents {
  const BackupContents({required this.data, this.exportedAt});

  final Map<String, String> data;
  final DateTime? exportedAt;
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.reason);

  /// header | checksum | body | version
  final String reason;

  @override
  String toString() => 'BackupFormatException($reason)';
}
