/// Regras de nickname, independentes de interface e de servidor.
///
/// O mesmo código será usado pelo backend quando ele existir, para que o app
/// e o servidor concordem sobre o que é um nome válido e sobre quando dois
/// nomes são "o mesmo" (unicidade sem diferença de maiúsculas, acentos ou
/// caracteres parecidos).
library;

enum NicknameProblem {
  tooShort,
  tooLong,
  invalidCharacters,
  mixedScripts,
  reserved,
  offensive,
}

class NicknameCheck {
  const NicknameCheck._(this.problem, this.normalized);
  const NicknameCheck.ok(String normalized) : this._(null, normalized);
  const NicknameCheck.fail(NicknameProblem p) : this._(p, '');

  final NicknameProblem? problem;

  /// Forma canônica usada para unicidade. Vazia quando inválido.
  final String normalized;

  bool get isValid => problem == null;
}

class NicknamePolicy {
  const NicknamePolicy({
    this.minLength = 3,
    this.maxLength = 16,
    this.reservedWords = defaultReserved,
    this.offensiveWords = const [],
  });

  final int minLength;
  final int maxLength;
  final List<String> reservedWords;

  /// Lista de termos ofensivos (normalizados na comparação). Fica fora do código-fonte
  /// (carregada de um arquivo de dados por idioma) para ser mantida sem
  /// mexer em lógica.
  final List<String> offensiveWords;

  static const defaultReserved = [
    'admin', 'administrador', 'administrator', 'mod', 'moderador',
    'moderator', 'suporte', 'support', 'oficial', 'official', 'staff',
    'equipe', 'team', 'sistema', 'system', 'jogocell', 'root', 'dev',
  ];

  static final RegExp _allowed = RegExp(r'^[\p{L}\p{M}\p{Nd}_.]+$', unicode: true);

  NicknameCheck check(String raw) {
    final name = raw.trim();
    final length = name.runes.length;
    if (length < minLength) return const NicknameCheck.fail(NicknameProblem.tooShort);
    if (length > maxLength) return const NicknameCheck.fail(NicknameProblem.tooLong);
    if (!_allowed.hasMatch(name)) {
      return const NicknameCheck.fail(NicknameProblem.invalidCharacters);
    }
    if (_scriptsOf(name).length > 1) {
      return const NicknameCheck.fail(NicknameProblem.mixedScripts);
    }
    final normalized = normalize(name);
    final squashed = normalized.replaceAll(RegExp(r'[_.]'), '');
    for (final word in reservedWords) {
      final w = normalize(word);
      // Palavras curtas ("mod", "dev") só bloqueiam o nome exato, para não
      // recusar nomes legítimos como "Modesto" ou "Devon".
      final hit = w.length <= 4 ? squashed == w : squashed.contains(w);
      if (hit) return const NicknameCheck.fail(NicknameProblem.reserved);
    }
    for (final word in offensiveWords) {
      if (squashed.contains(normalize(word))) {
        return const NicknameCheck.fail(NicknameProblem.offensive);
      }
    }
    return NicknameCheck.ok(normalized);
  }

  /// Caixa baixa, sem acentos, com caracteres parecidos unificados.
  /// "Pàulo_01", "PAULO_Ol" e "pаulo_01" (com "а" cirílico) viram o mesmo nome.
  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.toLowerCase().runes) {
      if (_isCombiningMark(rune)) continue;
      final ch = String.fromCharCode(rune);
      buffer.write(_fold[ch] ?? ch);
    }
    return buffer.toString();
  }

  static bool _isCombiningMark(int r) => r >= 0x0300 && r <= 0x036F;

  /// Mapa de acentos e caracteres confundíveis para a forma base.
  static const Map<String, String> _fold = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'ı': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', 'ō': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u',
    'ç': 'c', 'ñ': 'n', 'ß': 'ss', 'ÿ': 'y', 'ý': 'y',
    // Dígitos e símbolos parecidos com letras.
    '0': 'o', '1': 'l', '3': 'e', '5': 's', '7': 't', 'i': 'l',
    // Cirílico e grego que imitam letras latinas.
    'а': 'a', 'е': 'e', 'о': 'o', 'р': 'p', 'с': 'c', 'х': 'x', 'у': 'y',
    'і': 'l', 'ѕ': 's', 'ј': 'j', 'к': 'k', 'м': 'm', 'т': 't', 'в': 'b',
    'α': 'a', 'ο': 'o', 'ρ': 'p', 'ν': 'v', 'κ': 'k', 'ι': 'l', 'τ': 't',
  };

  /// Alfabetos usados no nome. Dígitos, "_" e "." não contam.
  static Set<String> _scriptsOf(String name) {
    final scripts = <String>{};
    for (final r in name.runes) {
      final s = _scriptOf(r);
      if (s != null) scripts.add(s);
    }
    // Japonês mistura kanji, hiragana e katakana naturalmente.
    if (scripts.isNotEmpty && scripts.every((s) => s == 'han' || s == 'kana')) {
      return {'ja'};
    }
    // Coreano pode ter hanja.
    if (scripts.isNotEmpty && scripts.every((s) => s == 'han' || s == 'hangul')) {
      return {'ko'};
    }
    return scripts;
  }

  static String? _scriptOf(int r) {
    if (r < 0x80) {
      final isLetter = (r >= 0x41 && r <= 0x5A) || (r >= 0x61 && r <= 0x7A);
      return isLetter ? 'latin' : null;
    }
    if (r >= 0x0300 && r <= 0x036F) return null; // acentos combinantes
    if (r <= 0x024F || (r >= 0x1E00 && r <= 0x1EFF)) return 'latin';
    if (r >= 0x0370 && r <= 0x03FF) return 'greek';
    if (r >= 0x0400 && r <= 0x052F) return 'cyrillic';
    if ((r >= 0x3040 && r <= 0x30FF) || (r >= 0x31F0 && r <= 0x31FF)) return 'kana';
    if ((r >= 0x4E00 && r <= 0x9FFF) || (r >= 0x3400 && r <= 0x4DBF)) return 'han';
    if ((r >= 0xAC00 && r <= 0xD7AF) || (r >= 0x1100 && r <= 0x11FF) ||
        (r >= 0x3130 && r <= 0x318F)) {
      return 'hangul';
    }
    return 'other';
  }
}
