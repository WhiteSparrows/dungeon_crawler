import '../content/crafting.dart';
import '../content/decor.dart';
import '../content/features.dart';
import '../content/items.dart';
import '../content/monsters.dart';
import '../content/quests.dart';
import '../content/status.dart';
import 'grid.dart';

/// Un être vivant sur la grille : le joueur ou un monstre.
class Actor {
  Actor({
    required this.id,
    required this.name,
    required this.sprite,
    required this.pos,
    required this.maxHp,
    required this.atk,
    required this.def,
    this.monster,
  })  : hp = maxHp,
        disguised = monster?.disguise != null;

  final int id;
  final String name;

  /// Sprite (celui du joueur change quand il évolue).
  int sprite;
  Pos pos;
  int hp;
  int maxHp;
  int atk;
  int def;

  /// Définition du monstre (null pour le joueur).
  final MonsterDef? monster;

  /// Le monstre a repéré le joueur.
  bool awake = false;

  /// Monstre déguisé (mimique) : immobile et affiché comme un coffre.
  bool disguised;

  /// Dernière position connue du joueur.
  Pos? lastSeenTarget;

  /// Altérations en cours et tours restants.
  final statuses = <Status, int>{};

  /// Boss enragé (sous la moitié de ses PV).
  bool enraged = false;

  /// Compteur d'invocation des boss.
  int summonTimer = 0;

  /// Monstre vedette (modificateur d'étage) : doré, plus fort, mieux payé.
  bool elite = false;

  /// Kamikaze sur le point d'exploser.
  bool primed = false;

  /// Compteur de soins (soigneurs).
  int healTimer = 0;

  /// Coup lourd en préparation (frappe double au tour suivant si le joueur reste au contact).
  bool windup = false;

  /// Tireur en train de recharger après un tir.
  bool reloading = false;

  /// Dernier tour où ce monstre a reculé (un tireur ne recule pas deux tours de suite).
  int lastRetreatTurn = -10;

  /// Champion : affixe qui le rend plus dangereux (et plus rentable).
  Champion? champion;

  /// Endormi : n'agit pas tant qu'on ne le réveille pas. Le frapper = embuscade.
  bool asleep = false;

  /// Fonceur : charge annoncée (direction) et temps de repos.
  Dir? chargeDir;
  int chargeCooldown = 0;

  /// Attaque de zone annoncée : cases qui seront frappées au prochain tour du monstre.
  List<Pos> zone = [];
  String? zoneId;
  int zoneCooldown = 0;
  int zoneCount = 0;
  bool zoneHadPlayer = false;

  /// Maudit (sort) : prend 50 % de dégâts en plus pendant ces tours.
  int cursed = 0;

  bool hasStatus(Status s) => statuses.containsKey(s);
  bool get isBoss => monster?.boss ?? false;

  bool get isPlayer => monster == null;
  bool get alive => hp > 0;
  double get hpRatio => hp / maxHp;

  /// Sprite à afficher (le déguisement s'il y en a un).
  int get displaySprite => disguised ? (monster?.disguise ?? sprite) : sprite;
}

/// Objet, tas d'or ou bric-à-brac posé au sol.
class FloorItem {
  FloorItem.item(this.item, this.pos)
      : gold = 0,
        component = null,
        count = 0;
  FloorItem.gold(this.gold, this.pos)
      : item = null,
        component = null,
        count = 0;
  FloorItem.junk(Component this.component, this.count, this.pos)
      : item = null,
        gold = 0;

  final ItemDef? item;
  final int gold;

  /// Bric-à-brac (va dans la bourse, pas dans le sac).
  final Component? component;
  final int count;
  final Pos pos;
}

/// Décor cassable : caisse, poubelle, baril explosif.
class Prop {
  Prop(this.id, this.pos, this.kind);
  final int id;
  final Pos pos;
  final PropKind kind;
}

/// Coffre au trésor : on le frappe pour l'ouvrir et il donne une loot box.
class Chest {
  Chest(this.pos, this.tier);
  final Pos pos;
  final BoxTier tier;
}

/// Lieu interactif (fontaine, autel, distributeur…).
class Feature {
  Feature(this.pos, this.kind, {this.sponsorIndex = 0});
  final Pos pos;
  final FeatureKind kind;

  /// Sponsor honoré par un autel.
  final int sponsorIndex;
  bool used = false;
}

/// Quête d'un PNJ, valable pour l'étage en cours.
class Quest {
  Quest(this.npc, this.feature);
  final NpcDef npc;

  /// Le PNJ sur la carte.
  final Feature feature;
  int goal = 1;
  int progress = 0;
  bool accepted = false;
  bool rewarded = false;

  /// Type de monstre visé (chasse, ménage), ou null pour « n'importe lesquels ».
  String? monsterId;

  /// Identifiant du monstre vedette à abattre.
  int? targetId;

  /// Objet perdu : position sur la carte (null une fois ramassé) et nom.
  Pos? itemPos;
  String itemName = '';
  Component? component;
  Stunt? stunt;

  bool get done => progress >= goal;

  /// Prénom du PNJ (« Raymond »).
  String get shortName => npc.name.split(',').first;
}

/// Piège caché.
class Trap {
  Trap(this.pos, this.kind);
  final Pos pos;
  final TrapKind kind;
  bool revealed = false;
}

/// Pile d'objets dans le sac.
class InvItem {
  InvItem(this.def, [this.count = 1]);
  final ItemDef def;
  int count;
}
