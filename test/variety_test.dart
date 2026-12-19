import 'package:donjon_en_direct/content/achievements.dart';
import 'package:donjon_en_direct/content/bestiary.dart';
import 'package:donjon_en_direct/content/crafting.dart';
import 'package:donjon_en_direct/content/decor.dart';
import 'package:donjon_en_direct/content/evolutions.dart';
import 'package:donjon_en_direct/content/items.dart';
import 'package:donjon_en_direct/content/mastery.dart';
import 'package:donjon_en_direct/content/monsters.dart';
import 'package:donjon_en_direct/content/pixel_art.dart';
import 'package:donjon_en_direct/content/spells.dart';
import 'package:donjon_en_direct/core/entities.dart';
import 'package:donjon_en_direct/core/events.dart';
import 'package:donjon_en_direct/core/game.dart';
import 'package:donjon_en_direct/core/grid.dart';
import 'package:donjon_en_direct/core/rng.dart';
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
  return g;
}

Actor _spawn(Game g, String id, Pos p, {int hp = 999, int atk = 0}) {
  final def = monsterById(id);
  final a = Actor(
      id: 900 + g.monsters.length, name: def.name, sprite: def.sprite, pos: p, maxHp: hp, atk: atk, def: 0, monster: def)
    ..awake = true
    ..lastSeenTarget = g.player.pos;
  g.monsters.add(a);
  return a;
}

Dir _freeDir(Game g) => Dir.all.firstWhere((d) => g.isFree(g.player.pos + d.delta));

