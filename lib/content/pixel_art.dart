// Sprites maison, ajoutés à la planche Kenney au chargement (voir `bakeSheet`).
// Trois sortes : dessins complets (16 x 16 caractères), personnages composés à partir d'un sprite
// Kenney (recoloré, avec des accessoires par-dessus), et tuiles de sol / mur générées.
// Pur Dart : la même cuisson sert au jeu et à l'outil de prévisualisation.

import 'dart:typed_data';

/// Palette (proche de celle de Kenney Tiny Dungeon). « . » = transparent.
const pixelPalette = <String, int>{
  'k': 0xFF3F2631, // contour
  'K': 0xFF262B44,
  'x': 0xFF181425,
  'g': 0xFF8B9BB4,
  'G': 0xFFC0CBDC,
  'a': 0xFFAAB7CC,
  'd': 0xFF5A6988,
  'D': 0xFF52607C,
  'v': 0xFF3A4466,
  'w': 0xFFFFFFFF,
  'W': 0xFFE4EDF9,
  's': 0xFFEAA56C,
  'S': 0xFFF7C282,
  'e': 0xFFFEC99C,
  'h': 0xFFE19A65,
  'o': 0xFFBD6C4A,
  'O': 0xFFCF8254,
  'b': 0xFF763B36,
  'r': 0xFFE84537,
  'R': 0xFFFF706D,
  'm': 0xFFA22633,
  't': 0xFF43E1B3,
  'T': 0xFF69FFD4,
  'n': 0xFF25956A,
  'l': 0xFF63C74D,
  'L': 0xFF3E8948,
  'p': 0xFF9B4CA3,
  'P': 0xFFD176D0,
  'z': 0xFF5D275D,
  'u': 0xFF0099DB,
  'U': 0xFF75E3FF,
  'f': 0xFF124E89,
  'y': 0xFFFEAE34,
  'Y': 0xFFFEE761,
  'c': 0xFF8F563B,
};

/// Indices des sprites maison (ils suivent les 132 tuiles de la planche Kenney).
abstract final class Px {
  // --- Monstres dessinés
  static const cockroach = 132;
  static const plunger = 133;
  static const fatberg = 134;
  static const toad = 135;
  static const balloon = 136;
  static const cottonCandy = 137;
  static const teacup = 138;
  static const cart = 139;
  static const drone = 140;
  static const printer = 141;
  static const shredder = 142;
  static const coffee = 143;
  static const form = 144;
  static const laugh = 145;
  static const gasbag = 146;
  static const dog = 147;

  // --- Monstres composés
  static const clown = 148;
  static const mascot = 149;
  static const juggler = 150;
  static const medic = 151;
  static const promoter = 152;
  static const paparazzi = 153;
  static const cameraman = 154;
  static const fan = 155;
  static const stuntdouble = 156;
  static const makeup = 157;
  static const intern = 158;
  static const stampDemon = 159;
  static const auditor = 160;
  static const shopper = 161;
  static const mannequin = 162;
  static const santa = 163;
  static const perfume = 164;
  static const boom = 165;
  static const manager = 166;
  static const ratKing = 167;
  static const bobo = 168;
  static const diva = 169;
  static const director = 170;
  static const supremeGuard = 171;

  // --- Évolutions du candidat
  static const thor = 172;
  static const angel = 173;
  static const tiefling = 174;
  static const alchemist = 175;
  static const smith = 176;
  static const mage = 177;
  static const slimeMan = 178;
  static const ratMan = 179;
  static const star = 180;
  static const cyborg = 181;
  static const ghostTemp = 182;
  static const cartKnight = 183;
  static const elf = 184;
  static const gnome = 185;
  static const sandwichMan = 186;
  static const vampire = 187;

  // --- Objets
  static const paperclip = 188;
  static const duck = 189;
  static const pan = 190;
  static const baguette = 191;
  static const umbrella = 192;
  static const keyboard = 193;
  static const guitar = 194;
  static const chicken = 195;
  static const mop = 196;
  static const trophy = 197;
  static const sunglasses = 198;
  static const crown = 199;
  static const sneakers = 200;
  static const cape = 201;
  static const phone = 202;
  static const cup = 203;
  static const sandwich = 204;
  static const donut = 205;
  static const ticket = 206;
  static const cake = 207;
  static const tape = 208;
  static const battery = 209;
  static const bolt = 210;
  static const sock = 211;
  static const spoon = 212;
  static const starWand = 213;
  static const book = 214;
  static const headphones = 215;

  // --- Décor
  static const grate = 216;
  static const pipe = 217;
  static const puddle = 218;
  static const bones = 219;
  static const trash = 220;
  static const bench = 221;
  static const plant = 222;
  static const horse = 223;
  static const popcorn = 224;
  static const balloons = 225;
  static const rack = 226;
  static const spotlight = 227;
  static const tripod = 228;
  static const chair = 229;
  static const cables = 230;
  static const desk = 231;
  static const cabinet = 232;
  static const cooler = 233;
  static const papers = 234;
  static const redBarrel = 235;
  static const crate = 236;
  static const rug = 237;
  static const tapeMark = 238;
  static const mushrooms = 239;

  // --- Tuiles générées : 5 zones x (4 sols + 2 murs), puis l'eau.
  static const tilesStart = 240;
  static int floorTile(int zone, int variant) => tilesStart + zone * 6 + variant;
  static int wallTile(int zone, int variant) => tilesStart + zone * 6 + 4 + variant;
  static const water = 270;
  static const waterEdge = 271;

  /// Premier indice libre.
  static const end = 272;
}

/// Accessoire posé par-dessus un sprite (grille 16 x 16, « . » transparent).
typedef Layer = List<String>;

/// Personnage composé : sprite Kenney [base], couleurs remplacées ([recolor] : caractère de palette
/// d'origine → caractère cible), puis accessoires.
class Composite {
  const Composite(this.base, {this.recolor = const {}, this.layers = const [], this.flip = false});
  final int base;
  final Map<String, String> recolor;
  final List<Layer> layers;
  final bool flip;
}

// ================================================================== Accessoires

const _clownHair = <String>[
  '................',
  '................',
  'kk...........kk.',
  'krrk........krrk',
  'kRrrk......krrRk',
  'krrrk......krrrk',
  '.krrk......krrk.',
  '..kk........kk..',
  '.......krk......',
  '........k.......',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _jesterHat = <String>[
  '.kk..........kk.',
  'kYYk..kkkk..kPPk',
  '.kYYkkppppkkPPk.',
  '..kYYpppppPPPk..',
  '...kkkkkkkkkk...',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _medicCap = <String>[
  '................',
  '....kkkkkkkk....',
  '...kwwwwwwwwk...',
  '...kwwwrrwwwk...',
  '...kwwrrrrwwk...',
  '...kkkkkkkkkk...',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _megaphone = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '..........kk....',
  '.........kYYk...',
  '........kYYYYkk.',
  '.......kkYYYYYwk',
  '........kYYYYkk.',
  '.........kYYk...',
  '..........kk....',
];

const _camera = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.........kkkkk..',
  '........kKKKKKk.',
  '........kKwUwKkk',
  '........kKUUUKkK',
  '........kKKKKKkk',
  '.........kkkkk..',
  '................',
];

const _shoulderCamera = <String>[
  '................',
  '................',
  '................',
  '..........kkkk..',
  '.........kKKKKk.',
  '.......kkKKKKKKk',
  '......kUwKKKKKKk',
  '......kUUKKrKKKk',
  '.......kkKKKKKKk',
  '.........kkkkkk.',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _cap = <String>[
  '................',
  '....kkkkkkkk....',
  '...kuuuuuuuuk...',
  '..kuuuuUUuuuuk..',
  '..kkkkkkkkkkkkkk',
  '...........kuuk.',
  '............kk..',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _heartBand = <String>[
  '................',
  '................',
  '................',
  '..kkkkkkkkkkkk..',
  '..kPPPkrkrPPPk..',
  '..kkkkkkrkkkkk..',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _starHelmet = <String>[
  '....kkkkkkkk....',
  '...krrrrrrrrk...',
  '..krrrwYwrrrrk..',
  '..krrrYYYrrrrk..',
  '..krrrwYwrrrrk..',
  '..kkkkkkkkkkkk..',
  '..kUUUUUUUUUUk..',
  '..kkkkkkkkkkkk..',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _brush = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.............kk.',
  '............kPPk',
  '............kPk.',
  '...........kbk..',
  '..........kbk...',
  '.........kbk....',
  '........kbk.....',
  '................',
  '................',
];

const _tieCup = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '...........U....',
  '............U...',
  '................',
  '................',
  '................',
  '.......kk.......',
  '.......rr..kkkk.',
  '.......rr.kwwwwk',
  '.......rr.kwbbwk',
  '..........kwwwk.',
  '...........kkk..',
];

const _horns = <String>[
  'kk............kk',
  'krk..........krk',
  'krrk........krrk',
  '.krrk......krrk.',
  '..kk........kk..',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _stamp = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.........kkk....',
  '.........kbk....',
  '.........kbk....',
  '........kkkkk...',
  '........kmmmk...',
  '........kkkkk...',
  '................',
  '................',
];

const _glassesTie = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '...kkkkkkkkkk...',
  '...kwwkkkkwwk...',
  '....kk....kk....',
  '................',
  '................',
  '.......kk.......',
  '.......uu.......',
  '.......uu.......',
  '.......uu.......',
  '................',
  '................',
];

const _bags = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.k..........k...',
  'kk..........kk..',
  'kPPk........kYYk',
  'kPPk........kYYk',
  'kPPk........kYYk',
  'kk...........kk.',
  '................',
];

const _santaHat = <String>[
  '.........kk.....',
  '....kkkkkwwk....',
  '...krrrrrkk.....',
  '..krrrrrrrk.....',
  '..kwwwwwwwwwwk..',
  '................',
  '................',
  '................',
  '..kwwk....kwwk..',
  '..kwwwwwwwwwwk..',
  '...kwwwwwwwwk...',
  '....kwwwwwwk....',
  '.....kwwwwk.....',
  '......kkkk......',
  '................',
  '................',
];

const _spray = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '...........P.P..',
  '............P...',
  '...........kk...',
  '..........kkkk..',
  '..........kPPk..',
  '..........kPPk..',
  '..........kkkk..',
  '................',
  '................',
];

