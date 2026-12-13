import 'dart:io';

/// Faz um HEAD e lê o cabeçalho `Date` (HTTPS: o certificado é conferido,
/// então a resposta vem mesmo daquele serviço).
Future<DateTime?> fetchDateHeader(Uri url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
  try {
    // Limite total por endereço: rede ruim não deixa o "Conferindo a
    // data…" parado por muito tempo.
    return await () async {
      final req = await client.headUrl(url);
      final res = await req.close();
      await res.drain<void>();
      final raw = res.headers.value(HttpHeaders.dateHeader);
      return raw == null ? null : HttpDate.parse(raw);
    }().timeout(const Duration(seconds: 6));
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