void main() {
  group('Contenu', () {
    test('tous les sprites maison font 16x16 et rentrent dans la planche', () {
      for (final grid in allPixelGrids) {
        expect(grid.length, 16);
        for (final row in grid) {
          expect(row.length, 16, reason: row);
        }
      }
      expect(Px.end, lessThanOrEqualTo(12 * 23));
    });

    test('chaque monstre a sa fiche de bestiaire', () {
      for (final m in monsterDefs) {
        expect(bestiaryLore[m.id], isNotNull, reason: m.id);
      }
    });

    test('recettes : sorties, sorts et identifiants valides et uniques', () {
      expect(recipes.map((r) => r.id).toSet().length, recipes.length);
      for (final r in recipes) {
        if (r.output != null) itemById(r.output!);
        if (r.spell != null) spellById(r.spell!);
      }
      for (final b in Branch.values) {
        expect(recipes.where((r) => r.branch == b).length, greaterThanOrEqualTo(8), reason: b.label);
      }
    });

    test('succès : identifiants uniques, objets offerts existants, une évolution = un succès', () {
      expect(achievementDefs.map((a) => a.id).toSet().length, achievementDefs.length);
      expect(achievementDefs.length, greaterThanOrEqualTo(75));
      for (final a in achievementDefs) {
        if (a.item != null) itemById(a.item!);
      }
      for (final e in evolutionDefs) {
        achievementById('evo_${e.id}');
      }
    });

    test('objets à suffixe : identifiant stable, stats cumulées', () {
      final base = itemById('frying_pan');
      final v = withSuffix(base, 0);
      expect(itemById(v.id).name, v.name);
      expect(v.name, startsWith(base.name));
    });

    test("le tirage évite de ressortir sans cesse les mêmes objets", () {
      final rng = Rng(3);
      final seen = <String, int>{};
      for (var i = 0; i < 60; i++) {
        final it = rollItem(rng, Rarity.commun, 3, seen: seen);
        final b = it.id.split('~').first;
        seen[b] = (seen[b] ?? 0) + 1;
      }
      expect(seen.length, greaterThan(25));
    });
  });

  group('Décor', () {
    test('les étages ont du décor, des caisses et (dès 2) des barils', () {
      var barrels = 0;
      var decor = 0;
      for (var seed = 0; seed < 20; seed++) {
        final g = Game.newRun(seed);
        decor += g.level.decor.length;
        if (seed < 5) continue;
        g.debugToStairs();
        g.act(const DescendAction());
        g.leaveBackstage();
        barrels += g.props.where((p) => p.kind == PropKind.barrel).length;
      }
      expect(decor, greaterThan(100));
      expect(barrels, greaterThan(5));
    });

    test('casser une caisse en marchant dessus', () {
      final g = _calm(2);
      final d = _freeDir(g);
      g.props.add(Prop(777, g.player.pos + d.delta, PropKind.crate));
      final pos = g.player.pos;
      final ev = g.act(MoveAction(d));
      expect(ev.whereType<PropBreakEvent>(), isNotEmpty);
      expect(g.props, isEmpty);
      expect(g.player.pos, pos);
    });

    test('un baril explose et blesse ce qui est autour', () {
      final g = _calm(4);
      final d = _freeDir(g);
      final barrel = g.player.pos + d.delta;
      g.props.add(Prop(778, barrel, PropKind.barrel));
      final hp = g.player.hp;
      g.act(MoveAction(d));
      expect(g.barrelsExploded, 1);
      expect(g.player.hp, lessThan(hp));
    });
  });

  group('Combat', () {
    test('point faible : dégâts x1,5 et découverte notée', () {
      final g = _calm(5);
      final d = _freeDir(g);
      final rat = _spawn(g, 'rat', g.player.pos + d.delta);
      g.weapon = itemById('frying_pan'); // contondant
      g.fireCoat = 0;
      // Le rat craint le feu : un enduit de feu ne change pas la nature des coups, on tire au lance-flammes.
      final ev = <GameEvent>[];
      for (var i = 0; i < 6 && ev.whereType<WeaknessEvent>().isEmpty; i++) {
        ev.addAll(g.act(CastAction('fireball', rat.id)));
        g.knownSpells.add('fireball');
        g.mana = 20;
      }
      expect(ev.whereType<WeaknessEvent>().where((w) => w.weak), isNotEmpty);
      expect(g.discoveredTraits, contains('rat:w:fire'));
    });

    test("embuscade : un monstre endormi prend un critique assuré", () {
      final g = _calm(6);
      final d = _freeDir(g);
      final m = _spawn(g, 'rat', g.player.pos + d.delta)
        ..asleep = true
        ..awake = false;
      final ev = g.act(MoveAction(d));
      expect(ev.whereType<AttackEvent>().first.crit, isTrue);
      expect(g.sneakAttacks, 1);
      expect(m.asleep, isFalse);
    });

    test('combo : il monte quand on frappe tour après tour', () {
      final g = _calm(7);
      final d = _freeDir(g);
      _spawn(g, 'rat', g.player.pos + d.delta);
      for (var i = 0; i < 4; i++) {
        g.act(MoveAction(d));
      }
      expect(g.combo, greaterThanOrEqualTo(2));
      expect(g.bestCombo, greaterThanOrEqualTo(2));
    });

    test('les champions apparaissent dans les étages profonds', () {
      var champions = 0;
      for (var seed = 0; seed < 15; seed++) {
        final g = Game.newRun(seed);
        for (var f = 0; f < 4; f++) {
          g.debugToStairs();
          g.act(const DescendAction());
          g.leaveBackstage();
        }
        champions += g.monsters.where((m) => m.champion != null).length;
      }
      expect(champions, greaterThan(3));
    });
  });

  group('Magie', () {
    test("apprendre un sort à l'atelier puis le lancer coûte de la mana", () {
      final g = _calm(8);
      g.materials[Component.crystal] = 1;
      g.materials[Component.cloth] = 1;
      g.act(const CraftAction('m_shield'));
      expect(g.knownSpells, contains('shield'));
      final mana = g.mana;
      g.act(const CastAction('shield', -1));
      expect(g.shieldTurns, greaterThan(0));
      expect(g.mana, lessThanOrEqualTo(mana - spellById('shield').cost + 1));
    });

    test('sans assez de mana : refusé, aucun tour', () {
      final g = _calm(9);
      g.knownSpells.add('meteor');
      g.mana = 0;
      final t = g.turn;
      g.act(const CastAction('meteor', -1));
      expect(g.turn, t);
    });
  });

  group('Évolution', () {
    Game atLevel3(int seed) {
      final g = _calm(seed);
      final d = _freeDir(g);
      g.playerLevel = 2;
      g.xp = g.xpToNext - 1;
      final rat = _spawn(g, 'rat', g.player.pos + d.delta, hp: 1);
      while (rat.alive) {
        g.act(MoveAction(d));
      }
      return g;
    }

    test('niveau 3 : trois propositions distinctes, le jeu attend le choix', () {
      final g = atLevel3(10);
      final offers = g.pendingEvolution!;
      expect(offers.length, 3);
      expect(offers.map((o) => o.def.id).toSet().length, 3);
      expect(offers.last.wildcard, isTrue);
      final t = g.turn;
      expect(g.act(const WaitAction()), isEmpty);
      expect(g.turn, t);
    });

    test("choisir une évolution change l'apparence, les stats et les sorts", () {
      final g = atLevel3(11);
      final mage = g.pendingEvolution!.indexWhere((o) => o.def.id == 'mage');
      final pick = mage >= 0 ? mage : 0;
      final def = g.pendingEvolution![pick].def;
      expect(g.chooseEvolution(pick), isTrue);
      expect(g.evolution, def);
      expect(g.player.sprite, def.sprite);
      expect(g.knownSpells, containsAll(def.spells));
      expect(g.unlocked, contains('evo_${def.id}'));
      expect(g.act(const WaitAction()), isNotEmpty);
    });

    test('les propositions suivent le style de jeu', () {
      final g = _calm(12);
      g.masteryXp[Mastery.magic] = 500;
      g.playerLevel = 2;
      g.xp = g.xpToNext - 1;
      final d = _freeDir(g);
      final rat = _spawn(g, 'rat', g.player.pos + d.delta, hp: 1);
      while (rat.alive) {
        g.act(MoveAction(d));
      }
      expect(g.pendingEvolution!.first.def.id, 'mage');
    });
  });
}
