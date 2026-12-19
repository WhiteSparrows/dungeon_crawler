import 'items.dart';
import 'mastery.dart';
import 'pixel_art.dart';

/// Composant d'artisanat : matériaux et bric-à-brac. Rangé dans la bourse, il ne prend pas
/// de place dans le sac. Chaque composant sert surtout à une branche d'atelier.
enum Component {
  scrap('Ferraille', 74, 0xFFB0B0B8),
  wood('Bois', 63, 0xFFC08040),
  cloth('Tissu', 66, 0xFFE0C0A0),
  bone('Os', Px.bones, null),
  goo('Gelée', 108, 0xFF80F080),
  powder('Poudre', 82, 0xFF707070),
  crystal('Cristal', 101, 0xFF80D0FF),
  circuit('Circuit imprimé', 60, 0xFF60E0A0),
  // --- Bric-à-brac
  paperclip('Trombone', Px.paperclip, null),
  duck('Canard en plastique', Px.duck, null),
  sock('Chaussette orpheline', Px.sock, null),
  battery('Pile usagée', Px.battery, null),
  bolt('Vis rouillée', Px.bolt, null),
  tape('Scotch', Px.tape, null),
  spoon('Cuillère tordue', Px.spoon, null),
  mushroom('Champignon fluo', Px.mushrooms, null),
  herb('Herbe louche', Px.plant, 0xFFB0FF90),
  coffee('Marc de café', Px.cup, null),
  glitter('Paillettes', 102, 0xFFFF90E0),
  ink('Encre de tampon', 125, 0xFF8080C0);

  const Component(this.label, this.sprite, this.tint);
  final String label;
  final int sprite;
  final int? tint;

  /// Bric-à-brac (trouvé par terre, dans les caisses et les poubelles).
  bool get junk => index >= Component.paperclip.index;
}

/// Branches de l'atelier. Chacune progresse avec sa propre compétence.
enum Branch {
  forge('FORGE', Mastery.forge, 0xFFFF9A6A),
  alchemy('ALCHIMIE', Mastery.alchemy, 0xFF8BE58B),
  magic('MAGIE', Mastery.magic, 0xFFC890FF),
  tinker('BRICOLAGE', Mastery.crafting, 0xFFB0B0B8);

  const Branch(this.label, this.mastery, this.color);
  final String label;
  final Mastery mastery;
  final int color;
}

/// Ce que donne le démontage d'un objet (quantités de base, avant la rareté).
Map<Component, int> baseYield(ItemDef d) {
  final custom = d.yields;
  if (custom != null) return custom;
  final r = d.rarity.index + 1; // commun x1 … légendaire x4
  switch (d.kind) {
    case ItemKind.weapon:
      final wooden = d.sprite == 129 || d.sprite == 130 || d.sprite == 131;
      return {
        Component.scrap: wooden ? (r + 1) ~/ 2 : r,
        if (wooden) Component.wood: r,
        if (!wooden) Component.bolt: 1,
        if (d.rarity.index >= 2) Component.crystal: d.rarity.index - 1,
      };
    case ItemKind.ranged:
      return {
        if (d.magic) Component.crystal: r else Component.wood: r,
        Component.scrap: 1,
        if (d.magic) Component.glitter: 1,
        if (d.magic && d.rarity.index >= 2) Component.circuit: 1,
      };
    case ItemKind.trinket:
      return {Component.crystal: r, Component.paperclip: 1};
    case ItemKind.throwable:
      return {if (d.aoe > 0) Component.powder: 2 else Component.scrap: 1};
    case ItemKind.consumable:
      if (d.id == 'bandage') return {Component.cloth: 1, Component.goo: 1};
      if (d.id == 'remote') return {Component.circuit: 2, Component.battery: 1};
      if (d.id == 'whistle') return {Component.scrap: 1};
      if (d.bagSlots > 0) return {Component.cloth: d.bagSlots ~/ 2 + 1, Component.sock: 1};
      if (d.id == 'confetti_barrel') return {Component.powder: 2, Component.cloth: 1};
      return {Component.goo: 1};
    case ItemKind.ammo:
      return const {};
  }
}

