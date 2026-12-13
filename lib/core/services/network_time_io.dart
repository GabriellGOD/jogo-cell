import 'dart:io';

/// Faz um HEAD e lê o cabeçalho `Date` (HTTPS: o certificado é conferido,
/// então a resposta vem mesmo daquele serviço).
Future<DateTime?> fetchDateHeader(Uri url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    final req = await client.headUrl(url).timeout(const Duration(seconds: 5));
    final res = await req.close().timeout(const Duration(seconds: 5));
    await res.drain<void>();
    final raw = res.headers.value(HttpHeaders.dateHeader);
    return raw == null ? null : HttpDate.parse(raw);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
