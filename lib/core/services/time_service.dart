import 'network_time_stub.dart' if (dart.library.io) 'network_time_io.dart' as net;

/// Hora em que dá para confiar (não vem do relógio do aparelho).
///
/// Os prêmios do calendário e dos desafios só são entregues quando a data
/// é confirmada pela internet, para que mudar a data do celular não dê
/// prêmios de outros dias. Sem servidor próprio, a data vem do cabeçalho
/// `Date` de uma resposta HTTPS de um serviço grande (veja
/// docs/progressao.md, "Antifraude de data", para o limite disso). Com
/// servidor, uma versão online pede a hora a ele.
abstract interface class TimeService {
  /// Hora confirmada (UTC), ou `null` sem internet.
  Future<DateTime?> trustedNow();
}

/// Lê a hora do cabeçalho `Date` de endereços HTTPS conhecidos.
class NetworkTimeService implements TimeService {
  NetworkTimeService({this.urls = defaultUrls});

  /// Endereços pequenos e sempre no ar; o primeiro que responder vale.
  static const defaultUrls = [
    'https://www.google.com/generate_204',
    'https://www.cloudflare.com/cdn-cgi/trace',
  ];

  final List<String> urls;

  DateTime? _last;
  final Stopwatch _since = Stopwatch();

  @override
  Future<DateTime?> trustedNow() async {
    // Reaproveita a última resposta por alguns segundos (vários prêmios
    // seguidos não fazem várias consultas).
    if (_last != null && _since.elapsed < const Duration(seconds: 30)) {
      return _last!.add(_since.elapsed);
    }
    for (final u in urls) {
      final t = await net.fetchDateHeader(Uri.parse(u));
      if (t != null) {
        _last = t.toUtc();
        _since
          ..reset()
          ..start();
        return _last;
      }
    }
    return null;
  }
}

/// Hora fixa ou nula, para testes.
class FixedTimeService implements TimeService {
  FixedTimeService(this.now);
  DateTime? Function() now;

  @override
  Future<DateTime?> trustedNow() async => now()?.toUtc();
}
