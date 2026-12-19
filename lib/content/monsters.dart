import 'items.dart';
import 'pixel_art.dart';
import 'sprites.dart';
import 'status.dart';

/// Comportement de déplacement d'un monstre.
enum Behavior {
  /// Fonce sur le joueur dès qu'il l'a repéré.
  chaser,

  /// Se déplace au hasard une fois sur deux.
  erratic,

  /// N'agit qu'un tour sur deux.
  slow,

  /// Tire à distance (portée [MonsterDef.range]) et garde ses distances.
  ranged,

  /// Fuit quand il est blessé (sous 40 % de ses PV).
  coward,

  /// Au contact, se met à gonfler un tour… puis explose sur tout ce qui l'entoure.
  kamikaze,

  /// Soigne ses alliés blessés et reste en retrait.
  healer,

  /// Aligné avec le joueur, il prévient (« >> ») puis fonce en ligne droite. On l'évite d'un pas de côté,
  /// et s'il percute un mur ou un meuble, il s'assomme.
  charger,
}

extension BehaviorLabel on Behavior {
  String get label => switch (this) {
        Behavior.chaser => 'Fonce sur vous',
        Behavior.erratic => 'Imprévisible',
        Behavior.slow => 'Lent (un tour sur deux)',
        Behavior.ranged => 'Tire à distance',
        Behavior.coward => 'Fuit quand il est blessé',
        Behavior.kamikaze => 'Explose au contact',
        Behavior.healer => 'Soigne ses alliés',
        Behavior.charger => 'Charge en ligne droite',
      };
}

/// Monstre « champion » : un modificateur qui change sa façon de se battre.
enum Champion {
  armored('blindé', 'blindée', 'DEF très élevée.', 0xFFC0CBDC),
  swift('rapide', 'rapide', 'Agit deux fois, un tour sur deux.', 0xFF75E3FF),
  vampire('vampire', 'vampire', 'Se soigne en frappant.', 0xFFE84537),
  explosive('explosif', 'explosive', 'Explose en mourant.', 0xFFFEAE34),
  regen('régénérant', 'régénérante', 'Récupère des PV à chaque tour.', 0xFF63C74D),
  thorny('épineux', 'épineuse', 'Blesse qui le frappe au contact.', 0xFF8BE58B),
  ghostly('fantomatique', 'fantomatique', 'Esquive un coup sur quatre.', 0xFFE4EDF9),
  giant('géant', 'géante', 'Deux fois plus de PV, frappe plus fort.', 0xFFFF9A6A);

  const Champion(this.masc, this.fem, this.desc, this.color);
  final String masc;
  final String fem;
  final String desc;
  final int color;
}

class MonsterDef {
  const MonsterDef({
    required this.id,
    required this.name,
    required this.sprite,
    required this.hp,
    required this.atk,
    this.def = 0,
    required this.xp,
    this.behavior = Behavior.chaser,
    required this.minFloor,
    this.weight = 10,
    this.disguise,
    this.tint,
    this.feminine = false,
    this.onHit,
    this.onHitChance = 0,
    this.boss = false,
    this.summon,
    this.summonEvery = 0,
    this.enrage = false,
    this.range = 0,
    this.heavy = false,
    this.weak = const {},
    this.resist = const {},
  });

  /// Natures de dégâts qui lui font 50 % de mal en plus.
  final Set<DamageKind> weak;

  /// Natures de dégâts qui lui font moitié moins mal.
  final Set<DamageKind> resist;

  /// Zone d'origine (1 à 5), d'après l'étage d'apparition.
  int get zone => ((minFloor - 1) ~/ 3).clamp(0, 4) + 1;

  /// Prépare un coup lourd un tour à l'avance (dégâts doublés si on reste au contact).
  final bool heavy;

  /// Portée de tir (comportement [Behavior.ranged]).
  final int range;

  final String id;
  final String name;
  final int sprite;
  final int hp;
  final int atk;
  final int def;
  final int xp;
  final Behavior behavior;
  final int minFloor;
  final int weight;

  /// Sprite affiché tant que le monstre est déguisé (mimique = coffre).
  final int? disguise;

  /// Teinte appliquée au sprite (variantes de couleur).
  final int? tint;

  /// Pour accorder les messages (« éliminée », « la »).
  final bool feminine;

