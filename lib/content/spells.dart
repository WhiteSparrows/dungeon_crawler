/// Sortilèges : appris à l'atelier (branche MAGIE) ou offerts par une évolution, lancés avec de la mana.
class SpellDef {
  const SpellDef(this.id, this.name, this.desc, this.cost,
      {this.targeted = false, this.range = 5, required this.sprite, required this.color});
  final String id;
  final String name;
  final String desc;

  /// Coût en mana.
  final int cost;

  /// Vise un monstre (sinon : sur soi).
  final bool targeted;
  final int range;
  final int sprite;
  final int color;
}

const spellDefs = <SpellDef>[
  SpellDef('fireball', 'Boule de feu', 'Explose sur la cible et autour (rayon 1), enflamme.', 3,
      targeted: true, sprite: 130, color: 0xFFFF9F40),
  SpellDef('frost', 'Gel administratif', 'Dégâts et gel : la cible est étourdie 2 tours.', 2,
      targeted: true, sprite: 128, color: 0xFF75E3FF),
  SpellDef('lightning', 'Éclair de PowerPoint', 'Frappe la cible puis rebondit sur 2 monstres proches.', 3,
      targeted: true, sprite: 129, color: 0xFFFEE761),
  SpellDef('curse', 'Malédiction de la réunion', 'Empoisonne et met mal à l\'aise la cible. Elle prend +50 % de dégâts.',
      2, targeted: true, sprite: 125, color: 0xFFD176D0),
  SpellDef('heal', 'Premiers secours', 'Rend 25 % des PV max et retire le poison.', 4, sprite: 115, color: 0xFF8BE58B),
  SpellDef('shield', 'Bouclier en carton', 'DEF +3 pendant 8 tours.', 2, sprite: 102, color: 0xFFC0CBDC),
  SpellDef('blink', 'Téléportation de stagiaire', 'Vous déplace loin des monstres proches.', 2,
      sprite: 128, color: 0xFFC77DFF),
  SpellDef('meteor', 'Pluie de paillettes', 'Blesse tous les monstres en vue et les gêne.', 6,
      sprite: 102, color: 0xFFFF90E0),
  SpellDef('thunder', 'Foudre divine (intérim)', 'Frappe tous les monstres au contact, les étourdit.', 3,
      sprite: 117, color: 0xFFFEE761),
];

SpellDef spellById(String id) => spellDefs.firstWhere((s) => s.id == id);
