import '../core/rng.dart';
import 'crafting.dart';
import 'pixel_art.dart';
import 'status.dart';

/// Nature des dégâts : certains monstres y sont sensibles (x1,5), d'autres y résistent (x0,5).
enum DamageKind {
  blade('Tranchant', 'TRANCHANT'),
  blunt('Contondant', 'CONTONDANT'),
  pierce('Perçant', 'PERCANT'),
  fire('Feu', 'FEU'),
  poison('Poison', 'POISON'),
  magic('Magie', 'MAGIE');

  const DamageKind(this.label, this.short);
  final String label;

  /// Sans accent (police pixel).
  final String short;
}

/// [ranged] : arme à distance (fronde, arc, baguette…), dans son propre emplacement.
/// [ammo] : munitions (empilables). [throwable] : objet qu'on lance sur une cible.
enum ItemKind { weapon, trinket, consumable, ranged, ammo, throwable }

enum Rarity {
  commun('Commun', 0xFFD8D8E0),
  rare('Rare', 0xFF5EC8FF),
  epique('Épique', 0xFFC77DFF),
  legendaire('Légendaire', 0xFFFFC94D);

  const Rarity(this.label, this.color);
  final String label;
  final int color;
}

/// Effets des consommables. Les fioles mystère ont un aspect tiré au hasard à chaque run.
enum Effect {
  heal,
  bigHeal,
  strength,
  toughness,
  poison,
  teleport,
  clairvoyance,
  rage,

  /// Soigne 10 PV et retire toutes les altérations.
  cure,

  /// Blesse et gêne tous les monstres en vue.
  confetti,

  /// Téléporte près de l'escalier.
  remote,

  /// Étourdit les monstres au contact.
  whistle,

  /// Agrandit le sac pour le reste de la run.
  bagUp,

  /// Rend de la mana.
  mana,

  /// Endurance au maximum et un peu de mana (café).
  stamina,

  /// Petit soin qui retire poison et feu (tisane, sandwich).
  snack,

  /// Or au hasard (ticket à gratter).
  gold,

  /// Hype et petit soin (donut de la régie).
  hype,

  /// Soin complet, mais gêné (gâteau d'anniversaire).
  feast,

  /// Enduit l'arme : les prochains coups enflamment / empoisonnent.
  fireCoat,
  venomCoat,

  /// Plan de l'étage, pièges et mimiques révélés.
  oracle,
}

class ItemDef {
  const ItemDef({
    required this.id,
    required this.name,
    required this.desc,
    required this.sprite,
    required this.kind,
    this.rarity = Rarity.commun,
    this.atk = 0,
    this.def = 0,
    this.maxHp = 0,
    this.crit = 0,
    this.lifesteal = 0,
    this.effect,
    this.mystery = false,
    this.minFloor = 1,
    this.onHit,
    this.onHitChance = 0,
    this.immune,
    this.range = 0,
    this.ammo,
    this.magic = false,
    this.aoe = 0,
    this.tint,
    this.stack = 1,
    this.bagSlots = 0,
    this.dmg,
    this.mana = 0,
    this.yields,
  });

  /// Nature des dégâts (armes). Par défaut : tranchant au contact, perçant à distance, magie pour les sorts.
  final DamageKind? dmg;

  /// Mana maximale en plus (accessoires).
  final int mana;

  /// Démontage sur mesure (sinon, selon le type d'objet).
  final Map<Component, int>? yields;

  /// Nature réelle des dégâts.
  DamageKind get damageKind =>
      dmg ?? (magic ? DamageKind.magic : (kind == ItemKind.ranged ? DamageKind.pierce : DamageKind.blade));

  /// Places de sac gagnées (objets [Effect.bagUp]).
  final int bagSlots;

  /// Portée (armes à distance, objets à lancer).
  final int range;

  /// Munition consommée à chaque tir (id d'objet), null pour la magie.
  final String? ammo;

  /// Arme magique : chaque tir coûte de l'endurance au lieu de munitions.
  final bool magic;

  /// Rayon d'explosion (objets à lancer).
  final int aoe;

  /// Teinte du sprite (variantes de couleur).
  final int? tint;

  /// Quantité trouvée d'un coup (munitions).
  final int stack;

  final String id;
  final String name;
  final String desc;
  final int sprite;
  final ItemKind kind;
  final Rarity rarity;
  final int atk;
  final int def;
  final int maxHp;

  /// Bonus de chance de critique (0.05 = +5 %).
  final double crit;

  /// PV rendus à chaque coup porté.
  final int lifesteal;
  final Effect? effect;

  /// Fiole mystère : nom réel caché tant qu'elle n'est pas identifiée.
  final bool mystery;
  final int minFloor;

  /// Arme : effet appliqué à la cible, avec sa probabilité.
  final OnHit? onHit;
  final double onHitChance;

  /// Accessoire : immunité à une altération.
  final Status? immune;

  bool get equippable => kind == ItemKind.weapon || kind == ItemKind.trinket || kind == ItemKind.ranged;

  /// Résumé des bonus, ex. « ATQ +3 · CRIT +10% ».
  String get statLine {
    final parts = <String>[
      if (kind == ItemKind.ranged || kind == ItemKind.throwable) 'DEGATS $atk · PORTEE $range',
      if (kind == ItemKind.ranged && magic) 'MAGIE : MANA',
      if (kind == ItemKind.weapon || kind == ItemKind.ranged) damageKind.short,
      if (mana != 0) 'MANA +$mana',
      if (aoe > 0) 'EXPLOSION',
      if (atk != 0 && kind != ItemKind.ranged && kind != ItemKind.throwable) 'ATQ ${atk > 0 ? '+' : ''}$atk',
      if (def != 0) 'DEF ${def > 0 ? '+' : ''}$def',
      if (maxHp != 0) 'PV ${maxHp > 0 ? '+' : ''}$maxHp',
      if (crit != 0) 'CRIT +${(crit * 100).round()}%',
      if (lifesteal != 0) 'VOL DE VIE $lifesteal',
      if (onHit != null) '${onHit!.label.toUpperCase()} ${(onHitChance * 100).round()}%',
      if (immune != null) 'IMMUNISE : ${immune!.short}',
    ];
    return parts.join(' · ');
  }
}

