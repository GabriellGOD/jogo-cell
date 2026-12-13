/// Patentes: 25 nomes com 3 graus cada (I, II, III) e a patente final
/// "Massivo" no nível máximo. 76 patentes no total.
library;

import 'dart:math';

import 'xp.dart';

/// Quantos nomes de patente (antes da final).
const rankNames = 25;
const rankGrades = 3;

/// Índice da patente final.
const finalRank = rankNames * rankGrades;

/// Diamantes ao chegar numa patente: novo grau, novo nome, final.
const rankGradeDiamonds = 10;
const rankNameDiamonds = 25;
const rankFinalDiamonds = 200;

class RankDef {
  const RankDef(this.index, this.minLevel);

  /// 0 (Novato I) .. [finalRank] (Massivo).
  final int index;

  /// Nível em que a patente é alcançada.
  final int minLevel;

  bool get isFinal => index == finalRank;

  /// Qual dos 25 nomes (25 = Massivo).
  int get nameIndex => index ~/ rankGrades;

  /// 0, 1 ou 2 (I, II, III); a final não tem grau.
  int get grade => isFinal ? 0 : index % rankGrades;

  /// Grupo de cor (5 nomes por grupo; a final é o 6º).
  int get family => min(5, nameIndex ~/ 5);

  int get diamonds => isFinal
      ? rankFinalDiamonds
      : grade == 0
      ? rankNameDiamonds
      : rankGradeDiamonds;
}

/// Todas as patentes. Os níveis sobem rápido no começo (uma patente por
/// nível até o 6) e espaçam depois: nível = 1 + 198·(k/75)^1,35.
final List<RankDef> allRanks = () {
  final out = <RankDef>[];
  for (var k = 0; k < finalRank; k++) {
    var lv = 1 + (198 * pow(k / (finalRank), 1.35)).round();
    if (out.isNotEmpty && lv <= out.last.minLevel) lv = out.last.minLevel + 1;
    out.add(RankDef(k, lv));
  }
  out.add(const RankDef(finalRank, maxLevel));
  return List<RankDef>.unmodifiable(out);
}();

/// Patente de quem está no nível [level].
RankDef rankForLevel(int level) {
  var r = allRanks.first;
  for (final x in allRanks) {
    if (x.minLevel > level) break;
    r = x;
  }
  return r;
}

/// Próxima patente, ou `null` na final.
RankDef? nextRank(RankDef r) => r.isFinal ? null : allRanks[r.index + 1];

/// Nomes das patentes por idioma (⚠ revisão nativa pendente fora de PT/EN/ES).
/// Ficam aqui, e não nos ARB, para não criar 26 chaves × 9 arquivos.
const rankNameTable = <String, List<String>>{
  'pt': [
    'Novato', 'Aprendiz', 'Curioso', 'Observador', 'Estudante', //
    'Pensador', 'Analista', 'Lógico', 'Tático', 'Estrategista',
    'Engenhoso', 'Perspicaz', 'Sagaz', 'Brilhante', 'Erudito',
    'Sábio', 'Mestre', 'Grão-mestre', 'Gênio', 'Visionário',
    'Prodígio', 'Oráculo', 'Imortal', 'Mito', 'Titã', 'Massivo',
  ],
  'en': [
    'Rookie', 'Apprentice', 'Curious', 'Observer', 'Student', //
    'Thinker', 'Analyst', 'Logician', 'Tactician', 'Strategist',
    'Inventive', 'Sharp', 'Shrewd', 'Brilliant', 'Scholar',
    'Sage', 'Master', 'Grandmaster', 'Genius', 'Visionary',
    'Prodigy', 'Oracle', 'Immortal', 'Myth', 'Titan', 'Massive',
  ],
  'es': [
    'Novato', 'Aprendiz', 'Curioso', 'Observador', 'Estudiante', //
    'Pensador', 'Analista', 'Lógico', 'Táctico', 'Estratega',
    'Ingenioso', 'Perspicaz', 'Sagaz', 'Brillante', 'Erudito',
    'Sabio', 'Maestro', 'Gran maestro', 'Genio', 'Visionario',
    'Prodigio', 'Oráculo', 'Inmortal', 'Mito', 'Titán', 'Masivo',
  ],
  'fr': [
    'Novice', 'Apprenti', 'Curieux', 'Observateur', 'Étudiant', //
    'Penseur', 'Analyste', 'Logicien', 'Tacticien', 'Stratège',
    'Ingénieux', 'Perspicace', 'Sagace', 'Brillant', 'Érudit',
    'Sage', 'Maître', 'Grand maître', 'Génie', 'Visionnaire',
    'Prodige', 'Oracle', 'Immortel', 'Mythe', 'Titan', 'Massif',
  ],
  'de': [
    'Neuling', 'Lehrling', 'Neugieriger', 'Beobachter', 'Schüler', //
    'Denker', 'Analytiker', 'Logiker', 'Taktiker', 'Stratege',
    'Tüftler', 'Scharfsinniger', 'Schlaukopf', 'Brillanter', 'Gelehrter',
    'Weiser', 'Meister', 'Großmeister', 'Genie', 'Visionär',
    'Wunderkind', 'Orakel', 'Unsterblicher', 'Mythos', 'Titan', 'Massiv',
  ],
  'it': [
    'Novizio', 'Apprendista', 'Curioso', 'Osservatore', 'Studente', //
    'Pensatore', 'Analista', 'Logico', 'Tattico', 'Stratega',
    'Ingegnoso', 'Perspicace', 'Sagace', 'Brillante', 'Erudito',
    'Saggio', 'Maestro', 'Gran maestro', 'Genio', 'Visionario',
    'Prodigio', 'Oracolo', 'Immortale', 'Mito', 'Titano', 'Massiccio',
  ],
  'ja': [
    '新人', '見習い', '好奇心', '観察者', '学生', //
    '思索家', '分析家', '論理家', '戦術家', '戦略家',
    '工夫家', '洞察家', '切れ者', '秀才', '博学者',
    '賢者', '達人', '名人', '天才', '先見者',
    '神童', '預言者', '不死者', '神話', '巨人', 'マッシブ',
  ],
  'ko': [
    '신입', '견습생', '호기심', '관찰자', '학생', //
    '사색가', '분석가', '논리가', '전술가', '전략가',
    '발명가', '통찰가', '지략가', '수재', '학자',
    '현자', '달인', '그랜드마스터', '천재', '선구자',
    '신동', '예언자', '불멸자', '신화', '거인', '매시브',
  ],
  'zh': [
    '新手', '学徒', '好奇者', '观察者', '学生', //
    '思考者', '分析师', '逻辑家', '战术家', '战略家',
    '巧匠', '敏锐者', '睿智者', '才俊', '学者',
    '贤者', '大师', '宗师', '天才', '远见者',
    '神童', '先知', '不朽者', '神话', '泰坦', '巨脑',
  ],
};

/// Nome da patente no idioma [lang] ("Pensador II").
String rankName(RankDef r, String lang) {
  final names = rankNameTable[lang] ?? rankNameTable['en']!;
  final base = names[r.nameIndex];
  return r.isFinal ? base : '$base ${const ['I', 'II', 'III'][r.grade]}';
}
