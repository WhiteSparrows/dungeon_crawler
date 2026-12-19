import 'pixel_art.dart';

/// Évolution du candidat, proposée au niveau [evolutionLevel] selon ce qu'il a fait pendant la run.
class EvolutionDef {
  const EvolutionDef({
    required this.id,
    required this.name,
    required this.sprite,
    required this.pitch,
    required this.perks,
    this.atk = 0,
    this.def = 0,
    this.maxHp = 0,
    this.mana = 0,
    this.spells = const [],
  });

  final String id;
  final String name;
  final int sprite;

  /// Présentation par MAESTRO.
  final String pitch;

  /// Effets, en clair.
  final String perks;
  final int atk;
  final int def;
  final int maxHp;
  final int mana;

  /// Sorts appris d'office.
  final List<String> spells;
}

/// Niveau du candidat auquel l'évolution est proposée.
const evolutionLevel = 3;

const evolutionDefs = <EvolutionDef>[
  EvolutionDef(
    id: 'thor',
    name: 'Homme-Thor (intérimaire)',
    sprite: Px.thor,
    pitch: "Vous avez tapé si fort et si souvent qu'un dieu nordique vous a pris pour son remplaçant. "
        "Contrat de trois mois, renouvelable, sans mutuelle.",
    perks: 'ATQ +1 · PV +5 · Vos coups au contact appellent parfois la foudre sur un monstre voisin · Sort : Foudre divine',
    atk: 1,
    maxHp: 5,
    spells: ['thunder'],
  ),
  EvolutionDef(
    id: 'angel',
    name: 'Ange de la régie',
    sprite: Px.angel,
    pitch: "Tant de bonnes actions ! Le Ciel a vu votre audience et vous propose un poste. Auréole fournie, "
        "ailes en kit (notice en suédois).",
    perks: 'PV +10 · DEF +1 · Régénération rapide · Une fois par étage, un coup fatal vous laisse à 1 PV · Sort : Premiers secours',
    def: 1,
    maxHp: 10,
    spells: ['heal'],
  ),
  EvolutionDef(
    id: 'tiefling',
    name: 'Mini-tiefling',
    sprite: Px.tiefling,
    pitch: "Pots-de-vin, offrandes volées, poisons bus avec gourmandise… L'Enfer a remarqué votre CV. "
        "Petites cornes, petite queue, grosse ambition.",
    perks: 'ATQ +1 · Vos coups enflamment souvent · Immunisé au feu · Or ramassé +25 %',
    atk: 1,
  ),
  EvolutionDef(
    id: 'alchemist',
    name: 'Alchimiste instable',
    sprite: Px.alchemist,
    pitch: "Vous avez bu tout ce qui traînait par terre. Votre sang est désormais à 40 % de potion. "
        "Les chimistes du monde entier vous détestent.",
    perks: 'Potions +50 % · Fioles toutes identifiées · Préparations en double 2 fois sur 5 · Chaque potion bue empoisonne les monstres au contact',
    maxHp: 5,
  ),
  EvolutionDef(
    id: 'smith',
    name: 'Forgeron du dimanche',
    sprite: Px.smith,
    pitch: "Démonter, marteler, souder au scotch. Vous sentez la ferraille et le génie. Surtout la ferraille.",
    perks: 'ATQ +1 · DEF +1 · Améliorations 40 % moins chères et jusqu\'à +8 · Chaque arme forgée sort avec un suffixe',
    atk: 1,
    def: 1,
  ),
  EvolutionDef(
    id: 'mage',
    name: 'Mage de PowerPoint',
    sprite: Px.mage,
    pitch: "Des étincelles, des transitions en fondu, des diapos qui explosent. Vous maîtrisez la magie la "
        "plus redoutée du monde de l'entreprise.",
    perks: 'Mana +8 · Mana qui remonte deux fois plus vite · Sorts +3 dégâts · Sorts : Boule de feu, Gel administratif',
    mana: 8,
    spells: ['fireball', 'frost'],
  ),
  EvolutionDef(
    id: 'slime',
    name: 'Homme-gelée',
    sprite: Px.slimeMan,
    pitch: "À force de manger des gelées de cantine, vous en êtes devenu une. Translucide, tremblotant, et "
        "secrètement délicieux.",
    perks: 'PV +15 · Immunisé au poison · +1 PV max à chaque monstre éliminé (25 au plus)',
    maxHp: 15,
  ),
  EvolutionDef(
    id: 'ratman',
    name: 'Rat-garou syndiqué',
    sprite: Px.ratMan,
    pitch: "Les rats vous ont vu en tuer tant qu'ils ont voté : vous êtes l'un des leurs. Carte du syndicat "
        "offerte, moustaches comprises.",
    perks: 'CRIT +10 % · Vol de vie 1 · Les rats et les cafards ne vous attaquent plus',
  ),
  EvolutionDef(
    id: 'star',
    name: 'Star du direct',
    sprite: Px.star,
    pitch: "Applaudissements, hype, pouvoir à gogo : le public ne voit plus que vous. MAESTRO est jaloux. "
        "Je ne suis PAS jaloux.",
    perks: 'Hype gagnée x1,5 · Recharge du pouvoir -40 % · Les sponsors vous adorent',
  ),
  EvolutionDef(
    id: 'cyborg',
    name: 'Cyborg de bricolage',
    sprite: Px.cyborg,
    pitch: "Vous avez démonté tant d'objets que vous avez fini par vous remonter vous-même. Il reste une vis. "
        "On ne sait pas où elle va.",
    perks: 'DEF +1 · Dégâts à distance +2 · Démontage : +1 composant · Immunisé à l\'étourdissement',
    def: 1,
  ),
  EvolutionDef(
    id: 'ghost',
    name: 'Fantôme en CDD',
    sprite: Px.ghostTemp,
    pitch: "Vous passez partout, vous voyez tout, personne ne vous remarque. Comme un stagiaire, mais en "
        "plus transparent.",
    perks: 'Esquive un coup sur quatre · Les pièges ne se déclenchent plus · Les monstres endormis le restent · PV -5',
    maxHp: -5,
  ),
  EvolutionDef(
    id: 'cartknight',
    name: 'Chevalier du caddie',
    sprite: Px.cartKnight,
    pitch: "Parades, bousculades, vous tenez la ligne comme un chevalier tient son caddie un samedi de soldes.",
    perks: 'DEF +3 · Parer coûte 1 · Riposte doublée · POUSSER projette plus loin et fait double dégâts',
    def: 3,
  ),
  EvolutionDef(
    id: 'elf',
    name: 'Elfe de banlieue',
    sprite: Px.elf,
    pitch: "Tir, tir, tir. Vous visez si bien que les elfes de la forêt vous ont adopté. Enfin, ceux du "
        "parc derrière le centre commercial.",
    perks: 'Dégâts à distance +3 · Portée +1 · Une munition sur deux récupérée',
  ),
  EvolutionDef(
    id: 'gnome',
    name: 'Nain de jardin',
    sprite: Px.gnome,
    pitch: "On ne sait pas trop pourquoi. Le public a voté. Vous êtes petit, en céramique, et étonnamment "
        "solide. Bonnet rouge non négociable.",
    perks: 'PV +12 · DEF +2',
    def: 2,
    maxHp: 12,
  ),
  EvolutionDef(
    id: 'sandwich',
    name: 'Homme-sandwich',
    sprite: Px.sandwichMan,
    pitch: "Colis de sponsors, achats en coulisses : vous êtes désormais un panneau publicitaire. Littéralement.",
    perks: 'Les sponsors se remplissent deux fois plus vite · Boutique -25 % · Or ramassé +15 %',
  ),
  EvolutionDef(
    id: 'vampire',
    name: 'Vampire stagiaire',
    sprite: Px.vampire,
    pitch: "Tant de sang versé ! Un vampire vous a proposé un stage. Non rémunéré, mais nourri.",
    perks: 'Vol de vie 2 · ATQ +1 · PV -5',
    atk: 1,
    maxHp: -5,
  ),
];

EvolutionDef evolutionById(String id) => evolutionDefs.firstWhere((e) => e.id == id);