const _boomPole = <String>[
  'kkkk............',
  'kggkkk..........',
  'kggk.kkk........',
  'kkkk...kkk......',
  '.........kkk....',
  '...........kkk..',
  '.............kk.',
  '..............k.',
  '...............k',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _headset = <String>[
  '................',
  '................',
  '..kkkkkkkkkkkk..',
  '.kk..........kk.',
  '.kk..........kk.',
  '.kK..........Kk.',
  '.kK..........Kk.',
  '..kkk...........',
  '....kk..........',
  '................',
  '.......kk.......',
  '.......kK.......',
  '.......KK.......',
  '.......KK.......',
  '................',
  '................',
];

const _crown = <String>[
  '..k...k..k...k..',
  '..kYk.kYkkYk.kYk',
  '..kYYkYYYYYkYYk.',
  '..kYrYYYuYYYrYk.',
  '..kkkkkkkkkkkkk.',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _flames = <String>[
  '...k....k....k..',
  '..kyk..kyk..kyk.',
  '.kyYyk.kYk.kyYk.',
  '.kyYyk.kyk.kyYk.',
  '..kk....k...kk..',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _tiaraMic = <String>[
  '......k.k.......',
  '.....kUkYk......',
  '....kYYYYYk.....',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.............kk.',
  '............kxxk',
  '............kxxk',
  '.............kk.',
  '.............kk.',
  '.............kk.',
  '................',
];

const _redTie = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.......kk.......',
  '.......rr.......',
  '......krrk......',
  '.......rr.......',
  '................',
  '................',
];

const _guardShades = <String>[
  '................',
  '....kkkkkkkk....',
  '...kKKKKKKKKk...',
  '..kKKKKYYKKKKk..',
  '..kkkkkkkkkkkkkk',
  '................',
  '...kkkkkkkkkk...',
  '...kxxxkkxxxk...',
  '....kkk..kkk....',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _wingedHelmet = <String>[
  'k..............k',
  'kwk..kkkkkk..kwk',
  'kwwkkGGGGGGkkwwk',
  '.kwkGGGGGGGGkwk.',
  '..kkkkkkkkkkkk..',
  '................',
  '................',
  '................',
  '...krrrrrrrrk...',
  '....krrrrrrk....',
  '.....krrrrk.....',
  '......kkkk......',
  '................',
  '................',
  '................',
  '................',
];

const _hammer = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '..........kkkkkk',
  '..........kGGGGk',
  '..........kgggGk',
  '..........kkbbkk',
  '............bk..',
  '...........kbk..',
  '...........kbk..',
  '...........kbk..',
  '............Y...',
  '...........Y....',
  '................',
];

const _halo = <String>[
  '....kkkkkkkk....',
  '...kYYYYYYYYk...',
  '....kkkkkkkk....',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  'kk............kk',
  'kwk..........kwk',
  'kwWk........kWwk',
  'kwWWk......kWWwk',
  '.kwWk......kWwk.',
  '..kk........kk..',
  '................',
];

const _tail = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '..............kk',
  '.............krk',
  '............krk.',
  '............kk..',
  '..........kk....',
  '................',
];

const _gogglesFlask = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '...kkkkkkkkkk...',
  '...kUUkkkkUUk...',
  '...kkk....kkk...',
  '................',
  '................',
  '............kk..',
  '...........kwk..',
  '..........kllk..',
  '.........kllllk.',
  '.........kllllk.',
  '..........kkkk..',
];

const _apron = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '....kbbbbbbk....',
  '....kbcbbcbk....',
  '....kbbbbbbk....',
  '....kbbbbbbk....',
  '................',
  '................',
];

const _starSparkle = <String>[
  '...............Y',
  '..............Yw',
  '...............Y',
  '................',
  '................',
  '...kkkkkkkkkk...',
  '...kxxxkkxxxk...',
  '....kkk..kkk....',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _ratEars = <String>[
  '.kkk........kkk.',
  'kgRgk......kgRgk',
  'kgRRgk....kgRRgk',
  '.kggk......kggk.',
  '..kk........kk..',
  '................',
  '................',
  '................',
  'kk............kk',
  '..k..........k..',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _robot = <String>[
  '................',
  '................',
  '.........kkkk...',
  '........kGGGGk..',
  '........kGgGGk..',
  '........kkkkkk..',
  '.........krrk...',
  '.........kRRk...',
  '..........kk....',
  '................',
  '............kkkk',
  '............kGGk',
  '............kggk',
  '............kGGk',
  '............kkkk',
  '................',
];

const _ghostTie = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.......kk.......',
  '.......uu.......',
  '......kuuk......',
  '.......uu.......',
  '........k.......',
  '................',
  '................',
];

const _cartShield = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  'kkkkkk..........',
  'kgkgkk..........',
  'kkkkkk..........',
  'kgkgkk..........',
  'kkkkkk..........',
  '.k..k...........',
  '................',
  '................',
];

const _elfHood = <String>[
  '......kkkk......',
  '....kkLLLLkk....',
  '...kLLllllLLk...',
  '..kLLllllllLLk..',
  'kkLLkkkkkkkkLLkk',
  'kSk..........kSk',
  '.k............k.',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const _sandwichBoards = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.kkkkkkkkkkkkkk.',
  '.kYYYYYYYYYYYYk.',
  '.kYrrYYrYYrrYYk.',
  '.kYrYYrrrYYrYYk.',
  '.kYYYYYYYYYYYYk.',
  '.kkkkkkkkkkkkkk.',
  '................',
];

const _fangsCape = <String>[
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '.......w..w.....',
  'kk............kk',
  'kmk..........kmk',
  'kmmk........kmmk',
  'kmmk........kmmk',
  'kmmk........kmmk',
  'kmmmk......kmmmk',
  'kk...........kk.',
];

// ================================================================== Dessins complets