/// Matériau que lâchent parfois les monstres.
Component dropOf(String monsterId) => switch (monsterId) {
      'rat' || 'gasbag' || 'croc' || 'boss_ratking' || 'dog' => Component.bone,
      'slime' || 'spitter' || 'medic' || 'makeup' || 'fatberg' || 'cottoncandy' => Component.goo,
      'bat' || 'firebat' || 'spider' || 'clown' || 'mascot' || 'fan' => Component.cloth,
      'bandit' || 'carny' || 'shopper' || 'juggler' || 'paparazzi' => Component.wood,
      'drone' || 'printer' || 'cameraman' || 'promoter' || 'shredder' => Component.circuit,
      'ghost' || 'lightghost' || 'stamp' || 'laugh' => Component.crystal,
      'intern' || 'archivist' || 'clerk' || 'form' => Component.ink,
      'cockroach' || 'plunger' => Component.mushroom,
      'balloon' || 'teacup' || 'perfume' => Component.glitter,
      'cart' || 'santa' || 'manager' => Component.bolt,
      'coffee' => Component.coffee,
      'boom' || 'guard' || 'crab' => Component.battery,
      _ => Component.scrap,
    };

/// Amélioration d'un équipement porté.
enum UpgradeSlot { weapon, trinket, ranged }

/// Recette d'atelier : produit un objet, améliore un équipement porté ou apprend un sort.
class Recipe {
  const Recipe(this.id, this.name, this.branch, this.inputs,
      {this.output, this.upgrade, this.spell, this.level = 0, this.desc = ''});
  final String id;
  final String name;
  final Branch branch;
  final Map<Component, int> inputs;

  /// Objet produit (id), ou null pour une amélioration / un sort.
  final String? output;
  final UpgradeSlot? upgrade;

  /// Sort appris (id, voir spells.dart).
  final String? spell;

  /// Niveau de la compétence de la branche nécessaire.
  final int level;
  final String desc;
}

/// Niveau d'amélioration maximal d'un équipement (le forgeron va plus loin).
const maxUpgrade = 5;

