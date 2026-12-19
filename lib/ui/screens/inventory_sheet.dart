import 'package:flutter/material.dart';

import '../../content/combat_styles.dart';
import '../../content/crafting.dart';
import '../../content/spells.dart';
import '../../content/items.dart';
import '../../content/mastery.dart';
import '../../core/game.dart';
import '../game_controller.dart';
import '../render/sprite_atlas.dart';
import '../theme.dart';

/// Sac : équipement porté, objets, actions (utiliser / équiper / jeter).
class InventorySheet extends StatefulWidget {
  const InventorySheet({super.key, required this.c, required this.atlas});

  final GameController c;
  final SpriteAtlas atlas;

  static Future<void> show(
    BuildContext context,
    GameController c,
    SpriteAtlas atlas,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.panel,
      shape: const RoundedRectangleBorder(),
      builder: (_) => InventorySheet(c: c, atlas: atlas),
    );
  }

  @override
  State<InventorySheet> createState() => _InventorySheetState();
}

class _InventorySheetState extends State<InventorySheet> {
  /// Objet sélectionné : id d'un objet du sac, ou 'weapon' / 'trinket' pour l'équipement.
  String? selected;

  /// Onglet atelier (sinon : le sac).
  bool _workshop = false;

  /// Onglet des compétences.
  bool _stats = false;

  /// Branche d'artisanat affichée.
  Branch _branch = Branch.tinker;

  /// Dernier message de l'atelier (fabrication refusée, démontage…).
  String? _note;

  Game get g => widget.c.game;

  void _do(PlayerAction a) {
    widget.c.inventoryAction(a);
    setState(() => selected = null);
    if (g.gameOver) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.c,
      builder: (context, _) {
        final sel = _selectedDef();
        return SafeArea(
          // Défilable : le sac peut dépasser trente places en fin de run.
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _tab(
                        'SAC',
                        !_workshop && !_stats,
                        () => setState(() => _workshop = _stats = false),
                      ),
                      const SizedBox(width: 6),
                      _tab(
                        'ATELIER',
                        _workshop,
                        () => setState(() {
                          _workshop = true;
                          _stats = false;
                        }),
                      ),
                      const SizedBox(width: 6),
                      _tab(
                        'STATS',
                        _stats,
                        () => setState(() {
                          _stats = true;
                          _workshop = false;
                        }),
                      ),
                      const Spacer(),
                      Text(
                        'ATQ ${g.player.atk} DEF ${g.player.def}',
                        style: pixel(7, color: Palette.muted),
                      ),
                    ],
                  ),
                  if (_stats)
                    ..._statsView()
                  else if (_workshop)
                    ..._workshopView()
                  else ...[
                    const SizedBox(height: 14),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _slot('ARME', 'weapon', g.weapon)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _slot('DISTANCE', 'ranged', g.ranged),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _slot('ACCESSOIRE', 'trinket', g.trinket),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'OBJETS ${g.inventory.length}/${g.maxSlots}',
                      style: pixel(8, color: Palette.muted),
                    ),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 6,
                      shrinkWrap: true,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (var i = 0; i < g.maxSlots; i++)
                          i < g.inventory.length
                              ? _cell(g.inventory[i].def, g.inventory[i].count)
                              : _emptyCell(),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (sel != null) _details(sel) else _hint(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  ItemDef? _selectedDef() {
    switch (selected) {
      case null:
        return null;
      case 'weapon':
        return g.weapon;
      case 'trinket':
        return g.trinket;
      case 'ranged':
        return g.ranged;
      default:
        for (final i in g.inventory) {
          if (i.def.id == selected) return i.def;
        }
        return null;
    }
  }

  Widget _tab(String label, bool active, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? Palette.gold.withValues(alpha: 0.2)
            : Colors.transparent,
        border: Border.all(
          color: active ? Palette.gold : Palette.panelBorder,
          width: 2,
        ),
      ),
      child: Text(
        label,
        style: pixel(10, color: active ? Palette.gold : Palette.muted),
      ),
    ),
  );

  String _yieldText(Map<Component, int> y) =>
      y.entries.map((e) => '${e.key.label} x${e.value}').join(', ');

  // ---------------------------------------------------------------- atelier

  // ------------------------------------------------------------ compétences

