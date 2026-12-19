import '../content/decor.dart';
import 'grid.dart';
import 'pathfinding.dart';
import 'rng.dart';

/// Un étage généré : tuiles, salles, départ, escalier et décor.
class Level {
  Level({
    required this.tiles,
    required this.rooms,
    required this.start,
    required this.stairs,
    Grid<int>? floorVariant,
    Map<Pos, int>? decor,
    List<(Pos, PropKind)>? propSpots,
    this.zone = 0,
  })  : floorVariant = floorVariant ?? Grid<int>(tiles.width, tiles.height, 0),
        decor = decor ?? {},
        propSpots = propSpots ?? [];

  final Grid<Tile> tiles;
  final List<Room> rooms;
  final Pos start;
  final Pos stairs;

  /// Variante de sol de chaque case (0 à 3), choisie salle par salle.
  final Grid<int> floorVariant;

  /// Sprite de décor par case : meuble (case [Tile.obstacle]) ou détail au sol.
  final Map<Pos, int> decor;

  /// Objets cassables à poser (caisses, poubelles, barils).
  final List<(Pos, PropKind)> propSpots;

  /// Zone (0 à 4) : décor et tuiles.
  final int zone;

  int get width => tiles.width;
  int get height => tiles.height;

  bool walkable(Pos p) => tiles.inBounds(p) && tiles[p].walkable;
}

enum _Shape { rect, rounded, pillars, cave, cross }

/// Génère un étage « salles + couloirs », garanti connexe, décoré selon sa zone.
class DungeonGenerator {
  DungeonGenerator(this.rng, {this.width = 36, this.height = 36});

  final Rng rng;
  final int width;
  final int height;

