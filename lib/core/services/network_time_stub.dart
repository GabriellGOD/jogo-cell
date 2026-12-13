/// Versão web (só usada para capturas de tela em desenvolvimento): o
/// navegador não deixa ler o cabeçalho `Date` de outro site, então usa o
/// relógio local.
Future<DateTime?> fetchDateHeader(Uri url) async => DateTime.now().toUtc();
