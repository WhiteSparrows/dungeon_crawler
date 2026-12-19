import 'items.dart';
import 'status.dart';

// =================================================================== styles d'armes

/// Geste propre à chaque famille d'armes : changer d'arme change la façon de se battre.
enum WeaponStyle {
  fists('Poings', 'Mains nues : la Bagarre progresse deux fois plus vite.'),
  sword('Épée', "FENTE : avancer vers un ennemi à 2 cases (ligne libre) fait un pas et frappe dans la foulée."),
  spear('Lance', "ALLONGE : frappe à 2 cases sans bouger, et embroche aussi l'ennemi placé derrière (70 %)."),
  sweep('Balayage', "BALAYAGE : touche aussi les deux cases de part et d'autre de la cible (60 %)."),
  daggers('Dagues', 'DOUBLE COUP : deux frappes à 55 %, chacune peut être critique ou empoisonner.'),
  hammer('Marteau', "RECUL : un coup lourd repousse d'une case. Contre un mur ou un autre monstre : dégâts bonus et étourdi."),
  whip('Fouet', "LASSO : attrape un ennemi à 2 cases et le tire contre vous (70 %)."),
  axe('Hache', "ENCHAÎNEMENT : achever un ennemi déclenche un coup gratuit sur un autre ennemi au contact."),
  staff('Bâton', 'CANALISATION : chaque coup au contact rend 1 mana (dégâts -15 %).');

  const WeaponStyle(this.label, this.desc);
  final String label;
  final String desc;
}

const Map<String, WeaponStyle> _styles = {
  'butter_knife': WeaponStyle.daggers,
  'venom_dagger': WeaponStyle.daggers,
  'taser': WeaponStyle.daggers,
  'stapler': WeaponStyle.daggers,
  'bent_spoon': WeaponStyle.daggers,
  'cosplay_sword': WeaponStyle.sword,
  'guard_sword': WeaponStyle.sword,
  'flaming_blade': WeaponStyle.sword,
  'stale_baguette': WeaponStyle.sword,
  'garden_machete': WeaponStyle.axe,
  'lumberjack_axe': WeaponStyle.axe,
  'double_axe': WeaponStyle.axe,
  'intern_staff': WeaponStyle.staff,
  'teleshop_scepter': WeaponStyle.staff,
  'confetti_staff': WeaponStyle.staff,
  'meeting_hammer': WeaponStyle.hammer,
  'frying_pan': WeaponStyle.hammer,
  'keyboard': WeaponStyle.hammer,
  'trophy_club': WeaponStyle.hammer,
  'parade_spear': WeaponStyle.spear,
  'umbrella_halberd': WeaponStyle.spear,
  'mop': WeaponStyle.sweep,
  'guitar': WeaponStyle.sweep,
  'mic': WeaponStyle.whip,
  'rubber_chicken': WeaponStyle.whip,
};

/// Style d'une arme de contact (variantes à suffixe comprises).
WeaponStyle styleOf(ItemDef? w) {
  if (w == null) return WeaponStyle.fists;
  final known = _styles[w.id.split('~').first];
  if (known != null) return known;
  return switch (w.damageKind) {
    DamageKind.blunt => WeaponStyle.hammer,
    DamageKind.pierce => WeaponStyle.spear,
    DamageKind.magic => WeaponStyle.staff,
    _ => WeaponStyle.sword,
  };
}

// =================================================================== attaques de zone

enum ZoneShape {
  /// Croix de 3 cases dans les 4 directions autour du monstre.
  cross,

  /// Ligne de 6 cases vers le joueur.
  line,

  /// Bloc 2x2 dont le joueur (position actuelle) occupe un coin.
  splash,

  /// Anneau à 2 cases du monstre : sûr au contact ou au loin.
  ring,

  /// Damier dans un rayon de 3 : un pas suffit pour se mettre à l'abri.
  checker,
}

/// Attaque de zone annoncée un tour à l'avance (cases marquées au sol).
class ZonePattern {
  const ZonePattern(this.id, this.shape, this.announce, this.hit,
      {this.power = 1.4, this.status, this.color = 0xFFFF6030});
  final String id;
  final ZoneShape shape;

  /// Annonce (« {m} » = le monstre).
  final String announce;

  /// Ce qui arrive aux cases touchées.
  final String hit;
  final double power;
  final Status? status;
  final int color;
}