const _drawn = <int, List<String>>{
  Px.cockroach: [
    '................',
    '...k.......k....',
    '....k.....k.....',
    '.....kkkkk......',
    '....kbbbbbk.....',
    '..kkbwbbbwbkk...',
    '.k.kbbbbbbbk.k..',
    '...kbooooobk....',
    '.kkbooOOOoobkk..',
    '...kbooOOOobk...',
    '.k.kbooooobk.k..',
    '..kkbbooobbkk...',
    '....kkbbbkk.....',
    '...k..kkk..k....',
    '................',
    '................',
  ],
  Px.plunger: [
    '.......kk.......',
    '......kOok......',
    '......kook......',
    '......kook......',
    '......kook......',
    '......kook......',
    '......kook......',
    '....kkkookkk....',
    '...kmrrrrrrmk...',
    '..kmrRRrrrrrmk..',
    '..krwwrrrrwwrk..',
    '.kmrwxrrrrxwrmk.',
    '.kmrrrrkkrrrrmk.',
    '.kmmrrrrrrrrmmk.',
    '..kkkkkkkkkkkk..',
    '................',
  ],
  Px.fatberg: [
    '................',
    '................',
    '.....kkkkkk.....',
    '...kkeSSSeekk...',
    '..keSSeeSSeeek..',
    '.keSeeweeeSeehk.',
    '.kSeexeeexeeehk.',
    'kheeeeeeeeeeeehk',
    'kheGeekkkkeebeek',
    'kheeeeRRRReeeehk',
    'khhebeeeeeeGehhk',
    '.khheeeeeeeehhk.',
    '.kkhhhhhhhhhhkk.',
    '..kkkkkkkkkkkk..',
    '................',
    '................',
  ],
  Px.toad: [
    '................',
    '................',
    '................',
    '...kkk....kkk...',
    '..kwwxk..kxwwk..',
    '..kwxxkkkkxxwk..',
    '.kllllllllllllk.',
    'klllLllllllLlllk',
    'kllllllllllllllk',
    'klrrrrrrrrrrrllk',
    '.kllrrrrrrrrllk.',
    '.kLlllllllllllk.',
    'kLLkllLLLllkLLk.',
    'kLLkkLLkLLkkLLk.',
    '.kk..kk..kk..kk.',
    '................',
  ],
  Px.balloon: [
    '.....kkkkkk.....',
    '....krrrrrrk....',
    '...krRRrrrrrk...',
    '..krRwrrrrrrrk..',
    '..krRrrrrrrrrk..',
    '..krkxkrrkxkrk..',
    '..krrkxrrxkrrk..',
    '..krrrrrrrrrrk..',
    '..krrrkkkkrrrk..',
    '...krrrrrrrrk...',
    '....krrrrrrk....',
    '.....kkmmkk.....',
    '.......kk.......',
    '........k.......',
    '.......k........',
    '........k.......',
  ],
  Px.cottonCandy: [
    '....kkkkkk......',
    '..kkPPPPPPkk....',
    '.kPPwPPPPPPPkk..',
    'kPPPPPPPPPPPPPk.',
    'kPPkxkPPPPkxkPPk',
    'kPPPkPPPPPPkPPPk',
    'kPPPPPPPPPPPPPPk',
    'kPPkwkwkwkwkPPk.',
    '.kPkkkkkkkkkPk..',
    '..kPPPPPPPPPk...',
    '...kkkkkkkkk....',
    '.......kWk......',
    '.......kWk......',
    '.......kWk......',
    '.......kWk......',
    '.......kkk......',
  ],
  Px.teacup: [
    '................',
    '................',
    '...kkkkkkkkkk...',
    '..kPPPPPPPPPPk..',
    '..kbbbbbbbbbbk..',
    '..kwwwwwwwwwwkkk',
    '..kwPwPwwPwPwkwk',
    '..kwwkxwwxkwwkwk',
    '..kwwwwwwwwwwkwk',
    '..kwwwkkkkwwwkk.',
    '...kwwwwwwwwk...',
    '....kkkkkkkk....',
    '..kkkkkkkkkkkk..',
    '.kPPPPPPPPPPPPk.',
    '..kkkkkkkkkkkk..',
    '................',
  ],
  Px.cart: [
    'kkk.............',
    'kgk.............',
    '.kgkkkkkkkkkkkk.',
    '.kgGkGkGkGkGkGk.',
    '..kgkkkkkkkkkkk.',
    '..kGkGkGkGkGkGk.',
    '..kgkkkkkkkkkkk.',
    '...kGkxGkGxkGk..',
    '...kgggkkkgggk..',
    '...kkkkkkkkkkkk.',
    '....kgggggggk...',
    '....kgkkkkkgk...',
    '...kKk.....kKk..',
    '...kKk.....kKk..',
    '....k.......k...',
    '................',
  ],
  Px.drone: [
    '................',
    'kkkkk......kkkkk',
    '.kGk........kGk.',
    '..kkk......kkk..',
    '....kkkkkkkk....',
    '...kDDDDDDDDk...',
    '..kDggggggggDk..',
    '..kDgKKKKKKgDk..',
    '..kDgKrRRrKgDk..',
    '..kDgKKKKKKgDk..',
    '..kDDDDDDDDDDk..',
    '...kkkkkkkkkk...',
    '....kk....kk....',
    '...kk......kk...',
    '................',
    '................',
  ],
  Px.printer: [
    '................',
    '....kkkkkkkk....',
    '....kwwwwwwk....',
    '..kkkwwkwwwkkk..',
    '.kGGGGGGGGGGGGk.',
    '.kGgggggggggGGk.',
    '.kGkxxkGGkxxkGk.',
    '.kGGkkGGGGkkGGk.',
    '.kGGGGGGGGGGtGk.',
    '.kggkwwwwwwkggk.',
    '.kggkwkwkwkkggk.',
    '.kggkkkkkkkkggk.',
    '.kgggggggggggggk',
    '..kkkkkkkkkkkkk.',
    '..kk........kk..',
    '................',
  ],
  Px.shredder: [
    '................',
    '..kkkkkkkkkkkk..',
    '.kDDDDDDDDDDDDk.',
    '.kDkwkwkwkwkwDk.',
    '.kDkxxxxxxxxkDk.',
    '.kDDDDDDDDDDDDk.',
    '.kggkxxkkxxkggk.',
    '.kggrkkggkkrggk.',
    '.kggggggggggggk.',
    '.kgggkkkkkkgggk.',
    '.kggkwkwkwkkggk.',
    '.kggggggggggggk.',
    '.kgggggggggggggk',
    '..kkkkkkkkkkkkk.',
    '...k.k.k.k.k.k..',
    '................',
  ],
  Px.coffee: [
    '................',
    '...kkkkkkkkkk...',
    '..kbbbbbbbbbbk..',
    '..kbKKKKKKKKbk..',
    '..kbKUkKKkUKbk..',
    '..kbKKKkkKKKbk..',
    '..kbbbbbbbbbbk..',
    '..kbbbkkkkbbbk..',
    '..kbbkk..kkbbk..',
    '..kbbk.ww.kbbk..',
    '..kbbkkwwkkbbk..',
    '..kbbkwbbwkbbk..',
    '..kbbkkkkkkbbk..',
    '..kbbbbbbbbbbk..',
    '..kkkkkkkkkkkk..',
    '................',
  ],
  Px.form: [
    '................',
    '..kkkkkkkkkk....',
    '..kwwwwwwwwkk...',
    '..kwkkkkkwwwkk..',
    '..kwwwwwwwwwwk..',
    '..kwxkwwwxkwwk..',
    '..kwwkwwwkwwwk..',
    '..kwwwwwwwwwwk..',
    '..kwkkkkkkkkwk..',
    '..kwwwwwwwwwwk..',
    '..kwkkkkkwwwwk..',
    '..kwwwwwwwrrwk..',
    '..kwwwwwwrrrrk..',
    '..kwwwwwwwrrwk..',
    '..kkkkkkkkkkkk..',
    '................',
  ],
  Px.laugh: [
    '................',
    '....kkkkkkkk....',
    '...kPPPPPPPPk...',
    '..kPPPPPPPPPPk..',
    '..kPPkkPPkkPPk..',
    '..kPPwkPPwkPPk..',
    '..kPPPPPPPPPPk..',
    '..kPkkkkkkkkPk..',
    '..kPkrrrrrrkPk..',
    '..kPPkkkkkkPPk..',
    '..kPPPPPPPPPPk..',
    '.kPPkPPPPkPPPk..',
    '.kPk.kPPk.kPk...',
    '..k...kk...k....',
    'kwk.kwk.........',
    '................',
  ],
  Px.gasbag: [
    '................',
    '..kk.....kk.....',
    '.kRgk...kgRk....',
    '.kggkkkkkggk....',
    '..kgggggggggkk..',
    '.kggwxgggxwgggk.',
    '.kgggggggggggggk',
    'kggggkRRkggggggk',
    'kgggggkkggGGgggk',
    'kggggggggGGGgggk',
    'kgggggggggGggggk',
    '.kgggggggggggkk.',
    '..kkgkkkkkgkkRk.',
    '...kk.....kk.kRk',
    '..............k.',
    '................',
  ],
  Px.dog: [
    '................',
    '................',
    '...kk...........',
    '..kbbk..........',
    '.kbooOkkk.......',
    'kxoooooook......',
    'kkoowoooook.....',
    '.kkooooooook...k',
    '..kkkoooooookkok',
    '....koooooooooOk',
    '....kooOooooook.',
    '....kooookooook.',
    '....kok.kok.kok.',
    '....kk..kk..kk..',
    '................',
    '................',
  ],
  Px.mascot: [
    '..kk........kk..',
    '.kook......kook.',
    '.kobkkkkkkkkbok.',
    '..koooooooooook.',
    '.kooooooooooook.',
    '.koowxooooxwook.',
    '.kooooOOOOoooook',
    '.koooOkkkkOooook',
    '.kooooOrrOoooook',
    '..kooooooooooook',
    '.kkkoooooooookkk',
    'kookoooOOOooookk',
    'kookooOOOOOookok',
    'kkkkoooOOOooookk',
    '...kookkkkookk..',
    '...kkk....kkk...',
  ],
  Px.mannequin: [
    '................',
    '.....kkkkkk.....',
    '....kWWWWWWk....',
    '....kWWWWWWk....',
    '....kWWWWWWk....',
    '....kWWWWWWk....',
    '.....kWWWWk.....',
    '......kWWk......',
    '...kkkkWWkkkk...',
    '..kWWWWWWWWWWk..',
    '..kWkWWWWWWkWk..',
    '..kWkWWWWWWkWk..',
    '..kk.kWWWWk.kk..',
    '.....kWkkWk.....',
    '.....kWkkWk.....',
    '....kkkkkkkk....',
  ],
  Px.slimeMan: [
    '................',
    '.....kkkkkk.....',
    '....kTTTTTTk....',
    '...kTTwTTTTtk...',
    '...kTkxTTkxtk...',
    '...kttTTTTttk...',
    '...kttkkkktttk..',
    '..kkttttttttkk..',
    '.ktkkttttttkktk.',
    'kttkttttttttkttk',
    'ktk.kttnnttk.ktk',
    '.k..kttnnttk..k.',
    '....kttkkttk....',
    '...kttk..kttk...',
    '..kttttk.kttttk.',
    '..kkkkkk.kkkkkk.',
  ],
  Px.gnome: [
    '.......kk.......',
    '......krrk......',
    '.....krrrrk.....',
    '....krrrrrrk....',
    '...krrrrrrrRk...',
    '..kkkkkkkkkkkk..',
    '...kSSSSSSSSk...',
    '...kSKSSSSKSk...',
    '...kwSSRRSSwk...',
    '...kwwwwwwwwk...',
    '..kkkwwwwwwkkk..',
    '.kSkuukwwkuukSk.',
    '.kkkuuuuuuuukkk.',
    '...kuuukkuuuk...',
    '...kbbk..kbbk...',
    '...kkkk..kkkk...',
  ],
  // ------------------------------------------------------------ objets
  Px.paperclip: [
    '................',
    '................',
    '.....kkkkkk.....',
    '....kGGGGGGk....',
    '....kGkkkkGk....',
    '....kGkGGkGk....',
    '....kGkGkkGk....',
    '....kGkGk.kGk...',
    '....kGkGk.kGk...',
    '....kGkGk.kGk...',
    '....kGkkk.kGk...',
    '....kGGGk.kGk...',
    '.....kkk..kGk...',
    '..........kkk...',
    '................',
    '................',
  ],
  Px.duck: [
    '................',
    '................',
    '.....kkkk.......',
    '....kYYYYk......',
    '....kYxYYkkk....',
    '....kYYYYyyyk...',
    '.....kYYYkkk....',
    '..kk.kYYk.......',
    '.kYYkkYYYkk.....',
    '.kYYYYYYYYYk....',
    '.kYYYYYYYYYYk...',
    '..kyYYYYYYYyk...',
    '...kkyyyyykk....',
    '.....kkkkk......',
    '................',
    '................',
  ],
  Px.pan: [
    '................',
    '................',
    '.....kkkkk......',
    '....kDDDDDk.....',
    '...kDxxxxxDk....',
    '...kDxxxxxDk....',
    '...kDxxxxxDk....',
    '...kDxxxxxDk....',
    '....kDDDDDk.....',
    '.....kkkkk......',
    '.......kbk......',
    '.......kbk......',
    '.......kbk......',
    '.......kbk......',
    '.......kkk......',
    '................',
  ],
  Px.baguette: [
    '................',
    '............kk..',
    '...........kOk..',
    '..........kOsk..',
    '.........kOsk...',
    '........kOsok...',
    '.......kOsok....',
    '......kOsok.....',
    '.....kOsok......',
    '....kOsok.......',
    '...kOsok........',
    '..kOsok.........',
    '..kook..........',
    '..kkk...........',
    '................',
    '................',
  ],
  Px.umbrella: [
    '................',
    '.......kk.......',
    '.....kkrrkk.....',
    '...kkrrrrrrkk...',
    '..krrwrrrrrrrk..',
    '.krrrrrrrrrrrrk.',
    '.kkrkkrkkrkkrkk.',
    '..k.k.kGk.k.k...',
    '.......kGk......',
    '.......kGk......',
    '.......kGk......',
    '.......kGk......',
    '....kk.kGk......',
    '....kbkkbk......',
    '.....kbbk.......',
    '......kk........',
  ],
  Px.keyboard: [
    '................',
    '................',
    '................',
    '................',
    '.kkkkkkkkkkkkkk.',
    'kDDDDDDDDDDDDDDk',
    'kDwkwkwkwkwkwkDk',
    'kDkkkkkkkkkkkkDk',
    'kDwkwkwkwkwkwkDk',
    'kDkkkkkkkkkkkkDk',
    'kDwkwwwwwwkwkkDk',
    'kDDDDDDDDDDDDDDk',
    '.kkkkkkkkkkkkkk.',
    '................',
    '................',
    '................',
  ],
  Px.guitar: [
    '.............kk.',
    '............kbbk',
    '...........kbbk.',
    '..........kbbk..',
    '.........kbbk...',
    '........kbbk....',
    '...kkk.kbbk.....',
    '..kOOOkbbk......',
    '.kOOOOkbk.......',
    '.kOOkxxkOk......',
    'kOOOkxxkOOk.....',
    'kOOOOkkOOOk.....',
    'kOOOOOOOOOk.....',
    '.kOOOOOOOk......',
    '..kkkkkkk.......',
    '................',
  ],
  Px.chicken: [
    '................',
    '......kk........',
    '.....krrk.......',
    '....kYYYYk......',
    '...kYxYYYYk.....',
    '.kkkYYYYYYYk....',
    'kyyykYYYYYYYk...',
    '.kkkYYYYYYYYYk..',
    '....kYYYYYYYYYkk',
    '.....kYYYYYYYYYk',
    '......kYYYYYYYk.',
    '.......kkYYYkk..',
    '.........kyk....',
    '........kyyyk...',
    '........kkkkk...',
    '................',
  ],
  Px.mop: [
    '......kk........',
    '......kbk.......',
    '......kbk.......',
    '......kbk.......',
    '......kbk.......',
    '......kbk.......',
    '......kbk.......',
    '......kbk.......',
    '....kkkkkkk.....',
    '...kWWWWWWWk....',
    '..kWWkWWkWWWk...',
    '..kWkWWkWWkWk...',
    '.kWkWkWWkWWkWk..',
    '.kWkWkWkWkWkWk..',
    '.kk.k.k.k.k.kk..',
    '................',
  ],
  Px.trophy: [
    '................',
    '...kkkkkkkkkk...',
    '.kkkYYYYYYYYkkk.',
    'kYkkYwYYYYYYkkYk',
    'kYk.kYYYYYYk.kYk',
    '.kk.kYYYYYYk.kk.',
    '.....kYYYYk.....',
    '......kYYk......',
    '.......kk.......',
    '......kYYk......',
    '.....kyyyyk.....',
    '....kkkkkkkk....',
    '....kbbbbbbk....',
    '....kkkkkkkk....',
    '................',
    '................',
  ],
  Px.sunglasses: [
    '................',
    '................',
    '................',
    '................',
    '................',
    '.kkkkkkkkkkkkkk.',
    'kk.kkkkkkkkkk.kk',
    '...kxxxkkxxxk...',
    '...kxwxkkxwxk...',
    '...kxxxk.kxxk...',
    '....kkk...kk....',
    '................',
    '................',
    '................',
    '................',
    '................',
  ],
  Px.crown: [
    '................',
    '................',
    '................',
    '...k...kk...k...',
    '..kYk.kYYk.kYk..',
    '..kYYkYYYYkYYk..',
    '..kYYYYYYYYYYk..',
    '..kYrYYuYYYrYk..',
    '..kYYYYYYYYYYk..',
    '..kyyyyyyyyyyk..',
    '..kkkkkkkkkkkk..',
    '................',
    '................',
    '................',
    '................',
    '................',
  ],
  Px.sneakers: [
    '................',
    '................',
    '................',
    '................',
    '.....kkkk.......',
    '....kwwwwk......',
    '....kwrwwk......',
    '....kwwrwkk.....',
    '...kwwwwwwwkk...',
    '...kwrrrwwwwwk..',
    '..kwwwwwwwwwwwk.',
    '..kkkkkkkkkkkkk.',
    '..kRkRkRkRkRkRk.',
    '...kkkkkkkkkkk..',
    '................',
    '................',
  ],
  Px.cape: [
    '................',
    '....kkkkkkkk....',
    '...kYkkkkkkYk...',
    '...kmmmmmmmmk...',
    '..kmrrrrrrrrmk..',
    '..kmrrrrrrrrmk..',
    '.kmrrrrrrrrrrmk.',
    '.kmrrrrrrrrrrmk.',
    '.kmrrrrrrrrrrmk.',
    'kmrrrrrrrrrrrrmk',
    'kmrrrrrrrrrrrrmk',
    'kmrrrrrrrrrrrrmk',
    'kmmmrrmmmmrrmmmk',
    'kkkkmmkkkkmmkkkk',
    '....kk....kk....',
    '................',
  ],
  Px.phone: [
    '................',
    '.....kkkkkk.....',
    '....kKKKKKKk....',
    '....kKUUUUKk....',
    '....kKUwUUKk....',
    '....kKUUUUKk....',
    '....kKUUUUKk....',
    '....kKUUUUKk....',
    '....kKUUUUKk....',
    '....kKUUUUKk....',
    '....kKKKKKKk....',
    '....kKKggKKk....',
    '.....kkkkkk.....',
    '................',
    '................',
    '................',
  ],
  Px.cup: [
    '................',
    '.....W..W.......',
    '......W..W......',
    '.....W..W.......',
    '...kkkkkkkk.....',
    '...kwwwwwwkkk...',
    '...kbbbbbbk.k...',
    '...kwwwwwwk.k...',
    '...kwwrrwwkkk...',
    '...kwrrrrwk.....',
    '...kwwrwwwk.....',
    '....kwwwwk......',
    '.....kkkk.......',
    '................',
    '................',
    '................',
  ],
  Px.sandwich: [
    '................',
    '................',
    '................',
    '.......kk.......',
    '.....kkSSkk.....',
    '...kkSSSSSSkk...',
    '.kkSSSSSSSSSSkk.',
    'kSSSSSSSSSSSSSSk',
    'klllllllllllllkk',
    'krRrrRrrRrrRrrRk',
    'kYYYYYYYYYYYYYYk',
    'kSSSSSSSSSSSSSSk',
    '.kkkkkkkkkkkkkk.',
    '................',
    '................',
    '................',
  ],
  Px.donut: [
    '................',
    '................',
    '.....kkkkkk.....',
    '...kkPPPPPPkk...',
    '..kPPwPPYPPuPk..',
    '..kPrPPkkPPPPk..',
    '.kPPPPk..kPPYPk.',
    '.kPuPPk..kPPPPk.',
    '..kPPPPkkPPrPk..',
    '..kSPPYPPPPPSk..',
    '...kkSSSSSSkk...',
    '.....kkkkkk.....',
    '................',
    '................',
    '................',
    '................',
  ],
  Px.ticket: [
    '................',
    '................',
    '................',
    '.kkkkkkkkkkkkkk.',
    '.kYYYYYkYYYYYYk.',
    'kYYrrYYkYYYYYYYk',
    'kYrYYrYkYkkYkkYk',
    '.kYrrYYkYYYYYYk.',
    'kYYYYYYkYkkkYYYk',
    'kYYYYYYkYYYYYYYk',
    '.kkkkkkkkkkkkkk.',
    '................',
    '................',
    '................',
    '................',
    '................',
  ],
  Px.cake: [
    '................',
    '.......Y........',
    '.......y........',
    '......kRk.......',
    '......kRk.......',
    '...kkkkkkkkkk...',
    '..kwwwwwwwwwwk..',
    '..kwRwwRwwRwwk..',
    '..kPPPPPPPPPPk..',
    '..kSSSSSSSSSSk..',
    '..kPPPPPPPPPPk..',
    '..kSSSSSSSSSSk..',
    '..kkkkkkkkkkkk..',
    '.kGGGGGGGGGGGGk.',
    '..kkkkkkkkkkkk..',
    '................',
  ],
  Px.tape: [
    '................',
    '................',
    '.....kkkkkk.....',
    '...kkggggggkk...',
    '..kgggGGGGgggk..',
    '..kggkkkkkkggk..',
    '.kgggk....kgggk.',
    '.kgggk....kgggk.',
    '.kgggk....kgggk.',
    '..kggkkkkkkggk..',
    '..kgggGGGGgggkk.',
    '...kkggggggkkgk.',
    '.....kkkkkk.kgk.',
    '.............kk.',
    '................',
    '................',
  ],
  Px.battery: [
    '................',
    '......kkkk......',
    '......kGGk......',
    '....kkkkkkkk....',
    '....kYYYYYYk....',
    '....kYYkYYYk....',
    '....kYkkkYYk....',
    '....kYYkYYYk....',
    '....kKKKKKKk....',
    '....kKKKKKKk....',
    '....kKkkkKKk....',
    '....kKKKKKKk....',
    '....kKKKKKKk....',
    '....kkkkkkkk....',
    '................',
    '................',
  ],
  Px.bolt: [
    '................',
    '................',
    '....kkkkkkk.....',
    '...kGGGGGGGk....',
    '...kgGGGGGgk....',
    '...kggggggggk...',
    '....kkkkkkkk....',
    '......kGGk......',
    '......kgGk......',
    '......kGGk......',
    '......kgGk......',
    '......kGGk......',
    '......kgGk......',
    '.......kk.......',
    '................',
    '................',
  ],
  Px.sock: [
    '................',
    '.....kkkkkk.....',
    '.....kwrwrk.....',
    '.....kwwwwk.....',
    '.....kuuuuk.....',
    '.....kuwuuk.....',
    '.....kuuuuk.....',
    '.....kuuwuk.....',
    '.....kuuuuk.....',
    '....kuuuuuk.....',
    '..kkuuuwuuk.....',
    '.kuuuuuuuuk.....',
    '.kwwuuuuuk......',
    '..kkkkkkk.......',
    '................',
    '................',
  ],
  Px.spoon: [
    '................',
    '..........kkk...',
    '.........kGGGk..',
    '........kGwGGGk.',
    '........kGGGGGk.',
    '........kgGGGgk.',
    '.........kggGk..',
    '.........kkGk...',
    '........kGk.....',
    '.......kGk......',
    '......kGk.......',
    '.....kGk........',
    '....kGk.........',
    '...kgk..........',
    '...kk...........',
    '................',
  ],
  Px.starWand: [
    '..........k.....',
    '.........kYk....',
    '......kkkYYYkkk.',
    '.......kYYwYYk..',
    '........kYYYk...',
    '.......kYkkkYk..',
    '.......kk...kk..',
    '.......kPk......',
    '......kPk.......',
    '.....kPk........',
    '....kPk.........',
    '...kPk..........',
    '..kPk...........',
    '..kk............',
    '................',
    '................',
  ],
  Px.book: [
    '................',
    '..kkkkkkkkkkkk..',
    '.kzppppppppppk..',
    '.kzppYYYYYpppk..',
    '.kzppYppYYpppk..',
    '.kzppYYYYYpppk..',
    '.kzpppppppppkk..',
    '.kzppppppppkwk..',
    '.kzpppppppkwwk..',
    '.kzppppppkwwwk..',
    '.kzpppppkwwwkk..',
    '.kzppppkwwwk....',
    '.kzzzzzkkkk.....',
    '..kkkkkk........',
    '................',
    '................',
  ],
  Px.headphones: [
    '................',
    '....kkkkkkkk....',
    '...kDDDDDDDDk...',
    '..kDk......kDk..',
    '.kDk........kDk.',
    '.kDk........kDk.',
    '.kDk........kDk.',
    'kkkkk......kkkkk',
    'krrrk......krrrk',
    'krRrk......krRrk',
    'krrrk......krrrk',
    'kkkkk......kkkkk',
    '................',
    '................',
    '................',
    '................',
  ],
  // ------------------------------------------------------------ décor
  Px.grate: [
    '................',
    '.kkkkkkkkkkkkkk.',
    '.kDDDDDDDDDDDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDxDxDxDxDxDDk.',
    '.kDDDDDDDDDDDDk.',
    '.kkkkkkkkkkkkkk.',
    '................',
    '................',
  ],
  Px.pipe: [
    '................',
    '..kkkk....kkkk..',
    '..kggk....kggk..',
    '.kkggkkkkkkggkk.',
    '.kgGggggggggGgk.',
    '.kgGgDDDDDDgGgk.',
    '.kkggkkkkkkggkk.',
    '..kggk.kk.kggk..',
    '..kggk.kL.kggk..',
    '..kggk.kLk.ggk..',
    '..kggk..LkkGgk..',
    '.kkggkk.L.kggkk.',
    '.kgggggk..kgggk.',
    '.kkkkkkk..kkkkk.',
    '................',
    '................',
  ],
  Px.puddle: [
    '................',
    '................',
    '................',
    '................',
    '.......LLL......',
    '....LLnnnnnL....',
    '...LnnTnnnnnL...',
    '..LnnnnnnnnnnL..',
    '..LnnnnnTnnnnL..',
    '...LnnnnnnnnL...',
    '....LLLnnnLL....',
    '.......LL.......',
    '................',
    '................',
    '................',
    '................',
  ],
  Px.bones: [
    '................',
    '................',
    '................',
    '................',
    '................',
    '.kk.........kk..',
    'kWWk.......kWWk.',
    '.kWWk.....kWWk..',
    '..kWWk...kWWk...',
    '...kWWk.kWWk....',
    '....kWWkWWk.....',
    '...kkWWWWWkk....',
    '..kWWk...kWWk...',
    '...kk.....kk....',
    '................',
    '................',
  ],
  Px.trash: [
    '................',
    '.....kkkkkk.....',
    '....kggggggk....',
    '..kkkkkkkkkkkk..',
    '..kGGGGGGGGGGk..',
    '..kkkkkkkkkkkk..',
    '...kgGgGgGgGk...',
    '...kgGgGgGgGk...',
    '...kgGgGgGgGk...',
    '...kgGgGgGgGk...',
    '...kgGgGgGgGk...',
    '...kgGgGgGgGk...',
    '...kgggggggggk..',
    '....kkkkkkkkk...',
    '................',
    '................',
  ],
  Px.bench: [
    '................',
    '................',
    '................',
    '..kkkkkkkkkkkk..',
    '.kOOOOOOOOOOOOk.',
    '.kkkkkkkkkkkkkk.',
    '.kOOOOOOOOOOOOk.',
    '.kkkkkkkkkkkkkk.',
    '.kOOOOOOOOOOOOk.',
    '.kooooooooooook.',
    '.kkkkkkkkkkkkkk.',
    '..kDk......kDk..',
    '..kDk......kDk..',
    '..kkk......kkk..',
    '................',
    '................',
  ],
  Px.plant: [
    '................',
    '.....kk..kk.....',
    '....kllkkllk....',
    '..kkllLlllLlkk..',
    '.klllLllkllLllk.',
    '.kLlllkllllllLk.',
    '..klLlllLlllLk..',
    '...kkLllllLkk...',
    '.....kkLLkk.....',
    '....kkkkkkkk....',
    '....koooooOk....',
    '....kooOooOk....',
    '.....kooooOk....',
    '.....kooooOk....',
    '.....kkkkkkk....',
    '................',
  ],
  Px.horse: [
    '.......kk.......',
    '.......kk.......',
    '....kkkkk.......',
    '...kwwwwrk......',
    '..kwxwwwwrk.....',
    '.kwwwwwwwrrk....',
    '.kkkkwwwwwrrk...',
    '.....kwwwwwwk...',
    '.....kwwwwwwwkk.',
    '....kwwwwwwwwwk.',
    '....kwkwwkkwwkrk',
    '....kk.kk..kk..k',
    '.......kk.......',
    '.......kk.......',
    '.....kkYYkk.....',
    '.....kkkkkk.....',
  ],
  Px.popcorn: [
    '....kkkkkkkk....',
    '...kwYwYwYwYk...',
    '..kYwYwYwYwYwk..',
    '..kkkkkkkkkkkk..',
    '..krwrwrwrwrwk..',
    '..krwrwrwrwrwk..',
    '..kkkkkkkkkkkk..',
    '..kUWUWUWUWUWk..',
    '..kWUWUWUWUWUk..',
    '..kkkkkkkkkkkk..',
    '..krrrrrrrrrrk..',
    '..krkkkkkkkkrk..',
    '..kkk......kkk..',
    '.kKk........kKk.',
    '..k..........k..',
    '................',
  ],
  Px.balloons: [
    '..kkk...kkk.....',
    '.kuuuk.kYYYk....',
    '.kuwuk.kYwYk.kk.',
    '.kuuuk.kYYYkkPPk',
    '..kuk...kYk.kPwk',
    '...k.....k..kPPk',
    '...k.....k...kk.',
    '....k...k....k..',
    '.....k.k....k...',
    '......k....k....',
    '......k...k.....',
    '.......k.k......',
    '........k.......',
    '.......kGk......',
    '.......kkk......',
    '................',
  ],
  Px.rack: [
    '................',
    '.kkkkkkkkkkkkkk.',
    '.kGGGGGGGGGGGGk.',
    '.kkkkkkkkkkkkkk.',
    '..kk.kk.kk.kk...',
    '.krrkkuukYYkPPk.',
    '.krrkkuukYYkPPk.',
    '.krrkkuukYYkPPk.',
    '.krrkkuukYYkPPk.',
    '.kkkkkkkkkkkkkk.',
    '.kGk........kGk.',
    '.kGk........kGk.',
    '.kGk........kGk.',
    'kkkkk......kkkkk',
    '................',
    '................',
  ],
  Px.spotlight: [
    '................',
    '....kkkkkkkk....',
    '...kKKKKKKKKk...',
    '..kKKKKKKKKKKk..',
    '..kKYYYYYYYYKk..',
    '..kKYwwwwwwYKk..',
    '..kKYYYYYYYYKk..',
    '...kkkkkkkkkk...',
    '.......kk.......',
    '.......kk.......',
    '.......kk.......',
    '......kKKk......',
    '.....kk..kk.....',
    '....kk....kk....',
    '...kk......kk...',
    '................',
  ],
  Px.tripod: [
    '................',
    '....kkkkkkkk....',
    '...kKKKKKKKKkkk.',
    '...kKKKKKKKKKUk.',
    '...kKKrKKKKKKUk.',
    '...kKKKKKKKKkkk.',
    '....kkkkkkkk....',
    '.......kk.......',
    '.......kk.......',
    '......kkkk......',
    '.....kk..kk.....',
    '.....k.kk.k.....',
    '....kk.kk.kk....',
    '....k..kk..k....',
    '...kk..kk..kk...',
    '................',
  ],
  Px.chair: [
    '................',
    '..kk........kk..',
    '..kOkkkkkkkkOk..',
    '..kOKKKKKKKKOk..',
    '..kOKwKwKKwKOk..',
    '..kOKKKKKKKKOk..',
    '..kOkkkkkkkkOk..',
    '..kOk......kOk..',
    '.kkkkkkkkkkkkkk.',
    '.kKKKKKKKKKKKKk.',
    '.kkkkkkkkkkkkkk.',
    '..kOk......kOk..',
    '...kOk....kOk...',
    '....kOk..kOk....',
    '...kk......kk...',
    '................',
  ],
  Px.cables: [
    '................',
    '................',
    '..kk............',
    '.kKKk...........',
    'kK..Kk......kk..',
    'kK...Kkk...kKKk.',
    '.kK....KKkkK..Kk',
    '..kKK....KK....K',
    '....kKKk....kKKk',
    '.......KKkkkK...',
    '..........kK....',
    '...........kK...',
    '............kKk.',
    '..............kk',
    '................',
    '................',
  ],
  Px.desk: [
    '................',
    '.....kkkkkkk....',
    '....kKKKKKKKk...',
    '....kKUUUUUKk...',
    '....kKUwUUUKk...',
    '....kKUUUUUKk...',
    '....kkkkkkkkk...',
    'kkkkkkkkkkkkkkkk',
    'kOOOOOOOOOOOOOOk',
    'koooooooooooooOk',
    'kkkkkkkkkkkkkkkk',
    'kok..........kok',
    'kok..........kok',
    'kok..........kok',
    'kkk..........kkk',
    '................',
  ],
  Px.cabinet: [
    '..kkkkkkkkkkkk..',
    '..kgggggggggGk..',
    '..kgkkkkkkkkGk..',
    '..kgkGGkkGGkGk..',
    '..kgkkkkkkkkGk..',
    '..kggggggggggk..',
    '..kgkkkkkkkkGk..',
    '..kgkGGkkGGkGk..',
    '..kgkkkkkkkkGk..',
    '..kggggggggggk..',
    '..kgkkkkkkkkGk..',
    '..kgkGGkkGGkGk..',
    '..kgkkkkkkkkGk..',
    '..kggggggggggk..',
    '..kkkkkkkkkkkk..',
    '................',
  ],
  Px.cooler: [
    '.....kkkkkk.....',
    '....kUUUUUUk....',
    '...kUUwUUUUUk...',
    '...kUUwUUUUUk...',
    '...kUUUUUUUUk...',
    '....kUUUUUUk....',
    '...kkkkkkkkkk...',
    '...kWWWWWWWWk...',
    '...kWkrkkukWk...',
    '...kWWWWWWWWk...',
    '...kWWWWWWWWk...',
    '...kWWWWWWWWk...',
    '...kWWWWWWWWk...',
    '...kGGGGGGGGk...',
    '...kkkkkkkkkk...',
    '................',
  ],
  Px.papers: [
    '................',
    '................',
    '................',
    '.....kkkkkkk....',
    '....kwwwwwwwk...',
    '...kkkkkkkkkkk..',
    '...kwwwwwwwwwk..',
    '..kkkkkkkkkkkk..',
    '..kwwwwwwwwwwk..',
    '..kwkkkkkkkwwk..',
    '..kkkkkkkkkkkkk.',
    '.kwwwwwwwwwwwwk.',
    '.kwkkkkkkwwwwwk.',
    '.kkkkkkkkkkkkkk.',
    '................',
    '................',
  ],
  Px.redBarrel: [
    '....kkkkkkkk....',
    '...kmmmmmmmmk...',
    '..kmrrrrrrrrmk..',
    '..kkkkkkkkkkkk..',
    '..krrrrrrrrrrk..',
    '..krrrkYYkrrrk..',
    '..krrkYxxYkrrk..',
    '..krrkYxxYkrrk..',
    '..krrrkYYkrrrk..',
    '..krrrrrrrrrrk..',
    '..kkkkkkkkkkkk..',
    '..krrrrrrrrrrk..',
    '..kmrrrrrrrrmk..',
    '...kmmmmmmmmk...',
    '....kkkkkkkk....',
    '................',
  ],
  Px.crate: [
    '................',
    '.kkkkkkkkkkkkkk.',
    '.kOOOOOOOOOOOOk.',
    '.kOkkkkkkkkkkOk.',
    '.kOkOoooooOkOOk.',
    '.kOkoOooooOOkOk.',
    '.kOkooOooOookOk.',
    '.kOkoooOOoookOk.',
    '.kOkoooOOoookOk.',
    '.kOkooOooOookOk.',
    '.kOkoOooooOokOk.',
    '.kOkOoooooOOkOk.',
    '.kOkkkkkkkkkkOk.',
    '.kOOOOOOOOOOOOk.',
    '.kkkkkkkkkkkkkk.',
    '................',
  ],
  Px.rug: [
    '................',
    '................',
    '.y.y.y.y.y.y.y..',
    '.mmmmmmmmmmmmmm.',
    '.mrrrrrrrrrrrrm.',
    '.mryyyyyyyyyyrm.',
    '.mrymmmmmmmmyrm.',
    '.mrymrrrrrrmyrm.',
    '.mrymrrrrrrmyrm.',
    '.mrymmmmmmmmyrm.',
    '.mryyyyyyyyyyrm.',
    '.mrrrrrrrrrrrrm.',
    '.mmmmmmmmmmmmmm.',
    '.y.y.y.y.y.y.y..',
    '................',
    '................',
  ],
  Px.tapeMark: [
    '................',
    '................',
    '..YY........YY..',
    '..YYY......YYY..',
    '...YYY....YYY...',
    '....YYY..YYY....',
    '.....YYYYYY.....',
    '......YYYY......',
    '......YYYY......',
    '.....YYYYYY.....',
    '....YYY..YYY....',
    '...YYY....YYY...',
    '..YYY......YYY..',
    '..YY........YY..',
    '................',
    '................',
  ],
  Px.mushrooms: [
    '................',
    '................',
    '................',
    '................',
    '..........kkk...',
    '.........kRwRk..',
    '..kkkk..kRRRRRk.',
    '.kRwRRk.kkkkkkk.',
    'kRRRRwRk..kWk...',
    'kkkkkkkk..kWk...',
    '...kWk....kWk...',
    '...kWk...kkkkk..',
    '..kkkkk.........',
    '................',
    '................',
    '................',
  ],
};