  List<Widget> _statsView() {
    return [
      const SizedBox(height: 12),
      Text('COMPETENCES', style: pixel(8, color: Palette.muted)),
      const SizedBox(height: 4),
      const Text(
        "Elles progressent quand vous vous en servez, le temps d'une run.",
        style: TextStyle(color: Palette.muted, fontSize: 11),
      ),
      const SizedBox(height: 8),
      for (final m in Mastery.values) _mastery(m),
    ];
  }

  Widget _mastery(Mastery m) {
    final lvl = g.masteryLevel(m);
    final xp = g.masteryXpOf(m);
    final maxed = lvl >= masteryMax;
    final lo = masteryThresholds[lvl];
    final hi = maxed ? lo : masteryThresholds[lvl + 1];
    final ratio = maxed ? 1.0 : (xp - lo) / (hi - lo);
    final perks = masteryPerks.where((p) => p.mastery == m).toList();
    final color = Color(m.tint);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1424),
        border: Border.all(color: lvl > 0 ? color.withValues(alpha: 0.6) : Palette.panelBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpriteIcon(widget.atlas, m.sprite, size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(m.label, style: const TextStyle(color: Palette.text, fontSize: 14, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text(maxed ? 'MAX' : 'NIV $lvl', style: pixel(8, color: color)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  child: SizedBox(
                    height: 6,
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0.0, 1.0),
                      backgroundColor: const Color(0xFF2E2540),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  maxed ? masteryBonusText(m, lvl) : '${masteryBonusText(m, lvl)}  ·  $xp/$hi XP',
                  style: const TextStyle(color: Palette.text, fontSize: 11),
                ),
                Text(m.howTo, style: const TextStyle(color: Palette.muted, fontSize: 11)),
                for (final p in perks)
                  Text(
                    '${lvl >= p.level ? '✓' : 'Niv ${p.level}'} : ${p.text}',
                    style: TextStyle(fontSize: 11, color: lvl >= p.level ? const Color(0xFF8BE58B) : Palette.muted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _workshopView() {
    return [
      const SizedBox(height: 12),
      Text('BOURSE', style: pixel(8, color: Palette.muted)),
      const SizedBox(height: 6),
      if (Component.values.every((c) => g.materialCount(c) == 0))
        const Text('Vide. Ramassez le bric-à-brac par terre, cassez des caisses, démontez des objets.',
            style: TextStyle(color: Palette.muted, fontSize: 11)),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final c in Component.values.where((c) => g.materialCount(c) > 0))
            Container(
              padding: const EdgeInsets.fromLTRB(4, 3, 8, 3),
              decoration: BoxDecoration(
                color: const Color(0xFF2E2540),
                border: Border.all(color: Palette.panelBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SpriteIcon(widget.atlas, c.sprite, size: 22, tint: c.tint),
                  const SizedBox(width: 4),
                  Text(
                    '${g.materialCount(c)}',
                    style: pixel(
                      8,
                      color: g.materialCount(c) > 0
                          ? Palette.text
                          : Palette.muted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      if (_note != null) ...[
        const SizedBox(height: 8),
        Text(
          _note!,
          style: const TextStyle(color: Palette.maestro, fontSize: 12),
        ),
      ],
      const SizedBox(height: 12),
      Row(
        children: [
          for (final b in Branch.values)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _branch = b),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: _branch == b ? Color(b.color).withValues(alpha: 0.2) : Colors.transparent,
                    border: Border.all(color: _branch == b ? Color(b.color) : Palette.panelBorder, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(b.label, style: pixel(6, color: _branch == b ? Color(b.color) : Palette.muted)),
                      const SizedBox(height: 2),
                      Text('NIV ${g.masteryLevel(b.mastery)}', style: pixel(5, color: Palette.muted)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
      Text(_branchHint(_branch), style: const TextStyle(color: Palette.muted, fontSize: 11)),
      const SizedBox(height: 6),
      for (final r in recipes.where((r) => r.branch == _branch && r.level <= g.masteryLevel(r.branch.mastery) + 2))
        _recipe(r),
      if (recipes.any((r) => r.branch == _branch && r.level > g.masteryLevel(r.branch.mastery) + 2))
        Text(
          '+ ${recipes.where((r) => r.branch == _branch && r.level > g.masteryLevel(r.branch.mastery) + 2).length} recette(s) secrète(s) à débloquer en progressant.',
          style: TextStyle(color: Color(_branch.color), fontSize: 11),
        ),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(
          'Démontez les objets inutiles depuis l\'onglet SAC pour récupérer des composants. Fabriquer prend un tour '
          'et fait progresser la compétence de la branche.',
          style: TextStyle(color: Palette.muted, fontSize: 11),
        ),
      ),
    ];
  }

  String _branchHint(Branch b) => switch (b) {
        Branch.tinker => 'Munitions, gadgets et objets à lancer. Le bricolage est aussi votre talent de démontage.',
        Branch.forge => 'Armes, protections et améliorations. Un forgeron qui se respecte finit à +7.',
        Branch.alchemy => 'Potions, enduits et bombes. Plus on distille, plus on en sert en double.',
        Branch.magic => 'Grimoires (sorts permanents), baguettes et babioles enchantées. Les sorts coûtent de la mana.',
      };

  Widget _recipe(Recipe r) {
    final why = g.whyNotCraft(r);
    final cost = g.recipeCost(r);
    final out = r.output == null ? null : itemById(r.output!);
    final target = r.upgrade == null ? null : g.upgradeTarget(r.upgrade!);
    final icon = out ?? target;
    final spell = r.spell == null ? null : spellById(r.spell!);
    final locked = r.level > g.masteryLevel(r.branch.mastery);
    final desc = r.desc.isNotEmpty ? r.desc : (spell?.desc ?? out?.desc ?? '');
    final title = r.upgrade == null
        ? r.name
        : target == null
        ? r.name
        : '${r.name} : ${g.nameOf(target)} → +${g.plusOf(target) + 1}';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1424),
        border: Border.all(
          color: why == null
              ? Palette.gold.withValues(alpha: 0.7)
              : Palette.panelBorder,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: spell != null
                ? SpriteIcon(widget.atlas, spell.sprite, size: 32, tint: spell.color)
                : icon == null
                    ? null
                    : Opacity(
                        opacity: locked ? 0.4 : 1,
                        child: SpriteIcon(
                          widget.atlas,
                          g.spriteOf(icon),
                          size: 32,
                          tint: g.tintOf(icon),
                        ),
                      ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: why == null ? Palette.text : Palette.muted,
                    fontSize: 13,
                  ),
                ),
                if (locked)
                  Text('${r.branch.mastery.label} niveau ${r.level} requis',
                      style: TextStyle(fontSize: 11, color: Color(r.branch.color))),
                if (desc.isNotEmpty && !locked)
                  Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: Palette.muted)),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final e in cost.entries)
                      Text(
                        '${e.key.label} ${g.materialCount(e.key)}/${e.value}',
                        style: TextStyle(
                          fontSize: 11,
                          color: g.materialCount(e.key) >= e.value
                              ? const Color(0xFF8BE58B)
                              : const Color(0xFFFF7A7A),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: why == null ? Palette.gold : const Color(0xFF3D3150),
              disabledBackgroundColor: const Color(0xFF3D3150),
              shape: const RoundedRectangleBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            onPressed: why == null
                ? () {
                    widget.c.inventoryAction(CraftAction(r.id));
                    setState(() => _note = 'Fabriqué : $title.');
                  }
                : () => setState(() => _note = why),
            child: Text(
              'FAIRE',
              style: pixel(8, color: why == null ? Palette.bg : Palette.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slot(String label, String key, ItemDef? d) {
    final active = selected == key;
    return GestureDetector(
      onTap: d == null ? null : () => setState(() => selected = key),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF2E2540),
          border: Border.all(
            color: active ? Palette.gold : Palette.panelBorder,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: d == null
                  ? null
                  : SpriteIcon(
                      widget.atlas,
                      g.spriteOf(d),
                      size: 32,
                      tint: g.tintOf(d),
                    ),
            ),
            const SizedBox(height: 4),
            Column(
              children: [
                Text(label, style: pixel(6, color: Palette.muted)),
                const SizedBox(height: 4),
                Text(
                  d?.name ?? '—',
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: d == null ? Palette.muted : Color(d.rarity.color),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(ItemDef d, int count) {
    final active = selected == d.id;
    return GestureDetector(
      key: ValueKey('inv-${d.id}'),
      onTap: () => setState(() => selected = d.id),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2E2540),
          border: Border.all(
            color: active
                ? Palette.gold
                : Color(d.rarity.color).withValues(alpha: 0.6),
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: SpriteIcon(
                widget.atlas,
                g.spriteOf(d),
                size: 40,
                tint: g.tintOf(d),
              ),
            ),
            if (count > 1)
              Positioned(
                right: 3,
                bottom: 2,
                child: Text('x$count', style: pixel(7, color: Palette.text)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emptyCell() => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF1A1424),
      border: Border.all(color: Palette.panelBorder),
    ),
  );

  Widget _hint() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 18),
    child: Text(
      'Touchez un objet pour le voir. Utiliser, équiper ou jeter prend un tour.',
      textAlign: TextAlign.center,
      style: TextStyle(color: Palette.muted, fontSize: 12),
    ),
  );

  Widget _details(ItemDef d) {
    final equipped =
        selected == 'weapon' || selected == 'trinket' || selected == 'ranged';
    final known = !d.mystery || g.identified.contains(d.effect);
    final buttons = <Widget>[
      if (equipped)
        _btn('RETIRER', () => _do(UnequipAction(d.kind)))
      else if (d.equippable)
        _btn('EQUIPER', () => _do(EquipAction(d.id)), primary: true)
      else if (d.kind == ItemKind.throwable)
        _btn('LANCER', () {
          Navigator.of(context).pop();
          widget.c.startThrow(d.id, g.throwRange(d));
        }, primary: true)
      else if (d.kind == ItemKind.consumable)
        _btn(
          known ? 'UTILISER' : 'GOUTER',
          () => _do(UseItemAction(d.id)),
          primary: true,
        ),
      if (!equipped && g.dismantleYield(d).isNotEmpty)
        _btn('DEMONTER', () {
          final y = g.dismantleYield(d);
          if (widget.c.dismantle(d.id)) {
            setState(() {
              selected = null;
              _note = 'Démonté : ${_yieldText(y)}.';
            });
          }
        }),
      if (!equipped) _btn('JETER', () => _do(DropAction(d.id))),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1424),
        border: Border.all(color: Color(d.rarity.color), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SpriteIcon(
                widget.atlas,
                g.spriteOf(d),
                size: 40,
                tint: g.tintOf(d),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.nameOf(d),
                      style: TextStyle(
                        color: Color(d.rarity.color),
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      known ? d.rarity.label : 'Non identifiée',
                      style: pixel(7, color: Palette.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (d.statLine.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(d.statLine, style: pixel(8, color: Palette.gold)),
          ],
          const SizedBox(height: 6),
          Text(
            g.descOf(d),
            style: const TextStyle(
              color: Palette.text,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          if (d.kind == ItemKind.weapon) ...[
            const SizedBox(height: 6),
            Text(
              'Geste ${styleOf(d).label.toUpperCase()} : ${styleOf(d).desc}',
              style: const TextStyle(color: Color(0xFF7FE0FF), fontSize: 12),
            ),
          ],
          if (d.equippable && !equipped) ...[
            const SizedBox(height: 6),
            Text(
              _compare(d),
              style: const TextStyle(color: Palette.muted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 10),
          Row(children: [for (final b in buttons) Expanded(child: b)]),
        ],
      ),
    );
  }

  String _compare(ItemDef d) {
    final cur = switch (d.kind) {
      ItemKind.weapon => g.weapon,
      ItemKind.ranged => g.ranged,
      _ => g.trinket,
    };
    if (cur == null) return 'Emplacement libre.';
    String diff(String label, num a, num b) {
      final delta = a - b;
      if (delta == 0) return '';
      return '$label ${delta > 0 ? '+' : ''}${delta is double ? '${(delta * 100).round()}%' : delta}';
    }

    final parts = [
      diff('ATQ', d.atk, cur.atk),
      diff('DEF', d.def, cur.def),
      diff('PV', d.maxHp, cur.maxHp),
      diff('CRIT', d.crit, cur.crit),
      diff('VOL', d.lifesteal, cur.lifesteal),
    ].where((s) => s.isNotEmpty);
    return parts.isEmpty
        ? 'Équivalent à ${cur.name}.'
        : 'Par rapport à ${cur.name} : ${parts.join(', ')}';
  }

  Widget _btn(String label, VoidCallback onTap, {bool primary = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: primary
            ? FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Palette.gold,
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: onTap,
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: pixel(9, color: Palette.bg))),
              )
            : OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: onTap,
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: pixel(9))),
              ),
      );
}