const recipes = <Recipe>[
  // ------------------------------------------------------------ Bricolage
  Recipe('r_stones', 'Cailloux x8', Branch.tinker, {Component.scrap: 1}, output: 'stones'),
  Recipe('r_arrows', 'Flèches x5', Branch.tinker, {Component.wood: 1, Component.bone: 1}, output: 'arrows'),
  Recipe('r_clips', 'Trombones dépliés x10', Branch.tinker, {Component.paperclip: 2}, output: 'clip_ammo',
      desc: 'Munitions pour la fronde et la sarbacane.'),
  Recipe('r_knife', 'Couteau de lancer', Branch.tinker, {Component.scrap: 2}, output: 'throw_knife'),
  Recipe('r_brick', 'Brique', Branch.tinker, {Component.scrap: 1, Component.bone: 1}, output: 'brick'),
  Recipe('r_jar', 'Bocal de cornichons', Branch.tinker, {Component.goo: 1, Component.cloth: 1}, output: 'pickle_jar'),
  Recipe('r_bandage', 'Pansement sponsorisé', Branch.tinker, {Component.cloth: 2, Component.tape: 1},
      output: 'bandage'),
  Recipe('r_whistle', "Sifflet d'arbitre", Branch.tinker, {Component.paperclip: 1, Component.spoon: 1},
      output: 'whistle', level: 1),
  Recipe('r_duck', 'Canard-leurre couineur', Branch.tinker, {Component.duck: 1, Component.tape: 1},
      output: 'squeaky_duck', level: 1),
  Recipe('r_pouch', 'Banane de touriste', Branch.tinker, {Component.cloth: 3, Component.tape: 1},
      output: 'tourist_pouch', level: 1),
  Recipe('r_sling', 'Lance-chaussette', Branch.tinker, {Component.sock: 2, Component.wood: 1, Component.tape: 1},
      output: 'sock_launcher', level: 2),
  Recipe('r_remote', 'Télécommande de la régie', Branch.tinker, {Component.circuit: 2, Component.battery: 1},
      output: 'remote', level: 3),
  Recipe('r_hiking', 'Sac de randonnée', Branch.tinker,
      {Component.cloth: 4, Component.sock: 2, Component.tape: 2}, output: 'hiking_bag', level: 3),
  Recipe('r_taser', 'Taser maison', Branch.tinker, {Component.battery: 3, Component.circuit: 1, Component.tape: 1},
      output: 'diy_taser', level: 5),
  // ------------------------------------------------------------ Forge
  Recipe('u_weapon', "Affûter l'arme", Branch.forge, {Component.scrap: 4, Component.crystal: 1},
      upgrade: UpgradeSlot.weapon, desc: "ATQ +1 sur l'arme portée (cumulable)."),
  Recipe('u_trinket', "Renforcer l'accessoire", Branch.forge, {Component.crystal: 3, Component.scrap: 2},
      upgrade: UpgradeSlot.trinket, desc: "DEF +1 sur l'accessoire porté (cumulable)."),
  Recipe('u_ranged', "Calibrer l'arme à distance", Branch.forge, {Component.wood: 3, Component.scrap: 2},
      upgrade: UpgradeSlot.ranged, desc: "Dégâts +1 sur l'arme à distance portée (cumulable)."),
  Recipe('f_clipsword', 'Épée en trombones', Branch.forge, {Component.paperclip: 4, Component.tape: 1},
      output: 'clip_sword'),
  Recipe('f_lid', 'Couvercle de poubelle (bouclier)', Branch.forge, {Component.scrap: 3, Component.bolt: 2},
      output: 'trash_lid', level: 1),
  Recipe('f_spoonmace', 'Masse à cuillères', Branch.forge,
      {Component.spoon: 3, Component.scrap: 2, Component.wood: 1}, output: 'spoon_mace', level: 2),
  Recipe('f_crossbow', 'Arbalète de bureau', Branch.forge,
      {Component.wood: 3, Component.paperclip: 3, Component.bolt: 1}, output: 'desk_crossbow', level: 3),
  Recipe('f_cans', 'Armure en canettes', Branch.forge, {Component.scrap: 5, Component.bolt: 2, Component.tape: 2},
      output: 'can_armor', level: 3),
  Recipe('f_umbrella', 'Hallebarde-parapluie', Branch.forge,
      {Component.scrap: 3, Component.cloth: 2, Component.bolt: 2}, output: 'umbrella_halberd', level: 4),
  Recipe('f_battery', 'Lame à piles', Branch.forge,
      {Component.battery: 2, Component.scrap: 3, Component.circuit: 1}, output: 'battery_blade', level: 5),
  Recipe('f_jackhammer', 'Marteau-piqueur de chantier', Branch.forge,
      {Component.scrap: 6, Component.battery: 2, Component.bolt: 3}, output: 'jackhammer', level: 7),
  // ------------------------------------------------------------ Alchimie
  Recipe('r_potion', 'Potion de soin', Branch.alchemy, {Component.goo: 3, Component.crystal: 1},
      output: 'heal_potion'),
  Recipe('a_herbal', 'Tisane de grand-mère', Branch.alchemy, {Component.herb: 2, Component.goo: 1},
      output: 'herbal_tea', desc: 'Soin modeste, retire le poison et le feu.'),
  Recipe('a_mana', 'Potion de mana', Branch.alchemy, {Component.mushroom: 2, Component.crystal: 1},
      output: 'mana_potion'),
  Recipe('a_coffee', 'Café serré de la régie', Branch.alchemy, {Component.coffee: 2}, output: 'espresso'),
  Recipe('r_sauce', 'Sauce piquante explosive', Branch.alchemy, {Component.goo: 1, Component.powder: 1},
      output: 'hot_sauce'),
  Recipe('r_bomb', 'Bombe artisanale', Branch.alchemy, {Component.powder: 2, Component.scrap: 1}, output: 'bomb',
      level: 1),
  Recipe('a_stink', 'Boule puante', Branch.alchemy, {Component.mushroom: 2, Component.sock: 1},
      output: 'stink_bomb', level: 2),
  Recipe('a_firecoat', 'Huile de friture enflammée', Branch.alchemy, {Component.goo: 2, Component.powder: 2},
      output: 'fire_oil', level: 2),
  Recipe('a_venomcoat', 'Venin de fond de frigo', Branch.alchemy, {Component.mushroom: 2, Component.goo: 1},
      output: 'venom_oil', level: 2),
  Recipe('r_barrel', 'Baril de confettis explosifs', Branch.alchemy, {Component.powder: 2, Component.cloth: 2},
      output: 'confetti_barrel', level: 3),
  Recipe('a_beer', 'Bière de vestiaire (rage)', Branch.alchemy, {Component.coffee: 2, Component.mushroom: 2},
      output: 'locker_beer', level: 3),
  Recipe('a_protein', 'Élixir protéiné', Branch.alchemy,
      {Component.bone: 3, Component.coffee: 2, Component.crystal: 1}, output: 'protein_elixir', level: 4),
  Recipe('a_concrete', 'Sirop de bétonnière', Branch.alchemy,
      {Component.goo: 3, Component.bone: 2, Component.herb: 2}, output: 'concrete_syrup', level: 4),
  Recipe('a_bigheal', 'Grand élixir de soin', Branch.alchemy,
      {Component.goo: 3, Component.herb: 2, Component.crystal: 2}, output: 'grand_elixir', level: 6),
  // ------------------------------------------------------------ Magie
  Recipe('m_fireball', 'Sort : Boule de feu', Branch.magic, {Component.crystal: 1, Component.powder: 2},
      spell: 'fireball'),
  Recipe('m_shield', 'Sort : Bouclier en carton', Branch.magic, {Component.crystal: 1, Component.cloth: 1},
      spell: 'shield'),
  Recipe('m_frost', 'Sort : Gel administratif', Branch.magic, {Component.crystal: 1, Component.ink: 1},
      spell: 'frost', level: 1),
  Recipe('m_oracle', 'Canard oracle', Branch.magic, {Component.duck: 1, Component.glitter: 1},
      output: 'oracle_duck', level: 1),
  Recipe('m_heal', 'Sort : Premiers secours', Branch.magic, {Component.crystal: 2, Component.herb: 1},
      spell: 'heal', level: 2),
  Recipe('m_wand', 'Baguette-cuillère', Branch.magic,
      {Component.spoon: 1, Component.crystal: 2, Component.glitter: 1}, output: 'spoon_wand', level: 2),
  Recipe('m_lightning', 'Sort : Éclair de PowerPoint', Branch.magic,
      {Component.crystal: 2, Component.battery: 2}, spell: 'lightning', level: 3),
  Recipe('m_blink', 'Sort : Téléportation de stagiaire', Branch.magic,
      {Component.crystal: 2, Component.glitter: 1}, spell: 'blink', level: 3),
  Recipe('m_ring', 'Bague de mana', Branch.magic,
      {Component.crystal: 2, Component.glitter: 2, Component.paperclip: 1}, output: 'mana_ring', level: 3),
  Recipe('m_curse', 'Sort : Malédiction de la réunion', Branch.magic, {Component.ink: 2, Component.duck: 1},
      spell: 'curse', level: 4),
  Recipe('m_meteor', 'Sort : Pluie de paillettes', Branch.magic,
      {Component.crystal: 3, Component.glitter: 3}, spell: 'meteor', level: 6),
];

Recipe recipeById(String id) => recipes.firstWhere((r) => r.id == id);