// ================================================================== Personnages composés

const _hero = 85, _bald = 86, _gym = 87, _clownBase = 88, _knight = 96, _guard = 97, _clerkBase = 98;
const _lady = 99, _chefBase = 100, _cyclops = 109, _hood = 111, _bandit = 112, _rat = 123, _mage = 84;
const _ghost = 121;

const _composites = <int, Composite>{
  Px.clown: Composite(_hero, recolor: {'G': 'Y', 'g': 'y', 'o': 'P', 'b': 'p', 'S': 'w', 's': 'W', 'h': 'W'},
      layers: [_clownHair]),
  Px.juggler: Composite(_clownBase, recolor: {'G': 'P', 'g': 'p'}, layers: [_jesterHat]),
  Px.medic: Composite(_clerkBase, recolor: {'D': 'r', 'G': 'w', 'g': 'W'}, layers: [_medicCap]),
  Px.promoter: Composite(_clerkBase, recolor: {'G': 'Y', 'g': 'y', 'D': 'u'}, layers: [_megaphone]),
  Px.paparazzi: Composite(_bandit, recolor: {'n': 'K', 'l': 'D'}, layers: [_cap, _camera]),
  Px.cameraman: Composite(_bald, recolor: {'S': 'l', 's': 'L', 'e': 'l', 'h': 'L'}, layers: [_shoulderCamera]),
  Px.fan: Composite(_lady, recolor: {'p': 'P', 'z': 'p'}, layers: [_heartBand]),
  Px.stuntdouble: Composite(_hero, recolor: {'G': 'w', 'g': 'W', 'o': 'r'}, layers: [_starHelmet]),
  Px.makeup: Composite(_lady, recolor: {'o': 'p', 'b': 'z', 'O': 'P'}, layers: [_brush]),
  Px.intern: Composite(_clerkBase, recolor: {'G': 'W', 'g': 'a', 'D': 'K'}, layers: [_tieCup]),
  Px.stampDemon: Composite(_hood, recolor: {'b': 'm', 'o': 'r', 'O': 'R'}, layers: [_horns, _stamp]),
  Px.auditor: Composite(_cyclops, recolor: {'s': 'g', 'S': 'G', 'h': 'a', 'e': 'G'}, layers: [_glassesTie]),
  Px.shopper: Composite(_clerkBase, recolor: {'G': 'P', 'g': 'p'}, layers: [_bags]),
  Px.santa: Composite(_hero, recolor: {'G': 'r', 'g': 'm', 'o': 'w', 'b': 'W'}, layers: [_santaHat]),
  Px.perfume: Composite(_lady, recolor: {'p': 'K', 'z': 'x', 'P': 'v'}, layers: [_spray]),
  Px.boom: Composite(_bald, recolor: {'G': 'K', 'g': 'v'}, layers: [_boomPole, _headset]),
  Px.manager: Composite(_clerkBase, recolor: {'G': 'K', 'g': 'v', 'D': 'x'}, layers: [_headset, _redTie]),
  Px.ratKing: Composite(_rat, recolor: {'o': 'g', 'O': 'G', 's': 'R'}, layers: [_crown]),
  Px.bobo: Composite(_clownBase, recolor: {'G': 'r', 'g': 'm'}, layers: [_flames, _clownHair]),
  Px.diva: Composite(_lady, recolor: {'p': 'y', 'z': 'o', 'P': 'Y'}, layers: [_tiaraMic]),
  Px.director: Composite(_hood, recolor: {'b': 'K', 'o': 'v', 'O': 'D'}, layers: [_horns, _redTie]),
  Px.supremeGuard: Composite(_guard, recolor: {'G': 'Y', 'g': 'y'}, layers: [_guardShades]),
  // --- évolutions
  Px.thor: Composite(_hero, recolor: {'G': 'u', 'g': 'f', 'o': 'r', 'b': 'm'}, layers: [_wingedHelmet, _hammer]),
  Px.angel: Composite(_hero, recolor: {'G': 'w', 'g': 'W', 'o': 'Y', 'b': 'y'}, layers: [_halo]),
  Px.tiefling: Composite(_hero,
      recolor: {'S': 'R', 's': 'r', 'h': 'm', 'e': 'R', 'G': 'x', 'g': 'K', 'o': 'x', 'b': 'K'},
      layers: [_horns, _tail]),
  Px.alchemist: Composite(_chefBase, recolor: {'G': 'l', 'g': 'L'}, layers: [_gogglesFlask]),
  Px.smith: Composite(_gym, recolor: {'G': 'D', 'g': 'v'}, layers: [_apron, _hammer]),
  Px.mage: Composite(_mage, recolor: {'p': 'u', 'P': 'U', 'z': 'f'}, layers: [_starSparkle]),
  Px.ratMan: Composite(_hero, recolor: {'S': 'G', 's': 'g', 'h': 'a', 'e': 'G', 'o': 'g', 'b': 'D'},
      layers: [_ratEars]),
  Px.star: Composite(_lady, recolor: {'p': 'Y', 'z': 'y', 'P': 'w'}, layers: [_starSparkle]),
  Px.cyborg: Composite(_hero, recolor: {'G': 'D', 'g': 'v'}, layers: [_robot]),
  Px.ghostTemp: Composite(_ghost, recolor: {'G': 'U', 'g': 'u'}, layers: [_ghostTie]),
  Px.cartKnight: Composite(_knight, recolor: {'G': 'Y', 'g': 'y'}, layers: [_cartShield]),
  Px.elf: Composite(_hero, recolor: {'G': 'l', 'g': 'L', 'o': 'Y', 'b': 'y'}, layers: [_elfHood]),
  Px.sandwichMan: Composite(_hero, layers: [_sandwichBoards]),
  Px.vampire: Composite(_hero, recolor: {'S': 'W', 's': 'G', 'h': 'a', 'e': 'W', 'G': 'x', 'g': 'K', 'o': 'x', 'b': 'K'},
      layers: [_fangsCape]),
};