const zonePatterns = <ZonePattern>[
  ZonePattern('sludge', ZoneShape.splash, '{m} prend une grande inspiration... la flaque va gicler !',
      'SPLASH ! Une vague de gadoue.', status: Status.poison, color: 0xFF8BC34A),
  ZonePattern('confetti', ZoneShape.cross, '{m} arme ses canons à confettis dans les quatre directions !',
      'Rafale de confettis !', power: 1.1, status: Status.embarrassed, color: 0xFFFF7AD9),
  ZonePattern('laser', ZoneShape.line, "{m} vise : un trait rouge s'allume au sol...", 'ZAP ! Le rayon brûle tout.',
      power: 1.6, status: Status.burn, color: 0xFFFF3030),
  ZonePattern('paper', ZoneShape.line, '{m} se met à vrombir : bourrage papier imminent !',
      'Une rafale de feuilles A4 tranchantes !', color: 0xFFE0E0E0),
  ZonePattern('juggle', ZoneShape.splash, '{m} lance ses quilles en l\'air... elles vont retomber là !',
      'Pluie de quilles !', power: 1.3, status: Status.stun, color: 0xFFFFC94D),
  ZonePattern('stamp', ZoneShape.splash, '{m} lève un tampon géant au-dessus de vous...',
      'TAMPONNÉ ! « REFUSÉ ».', power: 1.5, status: Status.stun, color: 0xFFB0B0FF),
  ZonePattern('perfume', ZoneShape.ring, "{m} s'apprête à vaporiser un nuage d'eau de toilette tout autour.",
      'Nuage de parfum : on suffoque !', power: 1.0, status: Status.poison, color: 0xFFC77DFF),
  ZonePattern('flash', ZoneShape.cross, "{m} charge son flash. Ne restez pas dans l'axe !",
      'FLASH ! Tout le monde est ébloui.', power: 0.9, status: Status.stun, color: 0xFFFFFFA0),
  ZonePattern('shockwave', ZoneShape.ring, '{m} lève les bras : onde de choc à deux pas !',
      'BOUM ! Le sol tremble.', power: 1.5, color: 0xFFFF9F40),
  ZonePattern('checker', ZoneShape.checker, '{m} fait tomber des projecteurs du plafond, une case sur deux !',
      'Les projecteurs s\'écrasent !', power: 1.6, status: Status.burn, color: 0xFFFFE070),
  ZonePattern('gas', ZoneShape.ring, '{m} gonfle... il va relâcher ses gaz tout autour !',
      'Pfffuiiit. Odeur insoutenable.', power: 0.8, status: Status.poison, color: 0xFF9ACD32),
];

ZonePattern zoneById(String id) => zonePatterns.firstWhere((z) => z.id == id);

/// Motifs de zone par monstre (les boss en enchaînent plusieurs, de plus en plus serrés).
const Map<String, List<String>> monsterZones = {
  'fatberg': ['sludge'],
  'spitter': ['sludge'],
  'clown': ['confetti'],
  'juggler': ['juggle'],
  'cyclops': ['laser'],
  'printer': ['paper'],
  'shredder': ['paper'],
  'stamp': ['stamp'],
  'perfume': ['perfume'],
  'gasbag': ['gas'],
  'cameraman': ['flash'],
  'paparazzi': ['flash'],
  'boom': ['shockwave'],
  'boss_ratking': ['sludge', 'shockwave'],
  'boss_clown': ['confetti', 'juggle', 'checker'],
  'boss_guard': ['laser', 'shockwave', 'stamp'],
  'boss_host': ['flash', 'checker', 'laser'],
  'boss_director': ['stamp', 'checker', 'shockwave', 'laser'],
};

// =================================================================== défis du public

enum ChallengeKind {
  /// Éliminer la cible sans prendre de dégâts.
  untouched,

  /// Achever la cible d'un coup lourd.
  heavyFinish,

  /// Achever la cible avec un sort.
  spellFinish,

  /// Éliminer N monstres avant la fin du temps.
  rush,

  /// Atteindre un combo.
  combo,

  /// Toucher un point faible.
  weakness,

  /// Réussir une parade.
  parry,

  /// Envoyer un monstre dans le décor (mur, baril, collègue).
  scenery,

  /// Esquiver une attaque de zone.
  dodge,
}

/// Textes des défis ({m} = cible, {n} = objectif).
const Map<ChallengeKind, List<String>> challengeTexts = {
  ChallengeKind.untouched: [
    'Le public parie que vous éliminez {m} sans prendre une égratignure !',
    "Défi « Main de velours » : {m}, sans qu'il vous touche une seule fois !",
  ],
  ChallengeKind.heavyFinish: [
    '{m} doit tomber sur un COUP LOURD. Le réalisateur veut un ralenti.',
    'Le sponsor exige un final spectaculaire : achevez {m} d\'un coup lourd !',
  ],
  ChallengeKind.spellFinish: [
    'Le public veut de la magie : achevez {m} avec un sort !',
  ],
  ChallengeKind.rush: [
    'Chrono lancé : {n} éliminations avant la pub !',
    'Défi « Soldes monstres » : {n} adversaires au tapis, vite !',
  ],
  ChallengeKind.combo: [
    'Le public scande : COMBO {n} ! COMBO {n} !',
  ],
  ChallengeKind.weakness: [
    'Trouvez le point faible de quelqu\'un. Le public adore les docteurs.',
  ],
  ChallengeKind.parry: [
    'Défi « Torero » : réussissez une parade !',
  ],
  ChallengeKind.scenery: [
    'Le régisseur veut de la casse : envoyez un monstre dans le décor !',
    'Faites rencontrer un monstre et un mur. Ou un baril. Ou un collègue.',
  ],
  ChallengeKind.dodge: [
    "Défi « Danseuse étoile » : esquivez l'attaque annoncée !",
  ],
};