// ------------------------------------------------------------------ Armes

const weapons = <ItemDef>[
  ItemDef(
      id: 'butter_knife',
      name: 'Couteau à beurre',
      desc: "Fourni par la production. Tartine aussi les rats.",
      sprite: 103,
      kind: ItemKind.weapon,
      atk: 1),
  ItemDef(
      id: 'cosplay_sword',
      name: 'Épée de cosplay',
      desc: 'En résine. Fait mal quand même, surtout à la fierté.',
      sprite: 104,
      kind: ItemKind.weapon,
      atk: 2),
  ItemDef(
      id: 'garden_machete',
      name: 'Machette de jardinage',
      desc: 'Taille les haies et les gobelins.',
      sprite: 105,
      kind: ItemKind.weapon,
      atk: 3,
      minFloor: 2),
  ItemDef(
      id: 'intern_staff',
      name: 'Bâton du stagiaire',
      desc: 'Personne ne sait ce qu\'il fait. Lui non plus.',
      sprite: 129,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      atk: 2,
      crit: 0.15),
  ItemDef(
      id: 'guard_sword',
      name: 'Épée de vigile',
      desc: 'Vérifie les sacs à l\'entrée, puis les tranche.',
      sprite: 106,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      atk: 4,
      minFloor: 2),
  ItemDef(
      id: 'meeting_hammer',
      name: 'Marteau de réunion',
      desc: 'Clôt les débats. Définitivement.',
      sprite: 117,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      atk: 4,
      crit: 0.05,
      onHit: OnHit.stun,
      onHitChance: 0.12,
      minFloor: 3),
  ItemDef(
      id: 'lumberjack_axe',
      name: 'Hache de bûcheron',
      desc: 'Odeur de sapin incluse.',
      sprite: 118,
      kind: ItemKind.weapon,
      rarity: Rarity.epique,
      atk: 6,
      minFloor: 3),
  ItemDef(
      id: 'teleshop_scepter',
      name: 'Sceptre de télé-achat',
      desc: 'Mais attendez, ce n\'est pas tout ! Il vole aussi la vie.',
      sprite: 130,
      kind: ItemKind.weapon,
      rarity: Rarity.epique,
      atk: 4,
      lifesteal: 2,
      minFloor: 3),
  ItemDef(
      id: 'parade_spear',
      name: 'Lance de parade',
      desc: 'Brillante, pointue, sponsorisée.',
      sprite: 131,
      kind: ItemKind.weapon,
      rarity: Rarity.epique,
      atk: 5,
      crit: 0.1,
      minFloor: 4),
  ItemDef(
      id: 'flaming_blade',
      name: 'Lame flamboyante',
      desc: 'Interdite dans 47 systèmes solaires. Pas ici.',
      sprite: 107,
      kind: ItemKind.weapon,
      rarity: Rarity.legendaire,
      atk: 8,
      crit: 0.1,
      lifesteal: 1,
      onHit: OnHit.burn,
      onHitChance: 0.3,
      minFloor: 4),
  ItemDef(
      id: 'double_axe',
      name: 'Hache double du finale',
      desc: 'Réservée aux candidats qui font de l\'audience.',
      sprite: 119,
      kind: ItemKind.weapon,
      rarity: Rarity.legendaire,
      atk: 10,
      minFloor: 5),
  ItemDef(
      id: 'venom_dagger',
      name: 'Dague du poissonnier',
      desc: "Elle sent le poisson. Les plaies aussi, et elles s'infectent.",
      sprite: 103,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      atk: 2,
      onHit: OnHit.poison,
      onHitChance: 0.35,
      minFloor: 2),
  ItemDef(
      id: 'confetti_staff',
      name: 'Bâton à confettis',
      desc: 'Chaque coup déclenche une pluie de paillettes humiliante.',
      sprite: 129,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      atk: 3,
      onHit: OnHit.embarrass,
      onHitChance: 0.3,
      minFloor: 4),
  ItemDef(
      id: 'taser',
      name: 'Matraque de vigile',
      desc: 'Saisie au Centre commercial. Le vigile ne la réclamera pas.',
      sprite: 117,
      kind: ItemKind.weapon,
      rarity: Rarity.epique,
      atk: 5,
      onHit: OnHit.stun,
      onHitChance: 0.25,
      minFloor: 6),
  ItemDef(
      id: 'mic',
      name: 'Micro de présentateur',
      desc: 'Larsen inclus. Les ennemis ne savent plus où se mettre.',
      sprite: 130,
      kind: ItemKind.weapon,
      rarity: Rarity.epique,
      atk: 7,
      onHit: OnHit.embarrass,
      onHitChance: 0.4,
      minFloor: 9),
  ItemDef(
      id: 'stapler',
      name: 'Agrafeuse de la mort',
      desc: "Arme réglementaire de l'Administration. Les agrafes sont rouillées. Exprès.",
      sprite: 131,
      kind: ItemKind.weapon,
      rarity: Rarity.legendaire,
      atk: 9,
      crit: 0.05,
      onHit: OnHit.poison,
      onHitChance: 0.3,
      minFloor: 11),
];

// ------------------------------------------------------------------ Armes à distance et magie