// ================================================================== Tuiles générées

int _h(int x, int y, int s) {
  var h = (x * 374761393 + y * 668265263 + s * 2147483647) & 0xffffffff;
  h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff;
  return (h ^ (h >> 16)) & 0x7fffffff;
}

/// Une tuile générée : couleur de chaque pixel.
typedef _TileFn = int Function(int x, int y);

int _c(String ch) => pixelPalette[ch]!;

int _shade(int argb, double k) {
  int ch(int v) => (v * k).round().clamp(0, 255);
  return 0xFF000000 | (ch((argb >> 16) & 0xff) << 16) | (ch((argb >> 8) & 0xff) << 8) | ch(argb & 0xff);
}

_TileFn _tileFn(int index) {
  final rel = index - Px.tilesStart;
  final zone = rel ~/ 6, v = rel % 6;
  final wall = v >= 4;
  switch (zone) {
    case 0: // Égouts : pavés humides et mousse ; briques moussues.
      if (wall) {
        return (x, y) {
          final row = y ~/ 4, off = row.isOdd ? 4 : 0;
          final mortar = y % 4 == 3 || (x + off) % 8 == 7;
          if (mortar) return _c('k');
          final moss = _h(x, y, v + 7) % 11 == 0 || (y < 4 && _h(x, row, v) % 3 == 0 && y % 4 == 0);
          if (moss) return _c(_h(x, y, 3).isEven ? 'L' : 'n');
          return y % 4 == 0 ? _c('d') : _c(_h(x ~/ 8, row, v) % 2 == 0 ? 'D' : 'v');
        };
      }
      return (x, y) {
        final cx = (x + (y ~/ 5).isOdd.toInt * 3) % 6, cy = y % 5;
        if (cx == 5 || cy == 4) return _shade(_c('D'), 0.7);
        final n = _h(x, y, v);
        if (v == 3 && n % 7 == 0) return _c('L');
        if (n % 23 == 0) return _c('a');
        final base = _h((x + (y ~/ 5).isOdd.toInt * 3) ~/ 6, y ~/ 5, v) % 3;
        return [_c('g'), _shade(_c('g'), 0.9), _shade(_c('a'), 0.85)][base];
      };
    case 1: // Parc : herbe fleurie, allée de gravier ; haie taillée.
      if (wall) {
        return (x, y) {
          final n = _h(x, y, v + 30);
          if (y >= 13) return y == 13 ? _c('k') : _c('b');
          if (n % 5 == 0) return _c('L');
          if (n % 7 == 0) return _c('l');
          if (v == 5 && n % 31 == 0) return _c('R');
          return _shade(_c('L'), 0.8);
        };
      }
      if (v == 3) {
        return (x, y) {
          final n = _h(x, y, 99);
          if (n % 9 == 0) return _c('g');
          if (n % 13 == 0) return _c('O');
          return n % 2 == 0 ? _c('s') : _c('O');
        };
      }
      return (x, y) {
        final n = _h(x, y, v + 40);
        if (v == 1 && (x - 7).abs() + (y - 8).abs() <= 1) return (x == 7 && y == 8) ? _c('Y') : _c('w');
        if (v == 2 && (x - 4).abs() + (y - 11).abs() <= 1) return (x == 4 && y == 11) ? _c('y') : _c('R');
        if (n % 6 == 0) return _shade(_c('l'), 1.1);
        if (n % 5 == 0) return _c('L');
        return _c('l');
      };
    case 2: // Centre commercial : carrelage en damier brillant ; vitrines.
      if (wall) {
        return (x, y) {
          if (y <= 1 || y >= 14 || x == 0 || x == 15) return _c('D');
          if (y == 2 || y == 13) return _c('k');
          if (x == 7 || x == 8) return v == 5 ? _c('y') : _c('g');
          final shine = (x - y + 20) % 9 == 0 || (x - y + 21) % 9 == 0;
          return shine ? _c('W') : (v == 4 ? _c('U') : _shade(_c('U'), 0.85));
        };
      }
      return (x, y) {
        final checker = ((x ~/ 8) + (y ~/ 8)).isEven;
        if (x % 8 == 0 || y % 8 == 0) return _c('a');
        final base = checker ? _c('W') : (v == 2 ? _c('U') : _c('G'));
        if (v == 3 && x % 8 == 2 && y % 8 == 2) return _c('w');
        return base;
      };
    case 3: // Plateau télé : moquette sombre, marques de scotch ; rideaux noirs.
      if (wall) {
        return (x, y) {
          final fold = x % 4;
          final c = fold == 0 ? _c('x') : (fold == 2 ? _c('z') : _shade(_c('z'), 0.75));
          if (v == 5 && y < 3) return y == 2 ? _c('k') : _c('y');
          return c;
        };
      }
      return (x, y) {
        final n = _h(x, y, v + 70);
        if (v == 1 && (y == 7 || y == 8) && x > 2 && x < 13) return _c('Y');
        if (v == 2 && (x == y || x == 15 - y) && x > 4 && x < 11) return _c('Y');
        if (n % 9 == 0) return _shade(_c('p'), 0.85);
        return (x + y).isEven ? _shade(_c('p'), 0.62) : _shade(_c('p'), 0.7);
      };
    default: // Administration : moquette de bureau ; cloisons beiges.
      if (wall) {
        return (x, y) {
          if (y == 15 || x == 15) return _c('c');
          if (x == 0 || y == 0) return _c('e');
          if (v == 5 && y >= 4 && y <= 8 && x >= 4 && x <= 11) {
            return (x == 4 || x == 11 || y == 4 || y == 8) ? _c('k') : (y == 6 ? _c('r') : _c('w'));
          }
          return _h(x, y, 5) % 13 == 0 ? _c('h') : _c('S');
        };
      }
      return (x, y) {
        final n = _h(x, y, v + 90);
        if (x % 8 == 0 || y % 8 == 0) return _shade(_c('d'), 0.85);
        if (v == 3 && x > 3 && x < 7 && y > 9 && y < 13) return _c('b');
        if (n % 5 == 0) return _shade(_c('d'), 1.15);
        return v == 2 ? _shade(_c('d'), 0.92) : _c('d');
      };
  }
}

