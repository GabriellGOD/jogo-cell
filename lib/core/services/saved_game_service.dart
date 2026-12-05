/// Partidas em andamento, para continuar de onde o jogador parou.
///
/// Cada jogo guarda o mínimo para reconstruir a partida: seed, variante e
/// as jogadas (o replay). Ao abrir de novo, a partida é refeita jogada por
/// jogada, então o estado salvo é sempre um estado válido do jogo.
abstract interface class SavedGameService {
  /// Partida salva em [slot] (ex.: "funde:endless"), ou `null`.
  Map<String, Object?>? load(String slot);
  Future<void> save(String slot, Map<String, Object?> data);
  Future<void> clear(String slot);
}
