import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../nickname/nickname_policy.dart';
import '../services/identity_service.dart';
import '../storage/key_value_store.dart';

/// Identidade guardada só neste aparelho.
///
/// O nickname é validado com as mesmas regras que o servidor usará, mas a
/// unicidade global só poderá ser garantida quando houver servidor. Por isso
/// o perfil guarda `nicknameConfirmedOnline = false`.
class LocalIdentityService extends ChangeNotifier implements IdentityService {
  LocalIdentityService._(this._store, this._profile, this._policy);

  static const _key = 'identity.v1';

  final KeyValueStore _store;
  final NicknamePolicy _policy;
  PlayerProfile _profile;

  static LocalIdentityService load(KeyValueStore store,
      {NicknamePolicy policy = const NicknamePolicy()}) {
    final json = store.getJson(_key);
    PlayerProfile profile;
    if (json is Map<String, Object?>) {
      profile = PlayerProfile.fromJson(json);
    } else {
      profile = PlayerProfile(id: newUuidV4(), createdAt: DateTime.now());
      store.setJson(_key, profile.toJson());
    }
    return LocalIdentityService._(store, profile, policy);
  }

  @override
  PlayerProfile get profile => _profile;

  @override
  bool get hasNickname => _profile.nickname != null;

  @override
  Future<NicknameResult> check(String nickname) async {
    final c = _policy.check(nickname);
    if (!c.isValid) return NicknameResult(NicknameStatus.invalid, c.problem);
    return const NicknameResult(NicknameStatus.available);
  }

  @override
  Future<NicknameResult> claim(String nickname) async {
    final result = await check(nickname);
    if (!result.ok) return result;
    _profile = _profile.copyWith(
      nickname: nickname.trim(),
      nicknameConfirmedOnline: false,
    );
    await _store.setJson(_key, _profile.toJson());
    notifyListeners();
    return result;
  }
}

/// UUID v4 a partir de um gerador criptográfico.
String newUuidV4([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0F) | 0x40;
  b[8] = (b[8] & 0x3F) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}