const rangedWeapons = <ItemDef>[
  ItemDef(
      id: 'slingshot',
      name: 'Lance-pierre de récré',
      desc: 'Confisqué en 1998. Toujours aussi efficace sur les rats.',
      sprite: 56,
      kind: ItemKind.ranged,
      atk: 3,
      range: 4,
      ammo: 'stones'),
  ItemDef(
      id: 'bow',
      name: 'Arc de kermesse',
      desc: 'Gagné au chamboule-tout. Les flèches ont une ventouse, mais on a limé les ventouses.',
      sprite: 131,
      tint: 0xFFC08040,
      kind: ItemKind.ranged,
      rarity: Rarity.rare,
      atk: 5,
      range: 5,
      ammo: 'arrows',
      minFloor: 2),
  ItemDef(
      id: 'confetti_cannon',
      name: 'Canon à confettis',
      desc: 'Fait peu de dégâts, mais beaucoup de honte.',
      sprite: 82,
      tint: 0xFFFF90D0,
      kind: ItemKind.ranged,
      rarity: Rarity.rare,
      atk: 3,
      range: 3,
      ammo: 'stones',
      onHit: OnHit.embarrass,
      onHitChance: 0.5,
      minFloor: 3),
  ItemDef(
      id: 'crossbow',
      name: 'Arbalète de vigile',
      desc: 'Homologuée pour la sécurité des galeries marchandes. Par personne.',
      sprite: 131,
      tint: 0xFF9090A0,
      kind: ItemKind.ranged,
      rarity: Rarity.epique,
      atk: 8,
      range: 5,
      ammo: 'arrows',
      onHit: OnHit.stun,
      onHitChance: 0.15,
      minFloor: 5),
  ItemDef(
      id: 'nailgun',
      name: 'Cloueuse de chantier',
      desc: 'Le chef de chantier la cherche. Il cherche aussi ses doigts.',
      sprite: 74,
      tint: 0xFFFFD84D,
      kind: ItemKind.ranged,
      rarity: Rarity.legendaire,
      atk: 11,
      range: 4,
      ammo: 'stones',
      crit: 0.1,
      minFloor: 8),
  ItemDef(
      id: 'wand_fire',
      name: 'Baguette du magicien de goûter',
      desc: "Sortait des lapins. Sort maintenant des boules de feu. Le magicien n'a pas survécu à la transition.",
      sprite: 129,
      kind: ItemKind.ranged,
      rarity: Rarity.rare,
      atk: 4,
      range: 4,
      magic: true,
      onHit: OnHit.burn,
      onHitChance: 0.4,
      minFloor: 2),
  ItemDef(
      id: 'wand_frost',
      name: 'Sceptre de climatisation',
      desc: 'Réglé sur « bureau en août ». Gèle sur place.',
      sprite: 130,
      tint: 0xFFA0E0FF,
      kind: ItemKind.ranged,
      rarity: Rarity.rare,
      atk: 4,
      range: 4,
      magic: true,
      onHit: OnHit.stun,
      onHitChance: 0.3,
      minFloor: 3),
  ItemDef(
      id: 'wand_lightning',
      name: 'Télécommande foudroyante',
      desc: 'Change de chaîne. Et de vie.',
      sprite: 74,
      tint: 0xFF5EC8FF,
      kind: ItemKind.ranged,
      rarity: Rarity.epique,
      atk: 9,
      range: 6,
      magic: true,
      minFloor: 5),
  ItemDef(
      id: 'grimoire',
      name: 'Grimoire des impôts',
      desc: 'Chaque page est une malédiction. Certaines en trois exemplaires.',
      sprite: 75,
      tint: 0xFFC77DFF,
      kind: ItemKind.ranged,
      rarity: Rarity.legendaire,
      atk: 12,
      range: 5,
      magic: true,
      onHit: OnHit.poison,
      onHitChance: 0.4,
      minFloor: 8),
];

// ------------------------------------------------------------------ Munitions et objets à lancer

const stones = ItemDef(
  id: 'stones',
  name: 'Cailloux',
  desc: 'Munitions pour lance-pierre, canon à confettis et cloueuse.',
  sprite: 102,
  tint: 0xFF9A9A9A,
  kind: ItemKind.ammo,
  stack: 8,
);

const arrows = ItemDef(
  id: 'arrows',
  name: 'Flèches',
  desc: 'Munitions pour arcs et arbalètes. Ventouses limées.',
  sprite: 103,
  tint: 0xFFC0A060,
  kind: ItemKind.ammo,
  stack: 5,
  minFloor: 2,
);

const throwables = <ItemDef>[
  ItemDef(
      id: 'throw_knife',
      name: 'Couteau de lancer',
      desc: 'Un couteau. Que vous lancez. Le concept est simple.',
      sprite: 103,
      kind: ItemKind.throwable,
      atk: 7,
      range: 4),
  ItemDef(
      id: 'brick',
      name: 'Brique',
      desc: "Matériau de construction et argument définitif. Étourdit souvent.",
      sprite: 74,
      tint: 0xFFB06040,
      kind: ItemKind.throwable,
      atk: 5,
      range: 3,
      onHit: OnHit.stun,
      onHitChance: 0.5),
  ItemDef(
      id: 'pickle_jar',
      name: 'Bocal de cornichons',
      desc: 'Explose en une pluie de saumure humiliante. Gêne à coup sûr.',
      sprite: 113,
      tint: 0xFF90E060,
      kind: ItemKind.throwable,
      atk: 2,
      range: 4,
      onHit: OnHit.embarrass,
      onHitChance: 1),
  ItemDef(
      id: 'bomb',
      name: 'Bombe artisanale',
      desc: 'Un réveil, de la poudre et beaucoup de scotch. Explose autour de la cible.',
      sprite: 82,
      tint: 0xFF606060,
      kind: ItemKind.throwable,
      rarity: Rarity.rare,
      atk: 12,
      range: 4,
      aoe: 1,
      minFloor: 2),
  ItemDef(
      id: 'hot_sauce',
      name: 'Sauce piquante explosive',
      desc: "Interdite dans les cantines depuis l'incident. Enflamme tout autour de la cible.",
      sprite: 114,
      tint: 0xFFFF4040,
      kind: ItemKind.throwable,
      rarity: Rarity.rare,
      atk: 6,
      range: 4,
      aoe: 1,
      onHit: OnHit.burn,
      onHitChance: 1,
      minFloor: 3),
];

// ------------------------------------------------------------------ Accessoires

