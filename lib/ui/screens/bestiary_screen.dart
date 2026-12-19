import 'package:flutter/material.dart';

import '../../content/bestiary.dart';
import '../../content/items.dart';
import '../../content/monsters.dart';
import '../../content/sprites.dart';
import '../../content/themes.dart';
import '../render/sprite_atlas.dart';
import '../theme.dart';

/// Ce que le joueur sait des monstres (profil + run en cours).
class BestiaryKnowledge {
  const BestiaryKnowledge({required this.seen, required this.kills, required this.traits});

  final Set<String> seen;
  final Map<String, int> kills;

  /// Faiblesses / résistances découvertes : « id:w:kind » ou « id:r:kind ».
  final Set<String> traits;

  bool knows(String id, bool weak, DamageKind k) => traits.contains('$id:${weak ? 'w' : 'r'}:${k.name}');
}

/// Le bestiaire : fiches (moqueuses) de toutes les créatures du donjon.
class BestiaryScreen extends StatefulWidget {
  const BestiaryScreen({super.key, required this.know, required this.atlas, this.focusId});

  final BestiaryKnowledge know;
  final SpriteAtlas atlas;

  /// Monstre à montrer directement.
  final String? focusId;

  static Future<void> show(BuildContext context, BestiaryKnowledge know, SpriteAtlas atlas, {String? focusId}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => BestiaryScreen(know: know, atlas: atlas, focusId: focusId),
      ));

  @override
  State<BestiaryScreen> createState() => _BestiaryScreenState();
}

class _BestiaryScreenState extends State<BestiaryScreen> with SingleTickerProviderStateMixin {
  final _focusKey = GlobalKey();
  late final AnimationController _blink;
  String? _open;

  BestiaryKnowledge get know => widget.know;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _open = widget.focusId;
    if (widget.focusId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final ctx = _focusKey.currentContext;
        if (ctx == null || !mounted) return;
        await Scrollable.ensureVisible(ctx,
            alignment: 0.15, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
        if (!mounted) return;
        await _blink.repeat(reverse: true, count: 3);
      });
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normal = monsterDefs.where((m) => !m.boss).toList();
    final bosses = monsterDefs.where((m) => m.boss).toList();
    final seen = monsterDefs.where((m) => know.seen.contains(m.id)).length;
    return Scaffold(
      backgroundColor: const Color(0xFF0E0A14),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Palette.panel,
              padding: const EdgeInsets.fromLTRB(4, 6, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Palette.text),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(child: Text('BESTIAIRE', style: pixel(12, color: Palette.gold))),
                      Text('$seen/${monsterDefs.length}', style: pixel(11)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SpriteIcon(widget.atlas, Sprites.maestro, size: 32),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            seen == 0
                                ? "Aucune fiche. Allez donc vous faire mordre par quelque chose, c'est pour la science."
                                : "Le guide officiel de la faune du donjon. Rédigé par la production, relu par personne. "
                                    "Frappez les monstres avec des choses différentes pour découvrir leurs points faibles.",
                            style: const TextStyle(
                                color: Palette.maestro, fontSize: 12, height: 1.35, fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var z = 0; z < themeDefs.length; z++) ...[
                      _zoneTitle(themeDefs[z].name),
                      for (final m in normal.where((m) => m.zone - 1 == z)) _entry(m),
                    ],
                    _zoneTitle('Têtes d\'affiche'),
                    for (final m in bosses) _entry(m),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _zoneTitle(String name) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 12, 2, 6),
        child: Text(name.toUpperCase().replaceAll('É', 'E').replaceAll('È', 'E'), style: pixel(8, color: Palette.muted)),
      );

  Widget _entry(MonsterDef m) {
    final seen = know.seen.contains(m.id);
    final kills = know.kills[m.id] ?? 0;
    final open = seen && _open == m.id;
    final focused = m.id == widget.focusId;
    Widget card = Material(
      color: seen ? Palette.panel : const Color(0xFF16111E),
      shape: Border.all(color: open ? Palette.gold : Palette.panelBorder, width: 2),
      child: InkWell(
        onTap: seen ? () => setState(() => _open = open ? null : m.id) : null,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    color: Colors.black,
                    alignment: Alignment.center,
                    child: SpriteIcon(widget.atlas, m.sprite,
                        size: 40, tint: seen ? m.tint : 0xFF3A3050),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(seen ? m.name : '???',
                            style: TextStyle(
                                color: seen ? Palette.text : Palette.muted, fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(
                          seen
                              ? '${m.behavior.label}${kills > 0 ? ' · $kills éliminé(s)' : ' · jamais vaincu'}'
                              : 'Pas encore croisé.',
                          style: const TextStyle(color: Palette.muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  if (seen) Icon(open ? Icons.expand_less : Icons.expand_more, color: Palette.muted),
                ],
              ),
              if (open) ..._details(m, kills),
            ],
          ),
        ),
      ),
    );
    if (focused) {
      card = AnimatedBuilder(
        animation: _blink,
        builder: (_, child) => DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: [BoxShadow(color: Palette.gold.withValues(alpha: 0.2 + 0.6 * _blink.value), blurRadius: 14)],
          ),
          child: child,
        ),
        child: card,
      );
    }
    return Padding(
      key: focused ? _focusKey : null,
      padding: const EdgeInsets.only(bottom: 8),
      child: card,
    );
  }

  List<Widget> _details(MonsterDef m, int kills) {
    // Les stats précises se méritent : 3 victimes (1 pour un boss).
    final stats = kills >= (m.boss ? 1 : 3);
    Widget chip(String text, Color color) => Container(
          margin: const EdgeInsets.only(right: 6, bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(border: Border.all(color: color)),
          child: Text(text, style: pixel(6, color: color)),
        );
    final weak = [
      for (final k in DamageKind.values)
        if (m.weak.contains(k)) know.knows(m.id, true, k) ? chip('FAIBLE : ${k.short}', const Color(0xFFFFB020)) : null,
    ];
    final resist = [
      for (final k in DamageKind.values)
        if (m.resist.contains(k)) know.knows(m.id, false, k) ? chip('RESISTE : ${k.short}', const Color(0xFF9AA0B0)) : null,
    ];
    final hiddenTraits = weak.where((w) => w == null).length + resist.where((w) => w == null).length;
    return [
      const SizedBox(height: 8),
      Text(bestiaryLore[m.id] ?? '...',
          style: const TextStyle(color: Palette.text, fontSize: 12, height: 1.4, fontStyle: FontStyle.italic)),
      const SizedBox(height: 8),
      Text(
        stats ? 'PV ${m.hp} · ATQ ${m.atk} · DEF ${m.def} · XP ${m.xp}' : 'Stats : éliminez-en ${m.boss ? 1 : 3} pour les connaître.',
        style: pixel(6, color: stats ? Palette.text : Palette.muted),
      ),
      const SizedBox(height: 6),
      Wrap(children: [...weak.whereType<Widget>(), ...resist.whereType<Widget>()]),
      if (hiddenTraits > 0)
        Text('$hiddenTraits particularité(s) à découvrir en combat.', style: const TextStyle(color: Palette.muted, fontSize: 11)),
      if (m.weak.isEmpty && m.resist.isEmpty)
        const Text('Aucun point faible connu. Ni fort. Il est juste... là.',
            style: TextStyle(color: Palette.muted, fontSize: 11)),
    ];
  }
}
