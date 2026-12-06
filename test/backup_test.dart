import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/app/shell.dart';
import 'package:jogo_cell/core/backup/backup_files.dart';
import 'package:jogo_cell/core/backup/progress_backup.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/features/backup/backup_screen.dart';
import 'package:material_ui/material_ui.dart';

class _FakeFiles extends BackupFiles {
  _FakeFiles({this.toOpen});
  String? saved;
  String? toOpen;

  @override
  Future<bool?> save(String name, String content) async {
    saved = content;
    return true;
  }

  @override
  Future<String?> open() async => toOpen;
}

void main() {
  group('ProgressBackup', () {
    test('exporta e importa todas as chaves, inclusive novas (rewards.v1)', () async {
      final a = MemoryStore()
        ..data['wallet.v1'] = '{"diamonds":123}'
        ..data['rewards.v1'] = '{"icon":"fox"}'
        ..data['progress.levels.v1'] = '{"trama:1":3}'
        ..data['backup.before-import.v1'] = 'interno';
      final text = ProgressBackup.export(a, now: DateTime.utc(2026, 12, 6));
      final c = ProgressBackup.parse(text);
      expect(c.data.keys, unorderedEquals(['wallet.v1', 'rewards.v1', 'progress.levels.v1']));
      expect(c.exportedAt, DateTime.utc(2026, 12, 6));

      final b = MemoryStore()
        ..data['wallet.v1'] = '{"diamonds":30}'
        ..data['so.aqui'] = 'x';
      await ProgressBackup.restore(b, c);
      expect(b.data['wallet.v1'], '{"diamonds":123}');
      expect(b.data['rewards.v1'], '{"icon":"fox"}');
      expect(b.data.containsKey('so.aqui'), isFalse);

      // Dá para desfazer.
      expect(await ProgressBackup.undoImport(b), isTrue);
      expect(b.data['wallet.v1'], '{"diamonds":30}');
      expect(b.data['so.aqui'], 'x');
      expect(b.data.containsKey('rewards.v1'), isFalse);
      expect(b.data.containsKey(ProgressBackup.beforeImportKey), isFalse);
    });

    test('recusa arquivo editado, corrompido ou de versão mais nova', () {
      final kv = MemoryStore()..data['wallet.v1'] = '{"diamonds":5}';
      final lines = ProgressBackup.export(kv).trim().split('\n');
      final body = lines[1];
      final tampered = body.substring(0, 10) + (body[10] == 'A' ? 'B' : 'A') + body.substring(11);
      expect(
        () => ProgressBackup.parse('${lines[0]}\n$tampered\n${lines[2]}'),
        throwsA(isA<BackupFormatException>().having((e) => e.reason, 'reason', 'checksum')),
      );
      expect(() => ProgressBackup.parse('qualquer coisa'), throwsA(isA<BackupFormatException>()));
      expect(() => ProgressBackup.parse(''), throwsA(isA<BackupFormatException>()));
      // Aceita quebras de linha do Windows e espaços.
      expect(
        ProgressBackup.parse('  ${lines.join('\r\n')}\r\n').data['wallet.v1'],
        '{"diamonds":5}',
      );
    });
  });

  test('dado corrompido é guardado à parte em vez de sumir', () {
    final kv = MemoryStore()..data['wallet.v1'] = '{"diamonds":5';
    expect(kv.getJson('wallet.v1'), isNull);
    expect(kv.data['backup.corrupt.wallet.v1'], '{"diamonds":5');
    expect(ProgressBackup.snapshot(kv).keys, ['wallet.v1']);
  });

  testWidgets('importar pelo app restaura diamantes e recarrega os serviços', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    // Celular antigo: 30 de boas-vindas + 70.
    final oldPhone = await Services.local(store: MemoryStore());
    await oldPhone.identity.claim('Gabriel');
    await oldPhone.wallet.addDiamonds(70, reason: 'teste');
    final files = _FakeFiles();

    await tester.pumpWidget(HubApp(services: oldPhone));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => BackupScreen(files: files)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-export')));
    await tester.pumpAndSettle();
    expect(find.text('Arquivo salvo'), findsOneWidget);
    expect(files.saved, startsWith(ProgressBackup.header));

    // Celular novo (reinstalado): progresso zerado.
    final newPhone = await Services.local(store: MemoryStore());
    await newPhone.identity.claim('Outro');
    expect(newPhone.wallet.diamonds, 30);
    final files2 = _FakeFiles(toOpen: files.saved);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(HubApp(services: newPhone));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => BackupScreen(files: files2)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-import')));
    await tester.pumpAndSettle();
    expect(find.text('Importar progresso?'), findsOneWidget);
    await tester.tap(find.text('Importar'));
    await tester.pumpAndSettle();

    expect(find.text('Progresso restaurado'), findsOneWidget);
    final now = ServicesScope.of(tester.element(find.byType(AppShell)));
    expect(now.wallet.diamonds, 100);
    expect(now.identity.profile.nickname, 'Gabriel');
  });

  testWidgets('arquivo inválido não mexe no progresso', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final kv = MemoryStore();
    final s = await Services.local(store: kv);
    await s.identity.claim('Gabriel');
    final before = Map.of(kv.data);
    await tester.pumpWidget(HubApp(services: s));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => BackupScreen(files: _FakeFiles(toOpen: 'lixo')),
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-import')));
    await tester.pumpAndSettle();
    expect(find.text('Arquivo inválido ou corrompido'), findsOneWidget);
    expect(kv.data, before);
  });
}