const trinkets = <ItemDef>[
  ItemDef(
      id: 'broken_ring',
      name: 'Bague de fiançailles rompues',
      desc: 'Elle a dit non. Vous, vous encaissez mieux.',
      sprite: 101,
      kind: ItemKind.trinket,
      def: 1),
  ItemDef(
      id: 'gym_ring',
      name: 'Anneau de la salle de sport',
      desc: 'Abonnement jamais résilié.',
      sprite: 101,
      kind: ItemKind.trinket,
      maxHp: 8),
  ItemDef(
      id: 'smartwatch',
      name: 'Montre connectée',
      desc: 'Compte vos pas et les points faibles ennemis.',
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      crit: 0.12),
  ItemDef(
      id: 'bouncer_ring',
      name: 'Chevalière de videur',
      desc: 'Pas de baskets, pas de dégâts.',
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      def: 2,
      maxHp: 4,
      minFloor: 2),
  ItemDef(
      id: 'vampire_ring',
      name: 'Anneau du producteur',
      desc: 'Se nourrit du travail des autres.',
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.epique,
      lifesteal: 2,
      atk: 1,
      minFloor: 3),
  ItemDef(
      id: 'star_ring',
      name: 'Anneau de star',
      desc: 'Les projecteurs vous suivent. Les coups aussi, mais moins fort.',
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.legendaire,
      def: 3,
      maxHp: 12,
      crit: 0.05,
      minFloor: 4),
  ItemDef(
      id: 'fireproof',
      name: 'Gourmette ignifugée',
      desc: "Testée sur un cascadeur. Le cascadeur, lui, n'était pas ignifugé.",
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      def: 1,
      immune: Status.burn,
      minFloor: 3),
  ItemDef(
      id: 'antivenom',
      name: 'Bague anti-venin',
      desc: 'Goût menthe. Les araignées détestent la menthe.',
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      maxHp: 4,
      immune: Status.poison,
      minFloor: 2),
  ItemDef(
      id: 'thick_skull',
      name: 'Chevalière tête dure',
      desc: 'Rien ne vous sonne. Même pas les mauvaises nouvelles.',
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.epique,
      def: 2,
      immune: Status.stun,
      minFloor: 6),
  ItemDef(
      id: 'no_shame',
      name: 'Anneau sans-gêne',
      desc: "Ayez l'air ridicule avec assurance.",
      sprite: 101,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      crit: 0.05,
      immune: Status.embarrassed,
      minFloor: 4),
];

// ------------------------------------------------------------------ Consommables

const healPotion = ItemDef(
  id: 'heal_potion',
  name: 'Potion de soin',
  desc: 'Rouge, sucrée, réglementaire. Rend 40 % des PV.',
  sprite: 115,
  kind: ItemKind.consumable,
  effect: Effect.heal,
);

const bandage = ItemDef(
  id: 'bandage',
  name: 'Pansement sponsorisé',
  desc: 'Soigne 10 PV et retire poison, feu, étourdissement et gêne. Logo du sponsor imprimé dessus.',
  sprite: 66,
  kind: ItemKind.consumable,
  effect: Effect.cure,
);

const confettiBarrel = ItemDef(
  id: 'confetti_barrel',
  name: 'Baril de confettis explosifs',
  desc: "Blesse tous les monstres en vue et les met très mal à l'aise.",
  sprite: 82,
  kind: ItemKind.consumable,
  rarity: Rarity.rare,
  effect: Effect.confetti,
  minFloor: 2,
);

const remote = ItemDef(
  id: 'remote',
  name: 'Télécommande de la régie',
  desc: "Zappe directement à côté de l'escalier. Volée au réalisateur, qui la cherche encore.",
  sprite: 74,
  kind: ItemKind.consumable,
  rarity: Rarity.rare,
  effect: Effect.remote,
  minFloor: 2,
);

const whistle = ItemDef(
  id: 'whistle',
  name: "Sifflet d'arbitre",
  desc: 'Un coup de sifflet strident : les monstres au contact sont étourdis 2 tours. Carton rouge.',
  sprite: 56,
  kind: ItemKind.consumable,
  effect: Effect.whistle,
);

const touristPouch = ItemDef(
  id: 'tourist_pouch',
  name: 'Banane de touriste',
  desc: "À porter à la taille, avec fierté et sans goût. +3 places dans le sac pour toute la run.",
  sprite: 66,
  tint: 0xFFFFD84D,
  kind: ItemKind.consumable,
  effect: Effect.bagUp,
  bagSlots: 3,
);

const hikingBag = ItemDef(
  id: 'hiking_bag',
  name: 'Sac de randonnée',
  desc: "Quarante litres, douze poches, une odeur de chaussette. +6 places dans le sac pour toute la run.",
  sprite: 66,
  tint: 0xFF8BE58B,
  kind: ItemKind.consumable,
  rarity: Rarity.rare,
  effect: Effect.bagUp,
  bagSlots: 6,
  minFloor: 3,
);

/// Fioles mystère : leur nom réel n'apparaît qu'une fois identifiées.
const mysteryPotions = <ItemDef>[
  ItemDef(
      id: 'p_bigheal',
      name: 'Élixir de régénération',
      desc: 'Soigne entièrement et augmente les PV max de 2.',
      sprite: 0,
      kind: ItemKind.consumable,
      rarity: Rarity.rare,
      effect: Effect.bigHeal,
      mystery: true),
  ItemDef(
      id: 'p_strength',
      name: 'Potion de force',
      desc: 'ATQ +1 de façon permanente.',
      sprite: 0,
      kind: ItemKind.consumable,
      rarity: Rarity.rare,
      effect: Effect.strength,
      mystery: true),
  ItemDef(
      id: 'p_toughness',
      name: 'Potion de robustesse',
      desc: 'PV max +5 de façon permanente.',
      sprite: 0,
      kind: ItemKind.consumable,
      effect: Effect.toughness,
      mystery: true),
  ItemDef(
      id: 'p_poison',
      name: 'Poison',
      desc: 'Fait perdre un quart de vos PV. Ne tue pas. Presque.',
      sprite: 0,
      kind: ItemKind.consumable,
      effect: Effect.poison,
      mystery: true),
  ItemDef(
      id: 'p_teleport',
      name: 'Potion de téléportation',
      desc: "Vous envoie n'importe où sur l'étage.",
      sprite: 0,
      kind: ItemKind.consumable,
      effect: Effect.teleport,
      mystery: true),
  ItemDef(
      id: 'p_clairvoyance',
      name: 'Potion de clairvoyance',
      desc: "Révèle le plan de l'étage.",
      sprite: 0,
      kind: ItemKind.consumable,
      effect: Effect.clairvoyance,
      mystery: true),
  ItemDef(
      id: 'p_rage',
      name: 'Potion de rage',
      desc: 'Dégâts doublés pendant 12 tours.',
      sprite: 0,
      kind: ItemKind.consumable,
      rarity: Rarity.rare,
      effect: Effect.rage,
      mystery: true),
];