  /// Effet de ses coups, et sa probabilité.
  final OnHit? onHit;
  final double onHitChance;

  /// Boss de fin de zone : plus gros, verrouille l'escalier.
  final bool boss;

  /// Monstre invoqué régulièrement (boss).
  final String? summon;
  final int summonEvery;

  /// Devient enragé (ATQ +50 %) sous la moitié de ses PV.
  final bool enrage;

  /// Nom précédé de l'article défini : « le rat… », « la gelée… », « l'araignée… ».
  String get theName {
    final lower = name[0].toLowerCase() + name.substring(1);
    if ('aeiouyéèêh'.contains(lower[0])) return "l'$lower";
    return '${feminine ? 'la' : 'le'} $lower';
  }
}

const monsterDefs = <MonsterDef>[
  // ---------------------------------------------------------------- Égouts (1-3)
  MonsterDef(id: 'rat', weak: {DamageKind.fire}, name: "Rat d'égout syndiqué", sprite: Sprites.rat, hp: 6, atk: 2, xp: 2, minFloor: 1, weight: 14),
  MonsterDef(
      id: 'bat', weak: {DamageKind.pierce},
      name: 'Chauve-souris sous caféine',
      sprite: Sprites.bat,
      hp: 5,
      atk: 2,
      xp: 2,
      behavior: Behavior.erratic,
      minFloor: 1,
      feminine: true),
  MonsterDef(
      id: 'slime', weak: {DamageKind.fire}, resist: {DamageKind.blunt},
      name: 'Gelée de cantine',
      sprite: Sprites.slime,
      hp: 13,
      atk: 4,
      xp: 4,
      behavior: Behavior.slow,
      minFloor: 1,
      weight: 8,
      feminine: true),
  MonsterDef(
      id: 'spider', weak: {DamageKind.blunt}, resist: {DamageKind.poison},
      name: 'Araignée influenceuse',
      sprite: Sprites.spider,
      hp: 9,
      atk: 4,
      def: 1,
      xp: 5,
      minFloor: 2,
      feminine: true,
      onHit: OnHit.poison,
      onHitChance: 0.25),
  MonsterDef(
      id: 'croc', weak: {DamageKind.blunt}, resist: {DamageKind.blade},
      name: "Alligator de chasse d'eau",
      sprite: 124,
      hp: 16,
      atk: 5,
      def: 1,
      xp: 7,
      minFloor: 2,
      weight: 6,
      heavy: true),
  MonsterDef(id: 'bandit', weak: {DamageKind.pierce}, name: 'Pillard en tongs', sprite: Sprites.bandit, hp: 15, atk: 5, def: 1, xp: 7, minFloor: 3),
  MonsterDef(
      id: 'mimic', weak: {DamageKind.blunt}, resist: {DamageKind.pierce},
      name: 'Mimique',
      sprite: Sprites.mimic,
      hp: 20,
      atk: 6,
      def: 1,
      xp: 12,
      minFloor: 2,
      weight: 4,
      disguise: Sprites.chest,
      feminine: true),

  // ---------------------------------------------------------------- Parc d'attractions (4-6)
  MonsterDef(
      id: 'clown', weak: {DamageKind.magic},
      name: 'Clown dépressif',
      sprite: Px.clown,
      hp: 18,
      atk: 6,
      def: 1,
      xp: 9,
      minFloor: 4,
      onHit: OnHit.embarrass,
      onHitChance: 0.3),
  MonsterDef(
      id: 'mascot', weak: {DamageKind.fire}, resist: {DamageKind.blunt},
      name: 'Mascotte enragée',
      sprite: Px.mascot,
      hp: 26,
      atk: 7,
      def: 2,
      xp: 11,
      minFloor: 4,
      feminine: true,
      heavy: true),
  MonsterDef(
      id: 'carny', weak: {DamageKind.blade},
      name: 'Forain arnaqueur',
      sprite: Sprites.bandit,
      tint: 0xFFFFA060,
      hp: 16,
      atk: 6,
      def: 1,
      xp: 9,
      behavior: Behavior.coward,
      minFloor: 4,
      onHit: OnHit.steal,
      onHitChance: 0.4),
  MonsterDef(
      id: 'firebat', weak: {DamageKind.magic}, resist: {DamageKind.fire},
      name: 'Chauve-souris pyrotechnique',
      sprite: Sprites.bat,
      tint: 0xFFFF7050,
      hp: 12,
      atk: 6,
      xp: 8,
      behavior: Behavior.erratic,
      minFloor: 4,
      feminine: true,
      onHit: OnHit.burn,
      onHitChance: 0.3),
  MonsterDef(
      id: 'ghost', weak: {DamageKind.magic}, resist: {DamageKind.blade, DamageKind.blunt, DamageKind.pierce},
      name: "Fantôme d'un stagiaire",
      sprite: Sprites.ghost,
      hp: 14,
      atk: 8,
      xp: 10,
      behavior: Behavior.erratic,
      minFloor: 5),

  // ---------------------------------------------------------------- Centre commercial (7-9)
  MonsterDef(
      id: 'guard', weak: {DamageKind.magic}, resist: {DamageKind.blunt},
      name: 'Vigile de galerie',
      sprite: 97,
      hp: 30,
      atk: 9,
      def: 3,
      xp: 14,
      minFloor: 7,
      onHit: OnHit.stun,
      onHitChance: 0.2),
  MonsterDef(
      id: 'crab', weak: {DamageKind.blunt}, resist: {DamageKind.blade}, name: 'Crabe agent de sécurité', sprite: Sprites.crab, hp: 28, atk: 8, def: 5, xp: 13, minFloor: 7, weight: 8),
  MonsterDef(
      id: 'shopper', weak: {DamageKind.pierce},
      name: 'Acheteur compulsif',
      sprite: Px.shopper,
      hp: 22,
      atk: 9,
      def: 1,
      xp: 12,
      behavior: Behavior.coward,
      minFloor: 7,
      onHit: OnHit.steal,
      onHitChance: 0.3),
  MonsterDef(
      id: 'mannequin', weak: {DamageKind.blunt}, resist: {DamageKind.poison},
      name: 'Mannequin de vitrine',
      sprite: Px.mannequin,
      hp: 40,
      atk: 11,
      def: 4,
      xp: 15,
      behavior: Behavior.slow,
      minFloor: 7,
      heavy: true),
  MonsterDef(
      id: 'cyclops', weak: {DamageKind.pierce}, name: 'Cyclope videur', sprite: Sprites.cyclops, hp: 44, atk: 12, def: 3, xp: 18, minFloor: 8, weight: 6,
      heavy: true),

  // ---------------------------------------------------------------- Plateau télé (10-12)
  MonsterDef(
      id: 'cameraman', weak: {DamageKind.fire}, resist: {DamageKind.poison},
      name: 'Cameraman zombie',
      sprite: Px.cameraman,
      hp: 38,
      atk: 12,
      def: 3,
      xp: 18,
      minFloor: 10,
      onHit: OnHit.embarrass,
      onHitChance: 0.3),
  MonsterDef(
      id: 'fan', weak: {DamageKind.magic},
      name: 'Fan hystérique',
      sprite: Px.fan,
      hp: 30,
      atk: 13,
      def: 2,
      xp: 18,
      behavior: Behavior.erratic,
      minFloor: 10,
      onHit: OnHit.embarrass,
      onHitChance: 0.35),
  MonsterDef(
      id: 'stuntdouble', resist: {DamageKind.blunt},
      name: 'Doublure cascade',
      sprite: Px.stuntdouble,
      hp: 46,
      atk: 15,
      def: 4,
      xp: 22,
      minFloor: 10,
      feminine: true,
      heavy: true),
  MonsterDef(
      id: 'lightghost', weak: {DamageKind.magic}, resist: {DamageKind.blade, DamageKind.pierce},
      name: 'Spectre du projecteur',
      sprite: Sprites.ghost,
      tint: 0xFFFFFF80,
      hp: 34,
      atk: 14,
      def: 2,
      xp: 20,
      behavior: Behavior.erratic,
      minFloor: 11,
      onHit: OnHit.burn,
      onHitChance: 0.35),

  // ---------------------------------------------------------------- Administration infernale (13-15)
  MonsterDef(
      id: 'clerk', weak: {DamageKind.fire},
      name: 'Fonctionnaire infernal',
      sprite: 100,
      hp: 55,
      atk: 16,
      def: 5,
      xp: 26,
      behavior: Behavior.slow,
      minFloor: 13,
      onHit: OnHit.stun,
      onHitChance: 0.3),
  MonsterDef(
      id: 'stamp', weak: {DamageKind.magic}, resist: {DamageKind.fire},
      name: 'Démon tamponneur',
      sprite: Px.stampDemon,
      hp: 50,
      atk: 18,
      def: 4,
      xp: 26,
      minFloor: 13,
      onHit: OnHit.poison,
      onHitChance: 0.3),
  MonsterDef(
      id: 'printer', weak: {DamageKind.magic}, resist: {DamageKind.poison},
      name: 'Photocopieuse possédée',
      sprite: Px.printer,
      hp: 60,
      atk: 17,
      def: 7,
      xp: 28,
      behavior: Behavior.slow,
      minFloor: 13,
      feminine: true,
      onHit: OnHit.burn,
      onHitChance: 0.3),
  MonsterDef(
      id: 'auditor', weak: {DamageKind.poison},
      name: 'Contrôleur fiscal',
      sprite: Px.auditor,
      hp: 66,
      atk: 19,
      def: 5,
      xp: 30,
      minFloor: 14,
      onHit: OnHit.steal,
      onHitChance: 0.4,
      heavy: true),

  // ---------------------------------------------------------------- Monstres tactiques
  MonsterDef(
      id: 'spitter', weak: {DamageKind.blade}, resist: {DamageKind.poison},
      name: 'Crapaud cracheur',
      sprite: Px.toad,
      hp: 8,
      atk: 2,
      xp: 5,
      behavior: Behavior.ranged,
      range: 3,
      minFloor: 2,
      onHit: OnHit.poison,
      onHitChance: 0.2),
  MonsterDef(
      id: 'gasbag', weak: {DamageKind.pierce},
      name: 'Rat ballonné',
      sprite: Px.gasbag,
      hp: 6,
      atk: 7,
      xp: 4,
      behavior: Behavior.kamikaze,
      minFloor: 2,
      weight: 6),
  MonsterDef(
      id: 'juggler', weak: {DamageKind.blunt},
      name: 'Jongleur de couteaux',
      sprite: Px.juggler,
      hp: 15,
      atk: 6,
      xp: 10,
      behavior: Behavior.ranged,
      range: 4,
      minFloor: 4),
  MonsterDef(
      id: 'medic', weak: {DamageKind.poison},
      name: 'Secouriste du parc',
      sprite: Px.medic,
      hp: 18,
      atk: 4,
      def: 1,
      xp: 10,
      behavior: Behavior.healer,
      minFloor: 5,
      weight: 6),
  MonsterDef(
      id: 'promoter', weak: {DamageKind.blade},
      name: 'Lanceur de promotions',
      sprite: Px.promoter,
      hp: 24,
      atk: 9,
      def: 1,
      xp: 14,
      behavior: Behavior.ranged,
      range: 4,
      minFloor: 7),
  MonsterDef(
      id: 'drone', weak: {DamageKind.pierce, DamageKind.magic}, resist: {DamageKind.poison},
      name: 'Drone de surveillance',
      sprite: Px.drone,
      hp: 14,
      atk: 14,
      xp: 12,
      behavior: Behavior.kamikaze,
      minFloor: 7,
      weight: 6),
  MonsterDef(
      id: 'paparazzi', weak: {DamageKind.blunt},
      name: 'Paparazzi',
      sprite: Px.paparazzi,
      hp: 30,
      atk: 12,
      def: 2,
      xp: 18,
      behavior: Behavior.ranged,
      range: 4,
      minFloor: 10,
      onHit: OnHit.embarrass,
      onHitChance: 0.3),
  MonsterDef(
      id: 'makeup', weak: {DamageKind.fire},
      name: 'Maquilleuse de plateau',
      sprite: Px.makeup,
      hp: 34,
      atk: 8,
      def: 2,
      xp: 18,
      behavior: Behavior.healer,
      minFloor: 10,
      feminine: true,
      weight: 6),
  MonsterDef(
      id: 'archivist', weak: {DamageKind.fire},
      name: 'Archiviste lanceur de dossiers',
      sprite: 100,
      tint: 0xFFD0D0FF,
      hp: 44,
      atk: 15,
      def: 3,
      xp: 24,
      behavior: Behavior.ranged,
      range: 4,
      minFloor: 13,
      onHit: OnHit.stun,
      onHitChance: 0.15),
  MonsterDef(
      id: 'intern', weak: {DamageKind.magic},
      name: 'Stagiaire en burn-out',
      sprite: Px.intern,
      hp: 30,
      atk: 24,
      xp: 20,
      behavior: Behavior.kamikaze,
      minFloor: 13,
      weight: 6),

  // ---------------------------------------------------------------- Nouveaux venus
  MonsterDef(
      id: 'cockroach', weak: {DamageKind.blunt}, resist: {DamageKind.poison},
      name: "Cafard d'astreinte",
      sprite: Px.cockroach,
      hp: 4,
      atk: 2,
      xp: 2,
      behavior: Behavior.erratic,
      minFloor: 1,
      weight: 10),
  MonsterDef(
      id: 'plunger', weak: {DamageKind.blade}, resist: {DamageKind.blunt},
      name: 'Débouchoir animé',
      sprite: Px.plunger,
      hp: 11,
      atk: 4,
      def: 1,
      xp: 6,
      behavior: Behavior.charger,
      minFloor: 2,
      weight: 6),
  MonsterDef(
      id: 'fatberg', weak: {DamageKind.fire}, resist: {DamageKind.blunt},
      name: 'Boule de graisse',
      sprite: Px.fatberg,
      hp: 24,
      atk: 5,
      xp: 8,
      behavior: Behavior.slow,
      minFloor: 3,
      weight: 5,
      feminine: true,
      onHit: OnHit.poison,
      onHitChance: 0.2),
  MonsterDef(
      id: 'balloon', weak: {DamageKind.pierce},
      name: 'Ballon rancunier',
      sprite: Px.balloon,
      hp: 8,
      atk: 10,
      xp: 8,
      behavior: Behavior.kamikaze,
      minFloor: 4,
      weight: 5),
  MonsterDef(
      id: 'teacup', weak: {DamageKind.blunt},
      name: 'Tasse tournante possédée',
      sprite: Px.teacup,
      hp: 22,
      atk: 8,
      def: 2,
      xp: 12,
      behavior: Behavior.charger,
      minFloor: 4,
      weight: 6,
      feminine: true),
  MonsterDef(
      id: 'cottoncandy', weak: {DamageKind.fire}, resist: {DamageKind.blade},
      name: 'Barbe à papa carnivore',
      sprite: Px.cottonCandy,
      hp: 26,
      atk: 7,
      def: 1,
      xp: 12,
      behavior: Behavior.slow,
      minFloor: 5,
      weight: 6,
      feminine: true,
      onHit: OnHit.stun,
      onHitChance: 0.15),
  MonsterDef(
      id: 'cart', weak: {DamageKind.magic}, resist: {DamageKind.blade},
      name: 'Caddie sauvage',
      sprite: Px.cart,
      hp: 30,
      atk: 12,
      def: 4,
      xp: 16,
      behavior: Behavior.charger,
      minFloor: 7,
      weight: 7),
  MonsterDef(
      id: 'santa', weak: {DamageKind.fire},
      name: 'Père Noël de galerie',
      sprite: Px.santa,
      hp: 40,
      atk: 11,
      def: 2,
      xp: 18,
      minFloor: 8,
      weight: 6,
      heavy: true,
      onHit: OnHit.steal,
      onHitChance: 0.2),
  MonsterDef(
      id: 'perfume', weak: {DamageKind.blunt},
      name: 'Vendeuse de parfum',
      sprite: Px.perfume,
      hp: 26,
      atk: 9,
      def: 1,
      xp: 15,
      behavior: Behavior.ranged,
      range: 3,
      minFloor: 7,
      weight: 6,
      feminine: true,
      onHit: OnHit.poison,
      onHitChance: 0.3),
  MonsterDef(
      id: 'boom', weak: {DamageKind.blade},
      name: 'Perchman',
      sprite: Px.boom,
      hp: 36,
      atk: 14,
      def: 2,
      xp: 20,
      minFloor: 10,
      weight: 7,
      heavy: true),
  MonsterDef(
      id: 'laugh', weak: {DamageKind.magic}, resist: {DamageKind.blade, DamageKind.blunt, DamageKind.pierce},
      name: 'Rire enregistré',
      sprite: Px.laugh,
      hp: 22,
      atk: 12,
      xp: 18,
      behavior: Behavior.erratic,
      minFloor: 10,
      weight: 6,
      onHit: OnHit.embarrass,
      onHitChance: 0.4),
  MonsterDef(
      id: 'dog', weak: {DamageKind.blunt},
      name: 'Chien de plateau dressé',
      sprite: Px.dog,
      hp: 34,
      atk: 15,
      def: 2,
      xp: 20,
      behavior: Behavior.charger,
      minFloor: 11,
      weight: 7),
  MonsterDef(
      id: 'shredder', weak: {DamageKind.magic}, resist: {DamageKind.blade},
      name: 'Broyeuse affamée',
      sprite: Px.shredder,
      hp: 64,
      atk: 20,
      def: 6,
      xp: 30,
      minFloor: 13,
      weight: 6,
      feminine: true,
      heavy: true),
  MonsterDef(
      id: 'coffee', weak: {DamageKind.blunt}, resist: {DamageKind.fire},
      name: 'Machine à café syndiquée',
      sprite: Px.coffee,
      hp: 50,
      atk: 10,
      def: 4,
      xp: 24,
      behavior: Behavior.healer,
      minFloor: 13,
      weight: 5,
      feminine: true),
  MonsterDef(
      id: 'form', weak: {DamageKind.fire},
      name: 'Formulaire B-666',
      sprite: Px.form,
      hp: 30,
      atk: 16,
      xp: 22,
      behavior: Behavior.erratic,
      minFloor: 13,
      weight: 6,
      onHit: OnHit.embarrass,
      onHitChance: 0.3),
  MonsterDef(
      id: 'manager', weak: {DamageKind.poison},
      name: 'Manager de proximité',
      sprite: Px.manager,
      hp: 56,
      atk: 20,
      def: 4,
      xp: 28,
      behavior: Behavior.charger,
      minFloor: 14,
      weight: 6),

  // ---------------------------------------------------------------- Boss (un par zone)
  MonsterDef(
      id: 'boss_ratking', weak: {DamageKind.fire},
      name: 'Roi Rat Syndical',
      sprite: Px.ratKing,
      hp: 55,
      atk: 6,
      def: 2,
      xp: 40,
      minFloor: 3,
      weight: 0,
      boss: true,
      summon: 'rat',
      summonEvery: 5),
  MonsterDef(
      id: 'boss_clown', weak: {DamageKind.magic}, resist: {DamageKind.fire},
      name: 'Bobo, clown pyromane',
      sprite: Px.bobo,
      hp: 140,
      atk: 12,
      def: 3,
      xp: 70,
      minFloor: 6,
      weight: 0,
      boss: true,
      onHit: OnHit.burn,
      onHitChance: 0.35,
      enrage: true,
      heavy: true),
  MonsterDef(
      id: 'boss_guard', weak: {DamageKind.magic}, resist: {DamageKind.blunt},
      name: 'Vigile Suprême',
      sprite: Px.supremeGuard,
      hp: 300,
      atk: 19,
      def: 7,
      xp: 100,
      minFloor: 9,
      weight: 0,
      boss: true,
      onHit: OnHit.stun,
      onHitChance: 0.25,
      summon: 'guard',
      summonEvery: 7,
      heavy: true),
  MonsterDef(
      id: 'boss_host', weak: {DamageKind.pierce},
      name: 'Présentatrice rivale',
      sprite: Px.diva,
      hp: 300,
      atk: 20,
      def: 6,
      xp: 140,
      minFloor: 12,
      weight: 0,
      boss: true,
      feminine: true,
      onHit: OnHit.embarrass,
      onHitChance: 0.5,
      summon: 'cameraman',
      summonEvery: 5),
  MonsterDef(
      id: 'boss_director', weak: {DamageKind.magic}, resist: {DamageKind.fire},
      name: 'Directeur des Programmes',
      sprite: Px.director,
      hp: 800,
      atk: 34,
      def: 10,
      xp: 200,
      minFloor: 15,
      weight: 0,
      boss: true,
      onHit: OnHit.poison,
      onHitChance: 0.35,
      summon: 'clerk',
      summonEvery: 4,
      enrage: true,
      heavy: true),
];

MonsterDef monsterById(String id) => monsterDefs.firstWhere((m) => m.id == id);
