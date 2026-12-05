import '../services/saved_game_service.dart';
import '../storage/key_value_store.dart';

class LocalSavedGameService implements SavedGameService {
  LocalSavedGameService(this._store);

  final KeyValueStore _store;

  static String _key(String slot) => 'saved.v1.$slot';

  @override
  Map<String, Object?>? load(String slot) {
    final j = _store.getJson(_key(slot));
    return j is Map<String, Object?> ? j : null;
  }

  @override
  Future<void> save(String slot, Map<String, Object?> data) => _store.setJson(_key(slot), data);

  @override
  Future<void> clear(String slot) => _store.remove(_key(slot));
}