/// Aspects possibles des fioles mystère (nom + sprite), mélangés à chaque run.
const potionLooks = <(String, int)>[
  ('Fiole trouble', 113),
  ('Mixture fluo', 114),
  ('Sirop bleu suspect', 116),
  ('Flacon tiède', 125),
  ('Jus de cave', 126),
  ('Boisson énergisante entamée', 127),
  ('Élixir pétillant', 128),
];


// ------------------------------------------------------------------ Bric-à-brac et atelier

const junkWeapons = <ItemDef>[
  ItemDef(
      id: 'frying_pan',
      name: 'Poêle à frire',
      desc: 'Cuit les œufs et les crânes. Le son « BONG » est inclus.',
      sprite: Px.pan,
      kind: ItemKind.weapon,
      dmg: DamageKind.blunt,
      atk: 3,
      onHit: OnHit.stun,
      onHitChance: 0.1,
      yields: {Component.scrap: 2, Component.bolt: 1}),
  ItemDef(
      id: 'stale_baguette',
      name: 'Baguette rassise',
      desc: "Trois jours d'âge. Plus dure que l'acier, moins chère que le pain.",
      sprite: Px.baguette,
      kind: ItemKind.weapon,
      dmg: DamageKind.blunt,
      atk: 2,
      crit: 0.1,
      yields: {Component.wood: 1, Component.herb: 1}),
  ItemDef(
      id: 'bent_spoon',
      name: 'Cuillère tordue',
      desc: "Il n'y a pas de cuillère. Si, il y en a une, et elle vise les yeux.",
      sprite: Px.spoon,
      kind: ItemKind.weapon,
      atk: 1,
      crit: 0.2,
      yields: {Component.spoon: 2}),
  ItemDef(
      id: 'rubber_chicken',
      name: 'Poulet en caoutchouc',
      desc: 'Couine à chaque coup. Humilie à chaque fois.',
      sprite: Px.chicken,
      kind: ItemKind.weapon,
      dmg: DamageKind.blunt,
      atk: 1,
      onHit: OnHit.embarrass,
      onHitChance: 0.5,
      yields: {Component.duck: 1, Component.goo: 1}),
  ItemDef(
      id: 'mop',
      name: 'Serpillière de combat',
      desc: "Elle n'a jamais été rincée. Jamais. Les germes ont formé un gouvernement.",
      sprite: Px.mop,
      kind: ItemKind.weapon,
      dmg: DamageKind.blunt,
      atk: 3,
      onHit: OnHit.poison,
      onHitChance: 0.2,
      minFloor: 2,
      yields: {Component.wood: 1, Component.cloth: 2}),
  ItemDef(
      id: 'keyboard',
      name: 'Clavier mécanique',
      desc: 'Clac clac clac. Chaque frappe est un Ctrl+Alt+Suppr.',
      sprite: Px.keyboard,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      dmg: DamageKind.blunt,
      atk: 3,
      crit: 0.12,
      minFloor: 2,
      yields: {Component.circuit: 2, Component.bolt: 1}),
  ItemDef(
      id: 'guitar',
      name: 'Guitare désaccordée',
      desc: 'Elle ne joue que « Jeux interdits ». Mal. Les monstres en pleurent.',
      sprite: Px.guitar,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      dmg: DamageKind.blunt,
      atk: 4,
      onHit: OnHit.embarrass,
      onHitChance: 0.25,
      minFloor: 3,
      yields: {Component.wood: 3, Component.paperclip: 1}),
  ItemDef(
      id: 'trophy_club',
      name: 'Trophée du meilleur employé',
      desc: 'Décerné à titre posthume. Le titulaire précédent vous le prête volontiers.',
      sprite: Px.trophy,
      kind: ItemKind.weapon,
      rarity: Rarity.epique,
      dmg: DamageKind.blunt,
      atk: 6,
      crit: 0.08,
      minFloor: 6,
      yields: {Component.scrap: 3, Component.glitter: 2}),
  // --- Forgées à l'atelier
  ItemDef(
      id: 'clip_sword',
      name: 'Épée en trombones',
      desc: 'Cent douze trombones dépliés et beaucoup de scotch. Étonnamment pointue.',
      sprite: 104,
      tint: 0xFFE4EDF9,
      kind: ItemKind.weapon,
      atk: 3,
      crit: 0.08,
      minFloor: 99,
      yields: {Component.paperclip: 3}),
  ItemDef(
      id: 'spoon_mace',
      name: 'Masse à cuillères',
      desc: "Un manche, une boule, et toute l'argenterie de mamie.",
      sprite: 117,
      tint: 0xFFE4EDF9,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      dmg: DamageKind.blunt,
      atk: 5,
      onHit: OnHit.stun,
      onHitChance: 0.12,
      minFloor: 99,
      yields: {Component.spoon: 2, Component.scrap: 1}),
  ItemDef(
      id: 'umbrella_halberd',
      name: 'Hallebarde-parapluie',
      desc: 'Pique, tranche, et vous garde au sec. Le couteau suisse des intempéries.',
      sprite: Px.umbrella,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      dmg: DamageKind.pierce,
      atk: 5,
      def: 1,
      minFloor: 99,
      yields: {Component.scrap: 2, Component.cloth: 1}),
  ItemDef(
      id: 'battery_blade',
      name: 'Lame à piles',
      desc: 'Vibre, grésille, sent le grillé. Les monstres aussi, après.',
      sprite: 106,
      tint: 0xFFFEE761,
      kind: ItemKind.weapon,
      rarity: Rarity.epique,
      atk: 6,
      onHit: OnHit.stun,
      onHitChance: 0.15,
      minFloor: 99,
      yields: {Component.battery: 2, Component.scrap: 2}),
  ItemDef(
      id: 'jackhammer',
      name: 'Marteau-piqueur de chantier',
      desc: 'Bruyant, lourd, interdit avant 8 h. Parfait.',
      sprite: 117,
      tint: 0xFFFEE761,
      kind: ItemKind.weapon,
      rarity: Rarity.legendaire,
      dmg: DamageKind.blunt,
      atk: 9,
      crit: 0.05,
      onHit: OnHit.stun,
      onHitChance: 0.2,
      minFloor: 99,
      yields: {Component.scrap: 4, Component.battery: 2}),
  ItemDef(
      id: 'diy_taser',
      name: 'Taser maison',
      desc: 'Trois piles, du scotch, une prière. Ça marche une fois sur quatre. Les trois autres, aussi, mais sur vous.',
      sprite: 117,
      tint: 0xFF75E3FF,
      kind: ItemKind.weapon,
      rarity: Rarity.rare,
      dmg: DamageKind.magic,
      atk: 4,
      onHit: OnHit.stun,
      onHitChance: 0.25,
      minFloor: 99,
      yields: {Component.battery: 2, Component.circuit: 1}),
];

