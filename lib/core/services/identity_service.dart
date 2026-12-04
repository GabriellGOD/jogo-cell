import 'package:material_ui/material_ui.dart';

import '../nickname/nickname_policy.dart';

class PlayerProfile {
  const PlayerProfile({
    required this.id,
    required this.createdAt,
    this.nickname,
    this.nicknameConfirmedOnline = false,
  });

  /// ID anônimo interno (UUID v4). Nunca é mostrado como identidade pública.
  final String id;
  final DateTime createdAt;

  /// Identidade pública. `null` até o jogador escolher.
  final String? nickname;

  /// `false` enquanto o nome só foi reservado neste aparelho. Quando houver
  /// servidor, ele confirma a unicidade global na primeira conexão.
  final bool nicknameConfirmedOnline;

  PlayerProfile copyWith({String? nickname, bool? nicknameConfirmedOnline}) =>
      PlayerProfile(
        id: id,
        createdAt: createdAt,
        nickname: nickname ?? this.nickname,
        nicknameConfirmedOnline:
            nicknameConfirmedOnline ?? this.nicknameConfirmedOnline,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'nickname': nickname,
        'nicknameConfirmedOnline': nicknameConfirmedOnline,
      };

  factory PlayerProfile.fromJson(Map<String, Object?> j) => PlayerProfile(
        id: j['id'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        nickname: j['nickname'] as String?,
        nicknameConfirmedOnline: (j['nicknameConfirmedOnline'] as bool?) ?? false,
      );
}

enum NicknameStatus { available, taken, invalid, unavailableOffline }

class NicknameResult {
  const NicknameResult(this.status, [this.problem]);
  final NicknameStatus status;
  final NicknameProblem? problem;
  bool get ok => status == NicknameStatus.available;
}

/// Identidade do jogador. Hoje: só local. Depois: chave por instalação +
/// servidor, sem mudar quem usa esta interface.
abstract interface class IdentityService implements Listenable {
  PlayerProfile get profile;
  bool get hasNickname;

  /// Verifica regras e disponibilidade (sem reservar).
  Future<NicknameResult> check(String nickname);

  /// Reserva o nickname para este jogador.
  Future<NicknameResult> claim(String nickname);
}
