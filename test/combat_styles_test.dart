import 'package:donjon_en_direct/content/combat_styles.dart';
import 'package:donjon_en_direct/content/items.dart';
import 'package:donjon_en_direct/content/monsters.dart';
import 'package:donjon_en_direct/core/entities.dart';
import 'package:donjon_en_direct/core/events.dart';
import 'package:donjon_en_direct/core/game.dart';
import 'package:donjon_en_direct/core/grid.dart';
import 'package:flutter_test/flutter_test.dart';

Game _calm(int seed) {
  final g = Game.newRun(seed);
  g.monsters.clear();
  g.chests.clear();
  g.floorItems.clear();
  g.features.clear();
  g.traps.clear();
  g.props.clear();
  g.boss = null;
  g.floorMod = null;
  g.challenge = null;
  return g;
}

Actor _spawn(Game g, String id, Pos p, {int hp = 999, int atk = 0}) {
  final def = monsterById(id);
  final a = Actor(
      id: 700 + g.monsters.length, name: def.name, sprite: def.sprite, pos: p, maxHp: hp, atk: atk, def: 0, monster: def)
    ..awake = true
    ..lastSeenTarget = g.player.pos;
  g.monsters.add(a);
  return a;
}

/// Une direction où [n] cases libres et visibles s'alignent devant le joueur.
Dir? _lineDir(Game g, int n) {
  for (final d in Dir.all) {
    var ok = true;
    for (var i = 1; i <= n; i++) {
      final p = g.player.pos + Pos(d.delta.x * i, d.delta.y * i);
      if (!g.isFree(p) || !g.visible.contains(p)) ok = false;
    }
    if (ok) return d;
  }
  return null;
}

Pos _at(Game g, Dir d, int n) => g.player.pos + Pos(d.delta.x * n, d.delta.y * n);

/// Joue [body] sur la première graine qui offre une ligne libre de [n] cases.
void _withLine(int n, void Function(Game g, Dir d) body) {
  for (var seed = 0; seed < 40; seed++) {
    final g = _calm(seed);
    final d = _lineDir(g, n);
    if (d == null) continue;
    body(g, d);
    return;
  }
  fail('pas de ligne libre');
}

int _playerHits(List<GameEvent> ev, Game g) =>
    ev.whereType<AttackEvent>().where((a) => a.attackerId == g.player.id && a.targetId >= 0).length;