const junkTrinkets = <ItemDef>[
  ItemDef(
      id: 'lucky_sock',
      name: 'Chaussette porte-bonheur',
      desc: "Jamais lavée depuis la finale de 1998. La chance colle, l'odeur aussi.",
      sprite: Px.sock,
      kind: ItemKind.trinket,
      crit: 0.1,
      maxHp: -2,
      yields: {Component.sock: 2}),
  ItemDef(
      id: 'plastic_crown',
      name: 'Couronne en plastique',
      desc: 'Gagnée dans une galette. Vous êtes roi. Du donjon. Pour quelques minutes.',
      sprite: Px.crown,
      kind: ItemKind.trinket,
      def: 1,
      maxHp: 4,
      yields: {Component.glitter: 1, Component.scrap: 1}),
  ItemDef(
      id: 'sneakers',
      name: 'Baskets fluo',
      desc: 'Clignotent à chaque pas. Les monstres vous voient venir, mais trop tard.',
      sprite: Px.sneakers,
      kind: ItemKind.trinket,
      def: 1,
      crit: 0.05,
      yields: {Component.cloth: 2, Component.battery: 1}),
  ItemDef(
      id: 'smartphone',
      name: 'Smartphone fêlé',
      desc: 'Batterie à 3 %. Contient une application de magie (version gratuite). Mana +3.',
      sprite: Px.phone,
      kind: ItemKind.trinket,
      mana: 3,
      yields: {Component.circuit: 1, Component.battery: 1}),
  ItemDef(
      id: 'sunglasses',
      name: 'Lunettes de star',
      desc: 'On ne voit plus rien, mais on a la classe. Immunise contre la gêne.',
      sprite: Px.sunglasses,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      crit: 0.08,
      immune: Status.embarrassed,
      minFloor: 2,
      yields: {Component.glitter: 1, Component.scrap: 1}),
  ItemDef(
      id: 'headphones',
      name: 'Casque antibruit',
      desc: "Vous n'entendez plus les coups. Donc ils n'étourdissent plus. C'est scientifique.",
      sprite: Px.headphones,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      def: 1,
      immune: Status.stun,
      minFloor: 3,
      yields: {Component.circuit: 1, Component.cloth: 1}),
  ItemDef(
      id: 'shower_cape',
      name: 'Cape en rideau de douche',
      desc: 'Motif canards. Imperméable aux coups, aux critiques et au bon goût.',
      sprite: Px.cape,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      def: 2,
      maxHp: 6,
      minFloor: 3,
      yields: {Component.cloth: 3, Component.duck: 1}),
  ItemDef(
      id: 'trash_lid',
      name: 'Couvercle de poubelle',
      desc: 'Bouclier de fortune. Les rats le reconnaissent et le respectent.',
      sprite: Px.trash,
      kind: ItemKind.trinket,
      def: 2,
      minFloor: 99,
      yields: {Component.scrap: 2}),
  ItemDef(
      id: 'can_armor',
      name: 'Armure en canettes',
      desc: 'Deux cents canettes écrasées, cousues au fil de pêche. Fait « gling » quand on court.',
      sprite: 74,
      tint: 0xFFFF706D,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      def: 3,
      maxHp: 5,
      minFloor: 99,
      yields: {Component.scrap: 3, Component.bolt: 1}),
  ItemDef(
      id: 'mana_ring',
      name: 'Bague de mana',
      desc: 'Un trombone tordu, un cristal, des paillettes. La magie, c\'est surtout de la colle.',
      sprite: 101,
      tint: 0xFFC890FF,
      kind: ItemKind.trinket,
      rarity: Rarity.rare,
      mana: 4,
      crit: 0.03,
      minFloor: 99,
      yields: {Component.crystal: 1, Component.glitter: 1}),
];

const junkRanged = <ItemDef>[
  ItemDef(
      id: 'sock_launcher',
      name: 'Lance-chaussette',
      desc: 'Un élastique, une chaussette, un caillou dedans. Arme de destruction olfactive.',
      sprite: Px.sock,
      tint: 0xFFFF9A6A,
      kind: ItemKind.ranged,
      atk: 4,
      range: 4,
      ammo: 'stones',
      minFloor: 99,
      yields: {Component.sock: 1, Component.wood: 1}),
  ItemDef(
      id: 'blowpipe',
      name: 'Sarbacane à trombones',
      desc: 'Un tube de stylo, un trombone déplié, du venin de fond de tiroir.',
      sprite: 131,
      tint: 0xFF8BE58B,
      kind: ItemKind.ranged,
      rarity: Rarity.rare,
      atk: 3,
      range: 5,
      ammo: 'clip_ammo',
      onHit: OnHit.poison,
      onHitChance: 0.3,
      minFloor: 2),
  ItemDef(
      id: 'desk_crossbow',
      name: 'Arbalète de bureau',
      desc: 'Tire des trombones à la vitesse d\'une réunion qui déborde.',
      sprite: 131,
      tint: 0xFFE4EDF9,
      kind: ItemKind.ranged,
      rarity: Rarity.rare,
      atk: 6,
      range: 5,
      ammo: 'clip_ammo',
      minFloor: 99),
  ItemDef(
      id: 'spoon_wand',
      name: 'Baguette-cuillère',
      desc: 'Remue les potions, lance des sorts. Ne passe pas au lave-vaisselle.',
      sprite: Px.spoon,
      tint: 0xFFC890FF,
      kind: ItemKind.ranged,
      rarity: Rarity.rare,
      atk: 5,
      range: 4,
      magic: true,
      minFloor: 99),
  ItemDef(
      id: 'star_wand',
      name: 'Baguette de fée du logis',
      desc: 'Repasse, aspire, et désintègre. Les monstres repartent gênés et propres.',
      sprite: Px.starWand,
      kind: ItemKind.ranged,
      rarity: Rarity.epique,
      atk: 6,
      range: 5,
      magic: true,
      onHit: OnHit.embarrass,
      onHitChance: 0.3,
      minFloor: 5),
];