  Level generate({int floor = 1}) {
    final zone = zoneOf(floor);
    final tiles = Grid<Tile>(width, height, Tile.wall);
    final variant = Grid<int>(width, height, 0);
    final rooms = <Room>[];
    final shapes = <_Shape>[];
    final targetRooms = 7 + rng.range(0, 3) + (floor ~/ 3);

    for (var attempt = 0; attempt < 200 && rooms.length < targetRooms; attempt++) {
      final big = rng.chance(0.3);
      final w = rng.range(4, big ? 10 : 8);
      final h = rng.range(4, big ? 9 : 7);
      final x = rng.range(1, width - w - 2);
      final y = rng.range(1, height - h - 2);
      final room = Room(x, y, w, h);
      if (rooms.any((r) => r.intersects(room))) continue;
      final shape = rooms.isEmpty ? _Shape.rect : _pickShape(w, h);
      _carveRoom(tiles, room, shape);
      if (rooms.isNotEmpty) _carveCorridor(tiles, rooms.last.center, room.center);
      rooms.add(room);
      shapes.add(shape);
    }

    // Quelques boucles pour éviter les culs-de-sac et permettre de fuir.
    final extraLinks = rng.range(1, 3);
    for (var i = 0; i < extraLinks && rooms.length > 3; i++) {
      final a = rng.pick(rooms);
      final b = rng.pick(rooms);
      if (a != b) _carveCorridor(tiles, a.center, b.center);
    }

    final startRoom = rooms.first;
    final start = startRoom.center;

    // L'escalier va dans la salle la plus éloignée (en chemin réel) du départ.
    final dist = distanceMap(tiles, start, (p) => tiles[p].walkable);
    var stairsRoom = rooms.last;
    var best = -1;
    for (final r in rooms.skip(1)) {
      final d = dist[r.center] ?? -1;
      if (d > best) {
        best = d;
        stairsRoom = r;
      }
    }
    final stairs = stairsRoom.center;
    tiles[stairs] = Tile.stairsDown;

    // Les grottes et salles arrondies laissent parfois des recoins reliés en diagonale seulement :
    // on les rebouche (tout le sol doit être accessible à pied).
    final reach = distanceMap(tiles, start, (p) => tiles[p].walkable);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final p = Pos(x, y);
        if (tiles[p] == Tile.floor && !reach.containsKey(p)) tiles[p] = Tile.wall;
      }
    }

    // Sol : chaque salle a sa variante dominante (couloirs : variante 0, allées de gravier au parc).
    final corridorVariant = zone == 1 ? 3 : 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        variant.set(x, y, corridorVariant);
      }
    }
    for (final r in rooms) {
      final main = rng.nextInt(3);
      for (final p in r.cells) {
        variant[p] = rng.chance(0.8) ? main : rng.nextInt(4);
      }
    }

    final level = Level(
      tiles: tiles,
      rooms: rooms,
      start: start,
      stairs: stairs,
      floorVariant: variant,
      zone: zone,
    );
    _decorate(level, shapes, floor);
    return level;
  }

  _Shape _pickShape(int w, int h) {
    final options = <_Shape>[_Shape.rect, _Shape.rect, _Shape.cave];
    if (w >= 5 && h >= 5) options.addAll([_Shape.rounded, _Shape.cross]);
    if (w >= 7 && h >= 5) options.addAll([_Shape.pillars, _Shape.pillars]);
    return rng.pick(options);
  }

  void _carveRoom(Grid<Tile> tiles, Room r, _Shape shape) {
    final c = r.center;
    for (final p in r.cells) {
      final dx = p.x - r.x, dy = p.y - r.y;
      final edgeX = dx == 0 || dx == r.w - 1, edgeY = dy == 0 || dy == r.h - 1;
      var open = true;
      switch (shape) {
        case _Shape.rect:
          break;
        case _Shape.rounded:
          open = !(edgeX && edgeY);
        case _Shape.cave:
          open = !((edgeX || edgeY) && rng.chance(0.35));
        case _Shape.cross:
          final inH = dy >= r.h ~/ 4 && dy < r.h - r.h ~/ 4;
          final inV = dx >= r.w ~/ 4 && dx < r.w - r.w ~/ 4;
          open = inH || inV;
        case _Shape.pillars:
          // Piliers (murs) une case sur deux, loin du centre : ils cachent les monstres.
          final pillar = dx.isOdd && dy.isOdd && dx < r.w - 1 && dy < r.h - 1 && p.chebyshev(c) > 1;
          open = !pillar;
      }
      if (open) tiles[p] = Tile.floor;
    }
    tiles[c] = Tile.floor;
  }

  void _carveCorridor(Grid<Tile> tiles, Pos a, Pos b) {
    final horizontalFirst = rng.chance(0.5);
    if (horizontalFirst) {
      _hLine(tiles, a.x, b.x, a.y);
      _vLine(tiles, a.y, b.y, b.x);
    } else {
      _vLine(tiles, a.y, b.y, a.x);
      _hLine(tiles, a.x, b.x, b.y);
    }
  }

  void _hLine(Grid<Tile> tiles, int x1, int x2, int y) {
    for (var x = x1 < x2 ? x1 : x2; x <= (x1 < x2 ? x2 : x1); x++) {
      if (tiles.get(x, y) == Tile.wall) tiles.set(x, y, Tile.floor);
    }
  }

  void _vLine(Grid<Tile> tiles, int y1, int y2, int x) {
    for (var y = y1 < y2 ? y1 : y2; y <= (y1 < y2 ? y2 : y1); y++) {
      if (tiles.get(x, y) == Tile.wall) tiles.set(x, y, Tile.floor);
    }
  }

  // ---------------------------------------------------------------- décor

  /// Case entourée de sol (8 voisins praticables, sans meuble) : on peut y poser un bloqueur
  /// sans jamais couper un passage.
  bool _roomy(Level l, Pos p, Set<Pos> blocked) {
    if (l.tiles[p] != Tile.floor || p == l.start || p == l.stairs || blocked.contains(p)) return false;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (dx == 0 && dy == 0) continue;
        final q = Pos(p.x + dx, p.y + dy);
        if (!l.tiles.inBounds(q) || l.tiles[q] != Tile.floor || blocked.contains(q)) return false;
      }
    }
    return true;
  }

  bool _connected(Level l, Set<Pos> blocked) {
    final dist = distanceMap(l.tiles, l.start, (p) => l.tiles[p].walkable && !blocked.contains(p));
    for (var y = 0; y < l.height; y++) {
      for (var x = 0; x < l.width; x++) {
        final p = Pos(x, y);
        if (l.tiles[p].walkable && !blocked.contains(p) && !dist.containsKey(p)) return false;
      }
    }
    return true;
  }

  void _decorate(Level l, List<_Shape> shapes, int floor) {
    final set = decorSets[l.zone];
    final blocked = <Pos>{};

    for (var i = 1; i < l.rooms.length; i++) {
      final r = l.rooms[i];
      final isStairsRoom = r.contains(l.stairs);

      // Canal d'eau (égouts) avec un pont au milieu.
      if (set.water && r.w >= 5 && r.h >= 5 && !isStairsRoom && rng.chance(0.45)) {
        final horizontal = rng.chance(0.5);
        final cells = <Pos>[
          if (horizontal)
            for (var x = r.x; x <= r.x2; x++) Pos(x, r.center.y)
          else
            for (var y = r.y; y <= r.y2; y++) Pos(r.center.x, y),
        ].where((p) => l.tiles[p] == Tile.floor && p.chebyshev(r.center) > 0).toList();
        for (final p in cells) {
          l.tiles[p] = Tile.water;
        }
        if (!_connected(l, blocked)) {
          for (final p in cells) {
            l.tiles[p] = Tile.floor;
          }
        }
      }

      // Pièce maîtresse au centre des grandes salles.
      if (set.centerpieces.isNotEmpty && r.w >= 6 && r.h >= 5 && !isStairsRoom && rng.chance(0.4)) {
        final c = r.center;
        if (_roomy(l, c, blocked)) {
          l.tiles[c] = Tile.obstacle;
          l.decor[c] = rng.pick(set.centerpieces);
          blocked.add(c);
        }
      }

      // Meubles.
      final area = r.w * r.h;
      final furniture = rng.range(0, area ~/ 12 + 1);
      for (var k = 0; k < furniture; k++) {
        final p = Pos(rng.range(r.x, r.x2), rng.range(r.y, r.y2));
        if (!_roomy(l, p, blocked) || p.chebyshev(r.center) == 0) continue;
        l.tiles[p] = Tile.obstacle;
        l.decor[p] = rng.pick(set.furniture);
        blocked.add(p);
      }

      // Détails au sol.
      final details = rng.range(0, area ~/ 9 + 1);
      for (var k = 0; k < details; k++) {
        final p = Pos(rng.range(r.x, r.x2), rng.range(r.y, r.y2));
        if (l.tiles[p] != Tile.floor || l.decor.containsKey(p) || p == l.stairs) continue;
        l.decor[p] = rng.pick(set.overlays);
      }
    }

    // Objets cassables : caisses et poubelles partout, barils explosifs dès l'étage 2.
    final nBreakables = rng.range(2, 4) + floor ~/ 4;
    final nBarrels = floor >= 2 ? rng.range(1, 2) : 0;
    for (var k = 0; k < nBreakables + nBarrels; k++) {
      final r = l.rooms[rng.range(1, l.rooms.length - 1)];
      for (var tries = 0; tries < 8; tries++) {
        final p = Pos(rng.range(r.x, r.x2), rng.range(r.y, r.y2));
        if (!_roomy(l, p, blocked) || l.decor.containsKey(p)) continue;
        final kind = k >= nBreakables ? PropKind.barrel : (rng.chance(0.55) ? PropKind.crate : PropKind.trash);
        l.propSpots.add((p, kind));
        blocked.add(p);
        break;
      }
    }

    // Filet de sécurité : si malgré tout un passage est coupé, on retire les meubles.
    if (!_connected(l, blocked)) {
      for (final p in blocked) {
        if (l.tiles[p] == Tile.obstacle) l.tiles[p] = Tile.floor;
        l.decor.remove(p);
      }
      l.propSpots.clear();
    }
  }
}
