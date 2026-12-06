/// Coleção de ícones de perfil.
///
/// Leve de propósito: nenhum arquivo de imagem. Cada ícone é um emoji do
/// sistema sobre um fundo próprio, um símbolo vetorial da fonte de ícones
/// que o app já usa, ou um desenho geométrico pintado em código. Os ids
/// são estáveis (ficam salvos no progresso e, no futuro, no servidor).
library;

/// Como o ícone é desenhado.
enum AvatarKind { emoji, symbol, art }

/// Raridade: define o preço na loja.
enum AvatarRarity { common, rare, epic, legendary }

/// Como se consegue o ícone.
enum AvatarSource { free, shop, achievement }

class AvatarDef {
  const AvatarDef(
    this.id,
    this.kind,
    this.glyph,
    this.colors, {
    this.source = AvatarSource.free,
    this.rarity = AvatarRarity.common,
    this.group = AvatarGroup.animals,
  });

  final String id;
  final AvatarKind kind;

  /// Emoji (kind emoji), código do símbolo (kind symbol) ou nome do
  /// desenho (kind art).
  final String glyph;

  /// Duas cores do fundo (gradiente), em ARGB.
  final List<int> colors;
  final AvatarSource source;
  final AvatarRarity rarity;
  final AvatarGroup group;

  /// Preço em diamantes (só ícones da loja).
  int get price => source != AvatarSource.shop ? 0 : avatarPrice[rarity]!;
}

enum AvatarGroup { animals, characters, objects, food, nature, sports, symbols, drawings }

/// Preços da loja por raridade (veja docs/economia.md).
const avatarPrice = {
  AvatarRarity.common: 40,
  AvatarRarity.rare: 100,
  AvatarRarity.epic: 250,
  AvatarRarity.legendary: 600,
};

const defaultAvatarId = 'fox';

// Fundos (pares de cores do gradiente).
const _indigo = [0xFF3949AB, 0xFF5C6BC0];
const _teal = [0xFF00897B, 0xFF4DB6AC];
const _orange = [0xFFF57C00, 0xFFFFB74D];
const _pink = [0xFFD81B60, 0xFFF06292];
const _green = [0xFF43A047, 0xFF9CCC65];
const _sky = [0xFF0288D1, 0xFF81D4FA];
const _purple = [0xFF6A1B9A, 0xFFBA68C8];
const _sun = [0xFFFBC02D, 0xFFFFF176];
const _night = [0xFF1A237E, 0xFF283593];
const _coral = [0xFFE64A19, 0xFFFF8A65];
const _mint = [0xFF26A69A, 0xFFB2DFDB];
const _slate = [0xFF455A64, 0xFF90A4AE];
const _gold = [0xFFFF8F00, 0xFFFFE082];
const _ruby = [0xFFB71C1C, 0xFFE57373];
const _aurora = [0xFF00BFA5, 0xFF7C4DFF];
const _dusk = [0xFFFF6F00, 0xFF8E24AA];

const _f = AvatarSource.free;
const _s = AvatarSource.shop;
const _a = AvatarSource.achievement;
const _c = AvatarRarity.common;
const _r = AvatarRarity.rare;
const _e = AvatarRarity.epic;
const _l = AvatarRarity.legendary;

const _an = AvatarGroup.animals;
const _ch = AvatarGroup.characters;
const _ob = AvatarGroup.objects;
const _fo = AvatarGroup.food;
const _na = AvatarGroup.nature;
const _sp = AvatarGroup.sports;
const _sy = AvatarGroup.symbols;
const _dr = AvatarGroup.drawings;

AvatarDef _em(String id, String g, List<int> c, AvatarSource s, AvatarRarity r, AvatarGroup gr) =>
    AvatarDef(id, AvatarKind.emoji, g, c, source: s, rarity: r, group: gr);

/// Símbolos: o código do ícone fica em [symbolCodes] (lado da interface).
AvatarDef _sym(String id, List<int> c, AvatarSource s, AvatarRarity r) =>
    AvatarDef(id, AvatarKind.symbol, id, c, source: s, rarity: r, group: _sy);

