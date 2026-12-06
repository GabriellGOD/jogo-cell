import 'package:flutter/services.dart';

/// Salva/abre o arquivo de progresso pelo seletor de arquivos do aparelho.
/// Onde não há seletor (iOS por enquanto, web, testes), devolve
/// [BackupFiles.unsupported] e a tela usa copiar/colar.
class BackupFiles {
  const BackupFiles();

  static const _channel = MethodChannel('massive_iq/backup_files');
  static const unsupported = '\u0000unsupported';

  /// true = salvo; false = cancelado; null = sem seletor neste aparelho.
  Future<bool?> save(String name, String content) async {
    try {
      final r = await _channel.invokeMethod<String>('save', {'name': name, 'content': content});
      return r != null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Texto do arquivo; null = cancelado; [unsupported] = sem seletor.
  Future<String?> open() async {
    try {
      return await _channel.invokeMethod<String>('open');
    } on MissingPluginException {
      return unsupported;
    }
  }
}
