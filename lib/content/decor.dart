import 'pixel_art.dart';

/// Objets de décor qu'on peut casser en les frappant.
enum PropKind {
  /// Caisse : bric-à-brac, or, parfois un objet ou un cafard surpris.
  crate('Caisse', Px.crate),

  /// Poubelle : bric-à-brac garanti, odeur offerte.
  trash('Poubelle', Px.trash),

  /// Baril rouge : explose (rayon 1) quand on le frappe, qu'on lui tire dessus ou qu'on y pousse un monstre.
  barrel('Baril explosif', Px.redBarrel);

  const PropKind(this.label, this.sprite);
  final String label;
  final int sprite;
}

/// Décor d'une zone : meubles (bloquent le passage, pas la vue), détails au sol, eau.
class DecorSet {
  const DecorSet({required this.furniture, required this.overlays, this.water = false, this.centerpieces = const []});

  /// Meubles posés dans les salles.
  final List<int> furniture;

  /// Détails au sol (on marche dessus).
  final List<int> overlays;

  /// Gros éléments posés au centre de certaines salles.
  final List<int> centerpieces;

  /// Canaux d'eau dans certaines salles.
  final bool water;
}

const decorSets = <DecorSet>[
  // Égouts
  DecorSet(
    furniture: [Px.pipe, 82, Px.trash, 82],
    overlays: [Px.puddle, Px.bones, Px.grate, Px.mushrooms, Px.puddle],
    centerpieces: [Px.grate],
    water: true,
  ),
  // Parc d'attractions
  DecorSet(
    furniture: [Px.bench, Px.plant, Px.popcorn, Px.balloons, Px.trash],
    overlays: [Px.mushrooms, Px.puddle, Px.balloons],
    centerpieces: [Px.horse, Px.popcorn],
  ),
  // Centre commercial
  DecorSet(
    furniture: [Px.bench, Px.plant, Px.rack, Px.mannequin, Px.cart],
    overlays: [Px.rug, Px.papers],
    centerpieces: [Px.plant, Px.rack],
  ),
  // Plateau télé
  DecorSet(
    furniture: [Px.spotlight, Px.tripod, Px.chair, Px.spotlight],
    overlays: [Px.cables, Px.tapeMark, Px.cables],
    centerpieces: [Px.chair, Px.spotlight],
  ),
  // Administration
  DecorSet(
    furniture: [Px.desk, Px.cabinet, Px.cooler, Px.plant, Px.desk],
    overlays: [Px.papers, Px.rug, Px.cables],
    centerpieces: [Px.desk, Px.cooler],
  ),
];

/// Index de zone (0 à 4) d'un étage.
int zoneOf(int floor) => ((floor - 1) ~/ 3).clamp(0, decorSets.length - 1);
