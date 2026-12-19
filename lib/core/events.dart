import 'grid.dart';

/// Événements émis par le moteur à chaque tour. L'UI s'en sert pour animer,
/// la future couche « show » (audience, sponsors) s'en servira pour réagir.
sealed class GameEvent {
  const GameEvent();
}

class MoveEvent extends GameEvent {
  const MoveEvent(this.actorId, this.from, this.to);
  final int actorId;
  final Pos from;
  final Pos to;
}

class AttackEvent extends GameEvent {
  const AttackEvent({
    required this.attackerId,
    required this.targetId,
    required this.from,
    required this.to,
    required this.damage,
    this.crit = false,
    this.miss = false,
    this.ranged = false,
  });
  final int attackerId;
  final int targetId;
  final Pos from;
  final Pos to;
  final int damage;
  final bool crit;
  final bool miss;

  /// Tir à distance (projectile au lieu d'un coup au contact).
  final bool ranged;
}

class DeathEvent extends GameEvent {
  const DeathEvent(this.actorId, this.pos, this.sprite, {this.isPlayer = false});
  final int actorId;
  final Pos pos;
  final int sprite;
  final bool isPlayer;
}

class HealEvent extends GameEvent {
  const HealEvent(this.pos, this.amount);
  final Pos pos;
  final int amount;
}

class PickupEvent extends GameEvent {
  const PickupEvent(this.pos, this.label);
  final Pos pos;
  final String label;
}

/// Une compétence monte d'un niveau ([mastery] = index de `Mastery`).
class MasteryUpEvent extends GameEvent {
  const MasteryUpEvent(this.mastery, this.level, this.label);
  final int mastery;
  final int level;
  final String label;
}

class LevelUpEvent extends GameEvent {
  const LevelUpEvent(this.level);
  final int level;
}

class FloorEvent extends GameEvent {
  const FloorEvent(this.floor);
  final int floor;
}

class AchievementEvent extends GameEvent {
  const AchievementEvent(this.id);
  final String id;
}

/// Une loot box vient d'être gagnée (succès, montée de niveau, coffre).
class BoxGainedEvent extends GameEvent {
  const BoxGainedEvent(this.tierIndex, this.reason);
  final int tierIndex;
  final String reason;
}

/// Une potion / fiole a été bue ([unknown] : fiole mystère pas encore identifiée).
class ItemUsedEvent extends GameEvent {
  const ItemUsedEvent({this.unknown = false});
  final bool unknown;
}

class GoldEvent extends GameEvent {
  const GoldEvent(this.amount);
  final int amount;
}

class ItemPickedEvent extends GameEvent {
  const ItemPickedEvent();
}

/// Une mimique se révèle.
class RevealEvent extends GameEvent {
  const RevealEvent(this.pos);
  final Pos pos;
}

class SponsorGiftEvent extends GameEvent {
  const SponsorGiftEvent(this.sponsorIndex, this.tierIndex);
  final int sponsorIndex;
  final int tierIndex;
}

/// La régie lâche des monstres pour réveiller l'audience.
class TwistEvent extends GameEvent {
  const TwistEvent();
}

/// L'étage est en cours de démolition et blesse le joueur.
class DemolitionEvent extends GameEvent {
  const DemolitionEvent(this.damage);
  final int damage;
}

/// Le joueur quitte l'étage : interview puis coulisses.
class BackstageEvent extends GameEvent {
  const BackstageEvent();
}

/// Une altération (poison, feu, étourdi, gêné) touche un acteur.
class StatusEvent extends GameEvent {
  const StatusEvent(this.actorId, this.pos, this.statusIndex);
  final int actorId;
  final Pos pos;
  final int statusIndex;
}

/// Dégâts d'une altération en fin de tour.
class StatusDamageEvent extends GameEvent {
  const StatusDamageEvent(this.actorId, this.pos, this.damage, this.statusIndex);
  final int actorId;
  final Pos pos;
  final int damage;
  final int statusIndex;
}

/// Un boss apparaît à l'écran (première fois) ou tombe.
class BossEvent extends GameEvent {
  const BossEvent(this.name, {this.defeated = false});
  final String name;
  final bool defeated;
}

/// Le boss final est vaincu : la saison est gagnée.
class VictoryEvent extends GameEvent {
  const VictoryEvent();
}

/// Le joueur s'approche d'un lieu interactif : un choix s'ouvre.
class FeatureEvent extends GameEvent {
  const FeatureEvent(this.pos);
  final Pos pos;
}

/// Un piège se déclenche ou est repéré.
class TrapEvent extends GameEvent {
  const TrapEvent(this.pos, this.kindIndex, {this.triggered = true});
  final Pos pos;
  final int kindIndex;
  final bool triggered;
}

/// Un modificateur d'étage est annoncé.
class FloorModEvent extends GameEvent {
  const FloorModEvent(this.modIndex);
  final int modIndex;
}

/// Un kamikaze se met à gonfler ([exploded] faux) ou explose.
class KamikazeEvent extends GameEvent {
  const KamikazeEvent(this.actorId, this.pos, {this.exploded = false});
  final int actorId;
  final Pos pos;
  final bool exploded;
}

/// Le joueur utilise sa compétence.
class SkillEvent extends GameEvent {
  const SkillEvent(this.skillId);
  final String skillId;
}

/// Coup sur un point faible ([weak]) ou une résistance.
class WeaknessEvent extends GameEvent {
  const WeaknessEvent(this.pos, {required this.weak});
  final Pos pos;
  final bool weak;
}

/// Le combo du joueur augmente (affiché à partir de 2).
class ComboEvent extends GameEvent {
  const ComboEvent(this.count);
  final int count;
}

/// Un décor cassable vole en éclats.
class PropBreakEvent extends GameEvent {
  const PropBreakEvent(this.pos, this.kindIndex);
  final Pos pos;
  final int kindIndex;
}

/// Sort lancé (de [from] vers [to] ; même case pour un sort sur soi).
class SpellEvent extends GameEvent {
  const SpellEvent(this.spellId, this.from, this.to, this.color);
  final String spellId;
  final Pos from;
  final Pos to;
  final int color;
}

/// Un monstre endormi se réveille.
class WakeEvent extends GameEvent {
  const WakeEvent(this.actorId, this.pos);
  final int actorId;
  final Pos pos;
}

/// Le candidat peut évoluer : le choix attend le joueur.
class EvolutionEvent extends GameEvent {
  const EvolutionEvent();
}

/// Le candidat a évolué.
class EvolvedEvent extends GameEvent {
  const EvolvedEvent(this.evolutionId);
  final String evolutionId;
}

enum MessageKind { info, good, danger, maestro }

class MessageEvent extends GameEvent {
  const MessageEvent(this.text, [this.kind = MessageKind.info]);
  final String text;
  final MessageKind kind;
}

/// Une attaque de zone annoncée s'abat sur [cells].
class ZoneEvent extends GameEvent {
  const ZoneEvent(this.cells, this.color);
  final List<Pos> cells;
  final int color;
}

enum ChallengeState { started, won, lost }

/// Défi du public : lancé, réussi ou raté.
class ChallengeEvent extends GameEvent {
  const ChallengeEvent(this.text, this.state);
  final String text;
  final ChallengeState state;
}

/// Geste d'arme spécial (fente, allonge, lasso, balayage, écrasement…).
class StyleEvent extends GameEvent {
  const StyleEvent(this.label, this.pos);
  final String label;
  final Pos pos;
}
