import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/l10n.dart';
import '../../core/backup/backup_files.dart';
import '../../core/backup/progress_backup.dart';
import '../../core/services/services.dart';

/// Exportar/Importar o arquivo de progresso (offline).
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key, this.files = const BackupFiles()});

  final BackupFiles files;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;

  KeyValueStore get _kv => ServicesScope.read(context).storage!;

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on PlatformException {
      if (mounted) _toast(context.l10n.backupError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() => _run(() async {
    final l = context.l10n;
    final now = DateTime.now();
    final text = ProgressBackup.export(_kv, now: now);
    final saved = await widget.files.save(ProgressBackup.fileName(now), text);
    if (!mounted) return;
    if (saved == null) {
      await _showCopyDialog(text);
    } else if (saved) {
      _toast(l.backupExported);
    }
  });

  Future<void> _import() => _run(() async {
    final l = context.l10n;
    var text = await widget.files.open();
    if (!mounted) return;
    if (text == BackupFiles.unsupported) text = await _showPasteDialog();
    if (text == null || !mounted) return;
    final BackupContents contents;
    try {
      contents = ProgressBackup.parse(text);
    } on BackupFormatException catch (e) {
      _toast(e.reason == 'version' ? l.backupNewer : l.backupInvalid);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.backupImportConfirmTitle),
        content: Text(l.backupImportConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.backupImportAction)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ProgressBackup.restore(_kv, contents);
    if (!mounted) return;
    await HubApp.reload(context, message: l.backupImported);
  });

  Future<void> _undo() => _run(() async {
    final l = context.l10n;
    if (!await ProgressBackup.undoImport(_kv) || !mounted) return;
    await HubApp.reload(context, message: l.backupUndone);
  });

  Future<void> _showCopyDialog(String text) {
    final l = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.backupCopyTitle),
        content: Text(l.backupCopyText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          FilledButton.icon(
            icon: const Icon(Icons.copy),
            label: Text(l.backupCopy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (c.mounted) Navigator.pop(c);
              if (mounted) _toast(l.backupCopied);
            },
          ),
        ],
      ),
    );
  }

  Future<String?> _showPasteDialog() {
    final l = context.l10n;
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.backupPasteTitle),
        content: TextField(controller: controller, maxLines: 4, minLines: 2),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(c, controller.text),
            child: Text(l.backupImportAction),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final canUndo =
        ServicesScope.of(context).storage?.getString(ProgressBackup.beforeImportKey) != null;
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsBackup)),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(l.backupIntro, style: theme.textTheme.bodyMedium),
            ),
            ListTile(
              key: const Key('backup-export'),
              leading: const Icon(Icons.upload_file_outlined),
              title: Text(l.backupExport),
              subtitle: Text(l.backupExportSub),
              onTap: _export,
            ),
            ListTile(
              key: const Key('backup-import'),
              leading: const Icon(Icons.download_outlined),
              title: Text(l.backupImport),
              subtitle: Text(l.backupImportSub),
              onTap: _import,
            ),
            if (canUndo)
              ListTile(
                key: const Key('backup-undo'),
                leading: const Icon(Icons.undo),
                title: Text(l.backupUndo),
                subtitle: Text(l.backupUndoSub),
                onTap: _undo,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l.backupOnlineNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