int _waterPixel(int x, int y, {required bool edge}) {
  if (edge && y < 3) return y == 2 ? _c('L') : _c('v');
  final wave = (x + y * 2) % 8 == 0 && y % 4 == 1;
  if (wave) return _c('T');
  return _h(x ~/ 3, y ~/ 3, 11) % 4 == 0 ? _shade(_c('n'), 0.8) : _shade(_c('n'), 0.65);
}

extension on bool {
  int get toInt => this ? 1 : 0;
}

// ================================================================== Cuisson

/// Ajoute les sprites maison sous la planche Kenney ([sheet] : RGBA, [width] x [height] pixels).
/// Renvoie la nouvelle planche (même largeur, lignes ajoutées).
({Uint8List rgba, int width, int height}) bakeSheet(Uint8List sheet, int width, int height) {
  const cols = 12, tile = 16;
  final rows = (Px.end + cols - 1) ~/ cols;
  final h = rows * tile;
  final out = Uint8List(width * h * 4);
  out.setRange(0, sheet.length, sheet);

  // Couleur ARGB → caractère de palette (pour recolorer les sprites Kenney).
  final reverse = <int, String>{for (final e in pixelPalette.entries) e.value & 0xFFFFFF: e.key};
  reverse[0xE19A65] = 'h';

  int read(int index, int x, int y) {
    final px = (index % cols) * tile + x, py = (index ~/ cols) * tile + y;
    final o = (py * width + px) * 4;
    return (out[o + 3] << 24) | (out[o] << 16) | (out[o + 1] << 8) | out[o + 2];
  }

  void write(int index, int x, int y, int argb) {
    final px = (index % cols) * tile + x, py = (index ~/ cols) * tile + y;
    final o = (py * width + px) * 4;
    out[o] = (argb >> 16) & 0xff;
    out[o + 1] = (argb >> 8) & 0xff;
    out[o + 2] = argb & 0xff;
    out[o + 3] = (argb >> 24) & 0xff;
  }

  void drawGrid(int index, List<String> grid) {
    for (var y = 0; y < tile; y++) {
      for (var x = 0; x < tile; x++) {
        final ch = grid[y][x];
        if (ch == '.') continue;
        write(index, x, y, pixelPalette[ch]!);
      }
    }
  }

  _drawn.forEach(drawGrid);
  _composites.forEach((index, c) {
    for (var y = 0; y < tile; y++) {
      for (var x = 0; x < tile; x++) {
        final src = read(c.base, c.flip ? tile - 1 - x : x, y);
        if ((src >> 24) == 0) continue;
        final ch = reverse[src & 0xFFFFFF];
        final to = ch == null ? null : c.recolor[ch];
        write(index, x, y, to == null ? src : pixelPalette[to]!);
      }
    }
    for (final l in c.layers) {
      drawGrid(index, l);
    }
  });
  for (var i = Px.tilesStart; i < Px.water; i++) {
    final fn = _tileFn(i);
    for (var y = 0; y < tile; y++) {
      for (var x = 0; x < tile; x++) {
        write(i, x, y, fn(x, y));
      }
    }
  }
  for (var y = 0; y < tile; y++) {
    for (var x = 0; x < tile; x++) {
      write(Px.water, x, y, _waterPixel(x, y, edge: false));
      write(Px.waterEdge, x, y, _waterPixel(x, y, edge: true));
    }
  }
  return (rgba: out, width: width, height: h);
}

/// Pour les tests : toutes les grilles dessinées (dessins et accessoires) font 16 x 16
/// et n'utilisent que des couleurs de la palette.
Iterable<List<String>> get allPixelGrids sync* {
  yield* _drawn.values;
  for (final c in _composites.values) {
    yield* c.layers;
  }
}
