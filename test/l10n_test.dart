import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Garante as regras de internacionalização do projeto.
void main() {
  final dir = Directory('lib/l10n');
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.arb')).toList();

  Map<String, dynamic> read(File f) => jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  Set<String> keysOf(Map<String, dynamic> m) =>
      m.keys.where((k) => !k.startsWith('@')).toSet();

  test('existem os 9 idiomas iniciais', () {
    final codes = files.map((f) => RegExp(r'app_(\w+)\.arb').firstMatch(f.path)!.group(1)).toSet();
    expect(codes, {'pt', 'en', 'es', 'fr', 'de', 'it', 'ja', 'ko', 'zh'});
  });

  test('todo idioma tem todas as chaves do inglês, sem texto vazio', () {
    final template = keysOf(read(File('lib/l10n/app_en.arb')));
    for (final f in files) {
      final m = read(f);
      expect(keysOf(m), template, reason: f.path);
      for (final k in template) {
        expect((m[k] as String).trim(), isNotEmpty, reason: '${f.path}: $k');
      }
    }
  });

  test('placeholders iguais em todos os idiomas', () {
    final en = read(File('lib/l10n/app_en.arb'));
    final ph = RegExp(r'\{(\w+)[,}]');
    for (final f in files) {
      final m = read(f);
      for (final k in keysOf(en)) {
        final want = ph.allMatches(en[k] as String).map((x) => x.group(1)).toSet();
        final got = ph.allMatches(m[k] as String).map((x) => x.group(1)).toSet();
        expect(got.containsAll(want..remove('other')..remove('one')), isTrue,
            reason: '${f.path}: $k');
      }
    }
  });

  test('nenhum texto de interface escrito direto no código das telas', () {
    // Procura Text('...') ou Text("...") com letras dentro.
    final literal = RegExp(r'''Text\(\s*['"][^'"$]*\p{L}''', unicode: true);
    final offenders = <String>[];
    for (final f in Directory('lib/features').listSync(recursive: true).whereType<File>()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (literal.hasMatch(lines[i])) offenders.add('${f.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
