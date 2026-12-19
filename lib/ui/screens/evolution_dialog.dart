import 'package:flutter/material.dart';

import '../../content/sprites.dart';
import '../../core/game.dart';
import '../game_controller.dart';
import '../render/sprite_atlas.dart';
import '../theme.dart';

/// Choix de l'évolution (classe / race) : trois propositions, dont un joker du public.
class EvolutionDialog extends StatelessWidget {
  const EvolutionDialog({super.key, required this.c, required this.atlas, required this.offers});

  final GameController c;
  final SpriteAtlas atlas;
  final List<EvolutionOffer> offers;

  static Future<void> show(BuildContext context, GameController c, SpriteAtlas atlas) {
    final offers = c.game.pendingEvolution;
    if (offers == null) return Future.value();
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(canPop: false, child: EvolutionDialog(c: c, atlas: atlas, offers: offers)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Palette.panel,
      insetPadding: const EdgeInsets.all(14),
      shape: const RoundedRectangleBorder(side: BorderSide(color: Color(0xFFC77DFF), width: 3)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('EVOLUTION !', textAlign: TextAlign.center, style: pixel(14, color: const Color(0xFFC77DFF))),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SpriteIcon(atlas, Sprites.maestro, size: 36),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "Mesdames et messieurs, notre candidat a atteint le niveau 3 ! Selon le règlement, article 12 "
                    "alinéa « on s'ennuyait », il doit maintenant changer de nature. Voici ce que la production propose, "
                    "au vu de son comportement. Le choix est définitif. Comme un tatouage.",
                    style: TextStyle(color: Palette.maestro, fontSize: 12, height: 1.35, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < offers.length; i++) _card(context, i, offers[i]),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, int i, EvolutionOffer o) {
    final d = o.def;
    final accent = o.wildcard ? const Color(0xFFFF90E0) : Palette.gold;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: const Color(0xFF2E2540),
        shape: Border.all(color: accent, width: 2),
        child: InkWell(
          onTap: () {
            Navigator.of(context).pop();
            c.chooseEvolution(i);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      color: Colors.black,
                      alignment: Alignment.center,
                      child: SpriteIcon(atlas, d.sprite, size: 56),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (o.wildcard) Text('CHOIX DU PUBLIC', style: pixel(6, color: accent)),
                          Text(d.name,
                              style: const TextStyle(color: Palette.text, fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 3),
                          Text(o.reason, style: TextStyle(color: accent, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(d.pitch,
                    style: const TextStyle(color: Palette.text, fontSize: 12, height: 1.35, fontStyle: FontStyle.italic)),
                const SizedBox(height: 6),
                Text(d.perks, style: const TextStyle(color: Color(0xFF9AD8FF), fontSize: 12, height: 1.35)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
