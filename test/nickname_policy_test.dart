import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/nickname/nickname_policy.dart';

void main() {
  const policy = NicknamePolicy(offensiveWords: ['idiota']);

  test('aceita nomes comuns em vários alfabetos', () {
    for (final n in ['Gabriel', 'joão_99', 'Ana.Lu', 'さくら', '김민수', '小明同学', 'Müller']) {
      expect(policy.check(n).isValid, isTrue, reason: n);
    }
  });

  test('limites de tamanho', () {
    expect(policy.check('ab').problem, NicknameProblem.tooShort);
    expect(policy.check('a' * 17).problem, NicknameProblem.tooLong);
    expect(policy.check('a' * 16).isValid, isTrue);
  });

  test('recusa espaços, emoji e símbolos', () {
    for (final n in ['ana lu', 'ana😀', 'ana-lu', 'ana@lu']) {
      expect(policy.check(n).problem, NicknameProblem.invalidCharacters, reason: n);
    }
  });

  test('recusa mistura de alfabetos (imitação com cirílico)', () {
    // "pаulo" com "а" cirílico.
    expect(policy.check('pаulo').problem, NicknameProblem.mixedScripts);
  });

  test('nomes parecidos têm a mesma forma normalizada', () {
    final a = policy.check('Paulo_01').normalized;
    expect(policy.check('PAULO_OL').normalized, a);
    expect(policy.check('Pàulo_01').normalized, a);
    expect(policy.check('pauIo_0l').normalized, a);
  });

  test('bloqueia imitação de administradores, mesmo disfarçada', () {
    for (final n in ['Admin', 'ADM1N', 'o_Suporte', 'Oficial.BR', 'm.o.d']) {
      expect(policy.check(n).problem, NicknameProblem.reserved, reason: n);
    }
  });

  test('não bloqueia nomes legítimos que contêm palavras curtas reservadas', () {
    for (final n in ['Modesto', 'Devon', 'Steamboy']) {
      expect(policy.check(n).isValid, isTrue, reason: n);
    }
  });

  test('bloqueia termos ofensivos da lista', () {
    expect(policy.check('Id10ta').problem, NicknameProblem.offensive);
  });
}