const clipAmmo = ItemDef(
  id: 'clip_ammo',
  name: 'Trombones dépliés',
  desc: 'Munitions de sarbacane et d\'arbalète de bureau.',
  sprite: Px.paperclip,
  kind: ItemKind.ammo,
  stack: 10,
);

const junkThrowables = <ItemDef>[
  ItemDef(
      id: 'squeaky_duck',
      name: 'Canard-leurre couineur',
      desc: 'COUIIIC. Tous les monstres proches de l\'impact sont gênés.',
      sprite: Px.duck,
      kind: ItemKind.throwable,
      atk: 1,
      range: 5,
      aoe: 2,
      onHit: OnHit.embarrass,
      onHitChance: 1,
      minFloor: 99),
  ItemDef(
      id: 'stink_bomb',
      name: 'Boule puante',
      desc: 'Champignons, chaussette, patience. Empoisonne tout ce qui respire autour de l\'impact.',
      sprite: 82,
      tint: 0xFF8BE58B,
      kind: ItemKind.throwable,
      atk: 2,
      range: 4,
      aoe: 1,
      onHit: OnHit.poison,
      onHitChance: 1,
      minFloor: 99),
];

const junkConsumables = <ItemDef>[
  ItemDef(
      id: 'sandwich',
      name: 'Sandwich triangle de station-service',
      desc: 'Thon-maïs, date de péremption illisible. Rend 10 PV, retire poison et feu.',
      sprite: Px.sandwich,
      kind: ItemKind.consumable,
      effect: Effect.snack),
  ItemDef(
      id: 'donut',
      name: 'Donut de la régie',
      desc: 'Volé sur la table du catering. Le public adore les voleurs. Hype +15, 4 PV.',
      sprite: Px.donut,
      kind: ItemKind.consumable,
      effect: Effect.hype),
  ItemDef(
      id: 'lotto',
      name: 'Ticket à gratter',
      desc: 'Grattez ! Vous avez (peut-être) gagné ! De l\'or, ou une leçon de vie.',
      sprite: Px.ticket,
      kind: ItemKind.consumable,
      effect: Effect.gold),
  ItemDef(
      id: 'birthday_cake',
      name: "Gâteau d'anniversaire",
      desc: "Ce n'est pas votre anniversaire. Soin complet, mais tout le monde chante : vous êtes gêné.",
      sprite: Px.cake,
      kind: ItemKind.consumable,
      rarity: Rarity.rare,
      effect: Effect.feast,
      minFloor: 2),
  ItemDef(
      id: 'herbal_tea',
      name: 'Tisane de grand-mère',
      desc: 'Verveine, herbe louche, amour. Rend 10 PV, retire poison et feu.',
      sprite: Px.cup,
      tint: 0xFFB0FF90,
      kind: ItemKind.consumable,
      effect: Effect.snack,
      minFloor: 99),
  ItemDef(
      id: 'mana_potion',
      name: 'Potion de mana',
      desc: 'Bleue, pétillante, goût myrtille-ozone. Rend 6 points de mana.',
      sprite: 116,
      kind: ItemKind.consumable,
      effect: Effect.mana),
  ItemDef(
      id: 'espresso',
      name: 'Café serré de la régie',
      desc: 'Le carburant des stagiaires. Endurance au maximum, +2 mana, tremblements offerts.',
      sprite: Px.cup,
      kind: ItemKind.consumable,
      effect: Effect.stamina),
  ItemDef(
      id: 'fire_oil',
      name: 'Huile de friture enflammée',
      desc: "Enduit l'arme : les 8 prochains coups enflamment à coup sûr.",
      sprite: 126,
      tint: 0xFFFF9F40,
      kind: ItemKind.consumable,
      effect: Effect.fireCoat,
      minFloor: 99),
  ItemDef(
      id: 'venom_oil',
      name: 'Venin de fond de frigo',
      desc: "Enduit l'arme : les 8 prochains coups empoisonnent à coup sûr.",
      sprite: 126,
      kind: ItemKind.consumable,
      effect: Effect.venomCoat,
      minFloor: 99),
  ItemDef(
      id: 'locker_beer',
      name: 'Bière de vestiaire',
      desc: 'Tiède, éventée, motivante. Dégâts doublés pendant 12 tours.',
      sprite: 127,
      tint: 0xFFFEAE34,
      kind: ItemKind.consumable,
      effect: Effect.rage,
      minFloor: 99),
  ItemDef(
      id: 'protein_elixir',
      name: 'Élixir protéiné',
      desc: 'Os broyés, café, cristal. Le goût d\'une salle de sport. ATQ +1 pour la run.',
      sprite: 115,
      tint: 0xFFFFC080,
      kind: ItemKind.consumable,
      rarity: Rarity.rare,
      effect: Effect.strength,
      minFloor: 99),
  ItemDef(
      id: 'concrete_syrup',
      name: 'Sirop de bétonnière',
      desc: 'Il fige dans la gorge, puis dans les muscles. PV max +5 pour la run.',
      sprite: 113,
      tint: 0xFFC0CBDC,
      kind: ItemKind.consumable,
      rarity: Rarity.rare,
      effect: Effect.toughness,
      minFloor: 99),
  ItemDef(
      id: 'grand_elixir',
      name: 'Grand élixir de soin',
      desc: 'Soin complet et PV max +2. Fabriqué avec amour et beaucoup trop de gelée.',
      sprite: 128,
      tint: 0xFFFEE761,
      kind: ItemKind.consumable,
      rarity: Rarity.epique,
      effect: Effect.bigHeal,
      minFloor: 99),
  ItemDef(
      id: 'oracle_duck',
      name: 'Canard oracle',
      desc: 'Il couine la vérité : plan de l\'étage, pièges et mimiques révélés.',
      sprite: Px.duck,
      tint: 0xFFFF90E0,
      kind: ItemKind.consumable,
      rarity: Rarity.rare,
      effect: Effect.oracle,
      minFloor: 99),
];

// ------------------------------------------------------------------ Suffixes