AvatarDef _art(String name, List<int> c, AvatarSource s, AvatarRarity r) =>
    AvatarDef('art_$name', AvatarKind.art, name, c, source: s, rarity: r, group: _dr);

/// Todos os ícones, na ordem em que aparecem na tela de escolha.
final List<AvatarDef> avatarCatalog = [
  // Animais.
  _em('fox', '🦊', _orange, _f, _c, _an),
  _em('cat', '🐱', _pink, _f, _c, _an),
  _em('dog', '🐶', _sky, _f, _c, _an),
  _em('owl', '🦉', _night, _f, _c, _an),
  _em('panda', '🐼', _green, _f, _c, _an),
  _em('frog', '🐸', _mint, _f, _c, _an),
  _em('penguin', '🐧', _sky, _f, _c, _an),
  _em('turtle', '🐢', _teal, _f, _c, _an),
  _em('rabbit', '🐰', _pink, _s, _c, _an),
  _em('bear', '🐻', _coral, _s, _c, _an),
  _em('koala', '🐨', _slate, _s, _c, _an),
  _em('tiger', '🐯', _gold, _s, _c, _an),
  _em('lion', '🦁', _sun, _s, _r, _an),
  _em('monkey', '🐵', _orange, _s, _c, _an),
  _em('pig', '🐷', _pink, _s, _c, _an),
  _em('cow', '🐮', _green, _s, _c, _an),
  _em('chick', '🐤', _sun, _s, _c, _an),
  _em('octopus', '🐙', _purple, _s, _r, _an),
  _em('whale', '🐳', _sky, _s, _r, _an),
  _em('dolphin', '🐬', _teal, _s, _c, _an),
  _em('shark', '🦈', _slate, _s, _r, _an),
  _em('crab', '🦀', _ruby, _s, _c, _an),
  _em('butterfly', '🦋', _aurora, _s, _r, _an),
  _em('bee', '🐝', _sun, _s, _c, _an),
  _em('ladybug', '🐞', _green, _s, _c, _an),
  _em('snail', '🐌', _mint, _s, _c, _an),
  _em('hedgehog', '🦔', _coral, _s, _r, _an),
  _em('sloth', '🦥', _green, _s, _r, _an),
  _em('flamingo', '🦩', _pink, _s, _r, _an),
  _em('parrot', '🦜', _green, _s, _r, _an),
  _em('peacock', '🦚', _aurora, _s, _e, _an),
  _em('giraffe', '🦒', _gold, _s, _r, _an),
  _em('zebra', '🦓', _slate, _s, _r, _an),
  _em('raccoon', '🦝', _slate, _s, _r, _an),
  _em('badger', '🦡', _indigo, _s, _c, _an),
  _em('swan', '🦢', _sky, _s, _r, _an),
  _em('unicorn', '🦄', _purple, _s, _e, _an),
  _em('dragon', '🐉', _ruby, _a, _l, _an),
  _em('trex', '🦖', _green, _a, _e, _an),
  _em('wolf', '🐺', _night, _a, _r, _an),
  // Personagens.
  _em('robot', '🤖', _slate, _f, _c, _ch),
  _em('alien', '👽', _green, _f, _c, _ch),
  _em('ghost', '👻', _indigo, _f, _c, _ch),
  _em('wizard', '🧙', _purple, _s, _r, _ch),
  _em('fairy', '🧚', _pink, _s, _r, _ch),
  _em('mermaid', '🧜', _teal, _s, _r, _ch),
  _em('genie', '🧞', _aurora, _s, _e, _ch),
  _em('vampire', '🧛', _ruby, _s, _r, _ch),
  _em('zombie', '🧟', _green, _s, _r, _ch),
  _em('elf', '🧝', _mint, _s, _r, _ch),
  _em('superhero', '🦸', _indigo, _s, _e, _ch),
  _em('ninja', '🥷', _night, _a, _e, _ch),
  _em('astronaut', '🧑‍🚀', _night, _a, _e, _ch),
  _em('detective', '🕵', _slate, _s, _r, _ch),
  _em('cowboy', '🤠', _gold, _s, _c, _ch),
  _em('clown', '🤡', _sun, _s, _c, _ch),
  _em('pumpkin', '🎃', _orange, _s, _c, _ch),
  _em('skull', '💀', _slate, _s, _r, _ch),
  _em('ogre', '👹', _ruby, _s, _r, _ch),
  _em('goblin', '👺', _coral, _s, _r, _ch),
  _em('cool', '😎', _sun, _f, _c, _ch),
  _em('nerd', '🤓', _sky, _f, _c, _ch),
  _em('thinker', '🤔', _gold, _s, _c, _ch),
  _em('starstruck', '🤩', _dusk, _s, _r, _ch),
  _em('mindblown', '🤯', _coral, _a, _r, _ch),
  _em('crown', '👑', _gold, _a, _l, _ch),
  // Objetos.
  _em('rocket', '🚀', _night, _f, _c, _ob),
  _em('dice', '🎲', _ruby, _f, _c, _ob),
  _em('puzzle', '🧩', _green, _f, _c, _ob),
  _em('bulb', '💡', _sun, _f, _c, _ob),
  _em('gamepad', '🎮', _indigo, _s, _c, _ob),
  _em('joystick', '🕹', _coral, _s, _c, _ob),
  _em('guitar', '🎸', _orange, _s, _c, _ob),
  _em('headphones', '🎧', _purple, _s, _c, _ob),
  _em('camera', '📷', _slate, _s, _c, _ob),
  _em('telescope', '🔭', _night, _s, _r, _ob),
  _em('microscope', '🔬', _teal, _s, _r, _ob),
  _em('magnet', '🧲', _ruby, _s, _c, _ob),
  _em('compass', '🧭', _sky, _s, _r, _ob),
  _em('hourglass', '⏳', _gold, _s, _c, _ob),
  _em('key', '🔑', _sun, _s, _c, _ob),
  _em('gem', '💎', _sky, _s, _e, _ob),
  _em('crystal', '🔮', _purple, _s, _e, _ob),
  _em('palette', '🎨', _dusk, _s, _c, _ob),
  _em('books', '📚', _coral, _s, _c, _ob),
  _em('anchor', '⚓', _indigo, _s, _c, _ob),
  _em('balloon', '🎈', _ruby, _s, _c, _ob),
  _em('kite', '🪁', _sky, _s, _r, _ob),
  _em('ufo', '🛸', _aurora, _s, _e, _ob),
  _em('trophy', '🏆', _gold, _a, _e, _ob),
  _em('medal', '🥇', _gold, _a, _r, _ob),
  _em('stopwatch', '⏱', _teal, _a, _r, _ob),
  // Comidas.
  _em('pizza', '🍕', _orange, _f, _c, _fo),
  _em('donut', '🍩', _pink, _f, _c, _fo),
  _em('watermelon', '🍉', _green, _s, _c, _fo),
  _em('avocado', '🥑', _mint, _s, _c, _fo),
  _em('cupcake', '🧁', _pink, _s, _c, _fo),
  _em('icecream', '🍦', _sky, _s, _c, _fo),
  _em('taco', '🌮', _gold, _s, _c, _fo),
  _em('sushi', '🍣', _coral, _s, _r, _fo),
  _em('cookie', '🍪', _orange, _s, _c, _fo),
  _em('cherry', '🍒', _ruby, _s, _c, _fo),
  _em('pineapple', '🍍', _sun, _s, _c, _fo),
  _em('coffee', '☕', _slate, _s, _c, _fo),
  _em('popcorn', '🍿', _ruby, _s, _c, _fo),
  _em('cake', '🎂', _dusk, _a, _r, _fo),
  // Natureza.
  _em('sun', '☀', _sun, _f, _c, _na),
  _em('moon', '🌙', _night, _f, _c, _na),
  _em('star', '⭐', _indigo, _f, _c, _na),
  _em('rainbow', '🌈', _sky, _s, _r, _na),
  _em('flower', '🌸', _pink, _s, _c, _na),
  _em('sunflower', '🌻', _green, _s, _c, _na),
  _em('cactus', '🌵', _mint, _s, _c, _na),
  _em('mushroom', '🍄', _ruby, _s, _c, _na),
  _em('clover', '🍀', _green, _s, _r, _na),
  _em('leaf', '🍁', _orange, _s, _c, _na),
  _em('wave', '🌊', _sky, _s, _c, _na),
  _em('volcano', '🌋', _coral, _s, _r, _na),
  _em('snowflake', '❄', _sky, _s, _c, _na),
  _em('lightning', '⚡', _night, _a, _r, _na),
  _em('fire', '🔥', _coral, _a, _r, _na),
  _em('comet', '☄', _aurora, _a, _e, _na),
  _em('planet', '🪐', _dusk, _a, _e, _na),
  _em('earth', '🌍', _teal, _s, _r, _na),
  // Esportes.
  _em('soccer', '⚽', _green, _f, _c, _sp),
  _em('basketball', '🏀', _orange, _s, _c, _sp),
  _em('tennis', '🎾', _sun, _s, _c, _sp),
  _em('chess', '♟', _slate, _s, _r, _sp),
  _em('target', '🎯', _ruby, _s, _c, _sp),
  _em('skate', '🛹', _purple, _s, _c, _sp),
  _em('bowling', '🎳', _indigo, _s, _c, _sp),
  _em('pingpong', '🏓', _coral, _s, _c, _sp),
  _em('volleyball', '🏐', _sky, _s, _c, _sp),
  _em('surf', '🏄', _teal, _s, _r, _sp),
  // Símbolos (ícones vetoriais).
  _sym('bolt', _indigo, _f, _c),
  _sym('heart', _pink, _f, _c),
  _sym('smile', _sun, _f, _c),
  _sym('psychology', _purple, _f, _c),
  _sym('pets', _orange, _s, _c),
  _sym('music', _dusk, _s, _c),
  _sym('spa', _mint, _s, _c),
  _sym('bug', _green, _s, _c),
  _sym('science', _teal, _s, _r),
  _sym('auto_awesome', _aurora, _s, _r),
  _sym('diamond', _sky, _s, _e),
  _sym('shield', _slate, _s, _r),
  _sym('rocket_launch', _night, _s, _r),
  _sym('extension', _green, _s, _c),
  _sym('hub', _indigo, _s, _r),
  _sym('all_inclusive', _purple, _s, _e),
  _sym('waves', _sky, _s, _c),
  _sym('flare', _gold, _s, _r),
  _sym('military_tech', _gold, _a, _e),
  _sym('workspace_premium', _ruby, _a, _l),
  _sym('local_fire_department', _coral, _a, _r),
  _sym('timer', _teal, _a, _r),
  _sym('calendar', _indigo, _a, _r),
  _sym('explore', _aurora, _a, _r),
  // Desenhos geométricos.
  _art('rings', _indigo, _f, _c),
  _art('stripes', _coral, _f, _c),
  _art('checker', _slate, _s, _c),
  _art('dots', _pink, _s, _c),
  _art('waves', _sky, _s, _c),
  _art('triangles', _green, _s, _r),
  _art('sunburst', _sun, _s, _r),
  _art('diamond', _purple, _s, _r),
  _art('maze', _teal, _s, _e),
  _art('cube', _dusk, _s, _e),
  _art('spiral', _aurora, _a, _e),
  _art('pixel', _night, _a, _l),
];

final Map<String, AvatarDef> _byId = {for (final a in avatarCatalog) a.id: a};

AvatarDef avatarById(String? id) => _byId[id] ?? _byId[defaultAvatarId]!;

bool avatarExists(String id) => _byId.containsKey(id);