void main() {
  group("Styles d'armes", () {
    test('chaque arme de contact a un style, les variantes à suffixe aussi', () {
      final all = [...weapons, ...junkWeapons];
      expect(all.map(styleOf).toSet().length, greaterThanOrEqualTo(8));
      expect(styleOf(withSuffix(itemById('mop'), 0)), WeaponStyle.sweep);
      expect(styleOf(null), WeaponStyle.fists);
    });

    test('dagues : deux frappes par coup', () {
      _withLine(1, (g, d) {
        g.weapon = itemById('butter_knife');
        _spawn(g, 'rat', _at(g, d, 1));
        expect(_playerHits(g.act(MoveAction(d)), g), 2);
      });
    });

    test('lance : frappe à 2 cases sans bouger', () {
      _withLine(2, (g, d) {
        g.weapon = itemById('parade_spear');
        final rat = _spawn(g, 'rat', _at(g, d, 2));
        final pos = g.player.pos;
        g.act(MoveAction(d));
        expect(g.player.pos, pos);
        expect(rat.hp, lessThan(999));
      });
    });

    test('lance : embroche aussi celui de derrière', () {
      _withLine(2, (g, d) {
        g.weapon = itemById('parade_spear');
        final a = _spawn(g, 'rat', _at(g, d, 1));
        final b = _spawn(g, 'rat', _at(g, d, 2));
        g.act(MoveAction(d));
        expect(a.hp, lessThan(999));
        expect(b.hp, lessThan(999));
        expect(g.skewers, 1);
      });
    });

    test('épée : la fente avance et frappe', () {
      _withLine(2, (g, d) {
        g.weapon = itemById('cosplay_sword');
        final rat = _spawn(g, 'rat', _at(g, d, 2));
        final mid = _at(g, d, 1);
        g.act(MoveAction(d));
        expect(g.player.pos, mid);
        expect(rat.hp, lessThan(999));
        expect(g.lunges, 1);
      });
    });

    test('fouet : le lasso attire la cible au contact', () {
      _withLine(2, (g, d) {
        g.weapon = itemById('mic');
        final rat = _spawn(g, 'rat', _at(g, d, 2));
        final mid = _at(g, d, 1);
        g.act(MoveAction(d));
        expect(rat.pos.isAdjacent4(g.player.pos) || rat.pos == mid, isTrue);
        expect(g.lassos, 1);
      });
    });

    test('balayage : touche les deux côtés de la cible', () {
      for (var seed = 0; seed < 60; seed++) {
        final g = _calm(seed);
        g.weapon = itemById('mop');
        for (final d in Dir.all) {
          final t = g.player.pos + d.delta;
          final s1 = t + Pos(d.delta.y, d.delta.x);
          final s2 = t + Pos(-d.delta.y, -d.delta.x);
          if (![t, s1, s2].every(g.isFree)) continue;
          final a = _spawn(g, 'rat', t);
          final b = _spawn(g, 'rat', s1);
          final c = _spawn(g, 'rat', s2);
          g.act(MoveAction(d));
          expect([a, b, c].every((m) => m.hp < 999), isTrue);
          expect(g.sweeps3, 1);
          return;
        }
      }
      fail('pas de place');
    });

    test('marteau : un coup lourd repousse, contre un mur il écrase', () {
      _withLine(2, (g, d) {
        g.weapon = itemById('frying_pan');
        final rat = _spawn(g, 'rat', _at(g, d, 1));
        final from = rat.pos;
        final ev = g.act(HeavyAction(d));
        expect(ev.whereType<MoveEvent>().any((e) => e.actorId == rat.id && e.from == from && e.to == _at(g, d, 2)),
            isTrue);
      });
      // Contre un mur : on cherche un monstre adossé à un mur.
      for (var seed = 0; seed < 60; seed++) {
        final g = _calm(seed);
        g.weapon = itemById('frying_pan');
        for (final d in Dir.all) {
          final t = g.player.pos + d.delta;
          if (!g.isFree(t) || g.level.walkable(t + d.delta)) continue;
          final rat = _spawn(g, 'rat', t);
          g.act(HeavyAction(d));
          expect(g.wallSmashes, 1);
          expect(rat.pos, t);
          return;
        }
        // Sinon on recule le joueur vers un mur : essai suivant.
      }
    });
  });

  group('Attaques de zone', () {
    test('le monstre annonce sa zone, puis frappe au tour suivant ; on peut esquiver', () {
      for (var seed = 0; seed < 60; seed++) {
        final g = _calm(seed);
        final d = _lineDir(g, 2);
        if (d == null) continue;
        final m = _spawn(g, 'stamp', _at(g, d, 2), atk: 4);
        // On attend que le tampon se décide (50 % par tour).
        for (var i = 0; i < 12 && m.zone.isEmpty; i++) {
          g.act(const WaitAction());
        }
        if (m.zone.isEmpty) continue;
        expect(g.intentOf(m), MonsterIntent.area);
        expect(m.zone, contains(g.player.pos));
        // Une case hors de la zone (et libre) : on s'y met.
        final safe = Dir.all.where((x) {
          final p = g.player.pos + x.delta;
          return g.isFree(p) && !m.zone.contains(p);
        }).firstOrNull;
        if (safe == null) continue;
        final hp = g.player.hp;
        final ev = g.act(MoveAction(safe));
        expect(ev.whereType<ZoneEvent>(), isNotEmpty);
        expect(g.zonesDodged, 1);
        expect(g.player.hp, greaterThanOrEqualTo(hp - 1));
        return;
      }
      fail('aucune zone observée');
    });

    test('rester dans la zone fait mal', () {
      for (var seed = 0; seed < 60; seed++) {
        final g = _calm(seed);
        final d = _lineDir(g, 2);
        if (d == null) continue;
        final m = _spawn(g, 'stamp', _at(g, d, 2), atk: 4);
        for (var i = 0; i < 12 && m.zone.isEmpty; i++) {
          g.act(const WaitAction());
        }
        if (m.zone.isEmpty) continue;
        final hp = g.player.hp;
        g.act(const WaitAction());
        expect(g.player.hp, lessThan(hp));
        return;
      }
      fail('aucune zone observée');
    });

    test('tous les motifs de zone référencés existent', () {
      for (final e in monsterZones.entries) {
        monsterById(e.key);
        for (final id in e.value) {
          zoneById(id);
        }
      }
    });
  });

  group('Défis du public', () {
    test('« sans être touché » réussi : or et compteur', () {
      _withLine(1, (g, d) {
        final rat = _spawn(g, 'rat', _at(g, d, 1), hp: 1);
        g.challenge = Challenge(ChallengeKind.untouched, 'test', targetId: rat.id, turnsLeft: 10);
        final gold = g.gold;
        g.act(MoveAction(d));
        expect(g.challenge, isNull);
        expect(g.challengesWon, 1);
        expect(g.gold, greaterThan(gold));
      });
    });

    test('« coup lourd » raté si on achève normalement', () {
      _withLine(1, (g, d) {
        final rat = _spawn(g, 'rat', _at(g, d, 1), hp: 1);
        g.challenge = Challenge(ChallengeKind.heavyFinish, 'test', targetId: rat.id, turnsLeft: 10);
        g.act(MoveAction(d));
        expect(g.challengesLost, 1);
      });
    });

    test('« coup lourd » réussi avec un coup lourd', () {
      _withLine(1, (g, d) {
        final rat = _spawn(g, 'rat', _at(g, d, 1), hp: 1);
        g.challenge = Challenge(ChallengeKind.heavyFinish, 'test', targetId: rat.id, turnsLeft: 10);
        g.act(HeavyAction(d));
        expect(g.challengesWon, 1);
      });
    });

    test('un défi expire', () {
      final g = _calm(3);
      g.challenge = Challenge(ChallengeKind.parry, 'test', base: g.parries, turnsLeft: 2);
      g.act(const WaitAction());
      g.act(const WaitAction());
      expect(g.challenge, isNull);
      expect(g.challengesLost, 1);
    });

    test('des défis se lancent tout seuls en combat', () {
      var started = 0;
      for (var seed = 0; seed < 10; seed++) {
        final g = Game.newRun(seed);
        for (var i = 0; i < 300 && !g.gameOver && g.backstage == null; i++) {
          if (g.activeFeature != null || g.pendingEvolution != null) break;
          final ev = g.act(MoveAction(Dir.all[(i ~/ 3) % 4]));
          if (ev.isEmpty) g.act(const WaitAction());
          started += ev.whereType<ChallengeEvent>().where((e) => e.state == ChallengeState.started).length;
        }
      }
      expect(started, greaterThan(0));
    });
  });
}