/// Suffixe tiré au hasard sur l'équipement : « Poêle à frire du lundi matin ».
class ItemSuffix {
  const ItemSuffix(this.label,
      {this.atk = 0, this.def = 0, this.maxHp = 0, this.crit = 0, this.lifesteal = 0, this.mana = 0, this.onHit,
      this.onHitChance = 0});
  final String label;
  final int atk;
  final int def;
  final int maxHp;
  final double crit;
  final int lifesteal;
  final int mana;
  final OnHit? onHit;
  final double onHitChance;
}

const itemSuffixes = <ItemSuffix>[
  ItemSuffix('du lundi matin', atk: 2, crit: -0.05),
  ItemSuffix('de belle-mère', crit: 0.1),
  ItemSuffix('en titane', def: 1),
  ItemSuffix("d'occasion", atk: -1, maxHp: 8),
  ItemSuffix('du sponsor', maxHp: 6),
  ItemSuffix('maudit(e)', atk: 3, maxHp: -6),
  ItemSuffix('turbo', atk: 1, def: 1),
  ItemSuffix('en promo', atk: 1, crit: 0.04),
  ItemSuffix('de contrefaçon', atk: 2, def: -1),
  ItemSuffix('de mamie', def: 1, maxHp: 4),
  ItemSuffix('quantique', crit: 0.06, mana: 2),
  ItemSuffix('du stagiaire', atk: -1, mana: 3),
  ItemSuffix('du vampire', lifesteal: 1),
  ItemSuffix('de la honte', onHit: OnHit.embarrass, onHitChance: 0.2),
  ItemSuffix('de la cantine', onHit: OnHit.poison, onHitChance: 0.2),
  ItemSuffix('de barbecue', onHit: OnHit.burn, onHitChance: 0.2),
];

/// Variante d'un équipement avec suffixe (identifiant « base~n »).
ItemDef withSuffix(ItemDef b, int index) {
  final x = itemSuffixes[index];
  final weaponOnly = x.onHit != null || x.lifesteal != 0;
  return ItemDef(
    id: '${b.id}~$index',
    name: '${b.name} ${x.label}',
    desc: b.desc,
    sprite: b.sprite,
    kind: b.kind,
    rarity: b.rarity,
    atk: b.atk + x.atk,
    def: b.def + x.def,
    maxHp: b.maxHp + x.maxHp,
    crit: b.crit + x.crit,
    lifesteal: b.lifesteal + (weaponOnly ? x.lifesteal : 0),
    minFloor: b.minFloor,
    onHit: x.onHit ?? b.onHit,
    onHitChance: x.onHit != null ? x.onHitChance : b.onHitChance,
    immune: b.immune,
    range: b.range,
    ammo: b.ammo,
    magic: b.magic,
    aoe: b.aoe,
    tint: b.tint,
    stack: b.stack,
    dmg: b.dmg,
    mana: b.mana + x.mana,
    yields: b.yields,
  );
}

/// Suffixes possibles pour un type d'équipement.
List<int> suffixesFor(ItemDef d) => [
      for (var i = 0; i < itemSuffixes.length; i++)
        if (d.kind != ItemKind.trinket || (itemSuffixes[i].onHit == null && itemSuffixes[i].lifesteal == 0)) i,
    ];

const allItems = <ItemDef>[
  ...weapons,
  ...rangedWeapons,
  stones,
  arrows,
  ...throwables,
  ...trinkets,
  healPotion,
  bandage,
  confettiBarrel,
  remote,
  whistle,
  touristPouch,
  hikingBag,
  ...mysteryPotions,
  ...junkWeapons,
  ...junkTrinkets,
  ...junkRanged,
  clipAmmo,
  ...junkThrowables,
  ...junkConsumables,
];

final _byId = {for (final i in allItems) i.id: i};

/// Objet par identifiant (« base~n » : équipement avec suffixe).
ItemDef itemById(String id) {
  final known = _byId[id];
  if (known != null) return known;
  final cut = id.indexOf('~');
  if (cut < 0) throw ArgumentError('Objet inconnu : $id');
  final variant = withSuffix(_byId[id.substring(0, cut)]!, int.parse(id.substring(cut + 1)));
  _byId[id] = variant;
  return variant;
}

// ------------------------------------------------------------------ Loot boxes

enum BoxTier {
  bronze('Bronze', 0xFFCD7F32, 1, [70, 27, 3, 0], 5),
  argent('Argent', 0xFFC8D0DC, 2, [45, 42, 12, 1], 15),
  or('Or', 0xFFFFC94D, 2, [10, 45, 38, 7], 35),
  legendaire('Légendaire', 0xFFC77DFF, 3, [0, 20, 50, 30], 80);

  const BoxTier(this.label, this.color, this.items, this.rarityWeights, this.gold);
  final String label;
  final int color;
  final int items;

  /// Poids de tirage pour commun / rare / épique / légendaire.
  final List<int> rarityWeights;

  /// Or de base contenu dans la boîte (multiplié par l'étage).
  final int gold;
}

/// Tire un objet de rareté [rarity] (ou inférieure si aucun) adapté à l'étage.
/// [seen] : nombre de fois où chaque objet est déjà sorti pendant la run (les habitués sortent moins).
/// L'équipement reçoit parfois un suffixe (plus souvent s'il est rare).
ItemDef rollItem(Rng rng, Rarity rarity, int floor, {bool allowPotions = true, Map<String, int> seen = const {}}) {
  for (var r = rarity.index; r >= 0; r--) {
    final pool = allItems
        .where((i) =>
            i.rarity.index == r &&
            i.minFloor <= floor + 1 &&
            i.id != 'butter_knife' &&
            i.kind != ItemKind.ammo &&
            (allowPotions || i.kind != ItemKind.consumable))
        .toList();
    if (pool.isEmpty) continue;
    final base = rng.weighted(pool, (i) => 12 ~/ (1 + 2 * (seen[i.id] ?? 0)) + 1);
    if (base.equippable && rng.chance(0.18 + 0.12 * base.rarity.index)) {
      return withSuffix(base, rng.pick(suffixesFor(base)));
    }
    return base;
  }
  return healPotion;
}

Rarity rollRarity(Rng rng, List<int> weights) {
  final idx = rng.weighted([0, 1, 2, 3], (i) => weights[i]);
  return Rarity.values[idx];
}
