import 'dart:async';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../content/features.dart';
import 'audio.dart';
import 'render/fx.dart';
import '../content/items.dart';
import '../content/spells.dart';
import '../content/status.dart';
import '../content/interviews.dart';
import '../core/backstage.dart';
import '../core/entities.dart';
import '../core/events.dart';
import '../core/game.dart';
import '../core/grid.dart';
import '../core/pathfinding.dart';

/// Texte flottant (dégâts, soins, butin) en coordonnées de tuiles.
class Floater {
  Floater(this.text, this.x, this.y, this.color, this.bornMs, {this.big = false});
  final String text;
  final double x;
  final double y;
  final Color color;
  final int bornMs;
  final bool big;
}

class LogLine {
  const LogLine(this.text, this.kind);
  final String text;
  final MessageKind kind;
}

/// Coup appliqué au prochain contact avec un monstre.
enum CombatMode { quick, heavy, shove }

/// Visée en cours : tir avec l'arme à distance, lancer d'un objet ou sort.
class Targeting {
  const Targeting.shoot()
      : itemId = null,
        spellId = null,
        range = 0;
  const Targeting.throwing(this.itemId, this.range) : spellId = null;
  const Targeting.spell(this.spellId, this.range) : itemId = null;
  final String? itemId;
  final String? spellId;
  final int range;
  bool get isThrow => itemId != null;
  bool get isSpell => spellId != null;
}

/// Fait le lien entre le moteur (pur Dart) et l'écran : animations, déplacement auto, journal.
class GameController extends ChangeNotifier {
  GameController(TickerProvider vsync, int seed, {RunSetup setup = const RunSetup()})
      : game = Game.newRun(seed, setup: setup) {
    _start(vsync, game.initialEvents);
  }

  /// Reprend une partie sauvegardée (déjà rejouée).
  GameController.resume(TickerProvider vsync, this.game) {
    _start(vsync, [
      MessageEvent(
        "Et nous revoilà en direct ! Notre candidat avait fait une petite pause. "
        "Étage ${game.floor}, on reprend exactement où on en était.",
        MessageKind.maestro,
      ),
    ]);
  }

  void _start(TickerProvider vsync, List<GameEvent> initial) {
    _ticker = vsync.createTicker(_onTick);
    _ingest(initial);
    _snapshotPositions();
    _snapCamera = true;
    _ensureTicking();
  }

  static const turnMs = 130;
  static const floaterMs = 900;
  /// Nombre de tours pendant lesquels la bulle de MAESTRO reste affichée.
  static const maestroTurns = 6;

  final Game game;
  late final Ticker _ticker;

  /// Horloge (ms) mise à jour à chaque image tant qu'il y a quelque chose à animer.
  int nowMs = 0;
  int _turnStartMs = -100000;
  int _shakeStartMs = -100000;
  int _maestroSinceTurn = 0;

  /// Positions des acteurs avant le dernier tour (pour interpoler les déplacements).
  Map<int, Pos> prevPos = {};
  List<GameEvent> turnEvents = const [];
  bool _snapCamera = false;

  final floaters = <Floater>[];
  final log = <LogLine>[];
  String? maestro;

  List<Pos> _autoPath = [];
  Set<int> _autoKnownMonsters = {};

  /// Vibrations activées (réglage du profil).
  bool vibrations = true;

  /// Particules et traits de coups (purement cosmétiques).
  final fx = Fx();

  /// Animation de repos : alterne lentement (respiration, bulles, clignotements).
  int idlePhase = 0;
  Timer? _idleTimer;

  /// Lance l'animation de repos (≈ 2 images par seconde : économe en batterie).
  void startIdle() {
    _idleTimer ??= Timer.periodic(const Duration(milliseconds: 450), (_) {
      idlePhase++;
      for (final a in [game.player, ...game.monsters]) {
        if (!a.alive || !game.visible.contains(a.pos)) continue;
        if (a.hasStatus(Status.poison)) fx.wisp(a.pos.x.toDouble(), a.pos.y.toDouble(), nowMs, const Color(0xFF60E060));
        if (a.hasStatus(Status.burn)) fx.wisp(a.pos.x.toDouble(), a.pos.y.toDouble(), nowMs, const Color(0xFFFF9F40));
      }
      if (!fx.isEmpty) _ensureTicking();
      notifyListeners();
    });
  }

  int _fadeStartMs = -100000;
  int _levelUpMs = -100000;

  /// Fondu au noir à l'arrivée sur un étage (1 = noir, 0 = rien).
  double get floorFade {
    final age = nowMs - _fadeStartMs;
    return age >= 450 ? 0 : 1 - age / 450;
  }

  /// Éclat doré autour du joueur après une montée de niveau (0..1).
  double get levelUpGlow {
    final age = nowMs - _levelUpMs;
    return age >= 700 ? 0 : 1 - age / 700;
  }

  void _buzz(void Function() f) {
    if (vibrations) f();
  }

  /// Avancement de l'animation du tour courant (0..1).
  double get turnT {
    if (_snapCamera) return 1;
    final t = (nowMs - _turnStartMs) / turnMs;
    return t.clamp(0.0, 1.0);
  }

  bool get animating => turnT < 1;

  /// Secousse de caméra (en pixels) quand le joueur prend un coup.
  double get shake {
    final age = nowMs - _shakeStartMs;
    if (age > 220) return 0;
    return 5 * (1 - age / 220);
  }

  bool get maestroVisible => maestro != null && game.turn - _maestroSinceTurn < maestroTurns;

  bool get autoWalking => _autoPath.isNotEmpty;

  void dismissMaestro() {
    maestro = null;
    notifyListeners();
  }

  // --------------------------------------------------------------- actions

  void move(Dir dir) {
    _autoPath = [];
    targeting = null;
    final m = game.monsterAt(game.player.pos + dir.delta);
    if (m != null && !m.disguised) {
      _bump(dir);
    } else {
      _perform(MoveAction(dir));
    }
  }

  void wait() {
    _autoPath = [];
    _perform(const WaitAction());
  }

  void descend() {
    _autoPath = [];
    _perform(const DescendAction());
  }

  void quaff() {
    _autoPath = [];
    _perform(const QuaffAction());
  }

  // --------------------------------------------------------------- combat tactique

  CombatMode mode = CombatMode.quick;
  Targeting? targeting;

  /// Choisit le coup du prochain contact (re-toucher le même mode revient au coup rapide).
  void setMode(CombatMode m) {
    mode = mode == m ? CombatMode.quick : m;
    targeting = null;
    notifyListeners();
  }

  void parry() {
    _autoPath = [];
    targeting = null;
    _perform(const ParryAction());
  }

  /// Active / annule la visée de l'arme à distance.
  void toggleShoot() {
    targeting = targeting != null && !targeting!.isThrow ? null : const Targeting.shoot();
    mode = CombatMode.quick;
    notifyListeners();
  }

  /// Lance un sort : vise d'abord si le sort a une cible.
  void cast(String spellId) {
    _autoPath = [];
    final s = spellById(spellId);
    if (s.targeted) {
      targeting = Targeting.spell(spellId, game.spellRange(s));
      mode = CombatMode.quick;
      notifyListeners();
    } else {
      targeting = null;
      _perform(CastAction(spellId, -1));
    }
  }

  /// Choix de l'évolution (ne consomme pas de tour).
  void chooseEvolution(int index) {
    if (!game.chooseEvolution(index)) return;
    _levelUpMs = nowMs;
    _ingest(List.of(game.freeEvents));
    _ensureTicking();
    notifyListeners();
  }

  /// Visée pour lancer un objet du sac.
  void startThrow(String itemId, int range) {
    targeting = Targeting.throwing(itemId, range);
    mode = CombatMode.quick;
    notifyListeners();
  }

  /// Portée de la visée en cours.
  int get targetRange {
    final t = targeting;
    if (t == null) return 0;
    return t.isThrow || t.isSpell ? t.range : game.shootRange;
  }

  /// Décor qu'on peut viser (tir ou lancer, pas les sorts).
  bool canTargetProp(Prop p) =>
      targeting != null &&
      !targeting!.isSpell &&
      game.visible.contains(p.pos) &&
      p.pos.chebyshev(game.player.pos) <= targetRange;

  /// Monstres qu'on peut viser maintenant.
  bool canTarget(Actor m) =>
      targeting != null &&
      m.alive &&
      !m.disguised &&
      game.visible.contains(m.pos) &&
      m.pos.chebyshev(game.player.pos) <= targetRange;

  /// Coup au contact selon le mode choisi (puis retour au coup rapide).
  void _bump(Dir dir) {
    switch (mode) {
      case CombatMode.heavy:
        _perform(HeavyAction(dir));
      case CombatMode.shove:
        _perform(ShoveAction(dir));
      case CombatMode.quick:
        _perform(MoveAction(dir));
    }
    mode = CombatMode.quick;
  }

  /// Interrompt le déplacement automatique (ex. : un conseil s'affiche).
  void stopAutoWalk() => _autoPath = [];

  /// Compétence active du rôle.
  void skill() {
    _autoPath = [];
    _perform(const SkillAction());
  }

  /// Action d'inventaire (utiliser, équiper, retirer, jeter) : consomme un tour.
  void inventoryAction(PlayerAction action) {
    _autoPath = [];
    _perform(action);
  }

  /// Démonte un objet du sac (gratuit).
  bool dismantle(String itemId) {
    final ok = game.dismantle(itemId);
    if (ok) {
      GameAudio.instance.play(Sfx.click);
      _ingest(List.of(game.freeEvents));
      notifyListeners();
    }
    return ok;
  }

  /// Ouvre la prochaine loot box (ne consomme pas de tour).
  BoxResult? openBox() {
    final r = game.openBox();
    if (r != null) {
      for (final it in r.items) {
        log.add(LogLine('Loot box ${r.tier.label} : ${game.nameOf(it)}', MessageKind.good));
      }
      log.add(LogLine('Loot box ${r.tier.label} : +${r.gold} or', MessageKind.good));
      if (r.components.isNotEmpty) {
        final parts = [for (final e in r.components.entries) '${e.value} ${e.key.label.toLowerCase()}'];
        log.add(LogLine('Bric-à-brac : ${parts.join(', ')}', MessageKind.good));
      }
      notifyListeners();
    }
    return r;
  }

  // --------------------------------------------------------------- coulisses

  AnswerResult? answer(int index) {
    final r = game.answer(index);
    if (r != null) {
      final crowd = switch (r.crowd) {
        Crowd.applause => Sfx.applause,
        Crowd.laughs => Sfx.laugh,
        Crowd.boos => Sfx.boo,
        Crowd.gasps => Sfx.door,
        Crowd.silence => null,
      };
      if (crowd != null) GameAudio.instance.play(crowd);
      log.add(LogLine('Interview : « ${r.answerText} » — ${r.crowd.label}', MessageKind.maestro));
      notifyListeners();
    }
    return r;
  }

  bool buy(int index) {
    final offer = game.backstage?.shop[index];
    final ok = game.buy(index);
    if (ok && offer != null) log.add(LogLine('Achat : ${game.nameOf(offer.item)} (-${offer.price} or)', MessageKind.good));
    notifyListeners();
    return ok;
  }

  bool heal() {
    final ok = game.healAtInfirmary();
    if (ok) log.add(const LogLine("Infirmerie : PV au maximum.", MessageKind.good));
    notifyListeners();
    return ok;
  }

  bool pickTalent(int index) {
    final t = game.backstage?.talents[index];
    final ok = game.pickTalent(index);
    if (ok && t != null) log.add(LogLine('Talent acquis : ${t.name}', MessageKind.good));
    notifyListeners();
    return ok;
  }

  /// Choix devant un lieu interactif.
  FeatureResult chooseFeature(int index) {
    final r = game.chooseFeature(index);
    if (r.text.isNotEmpty) log.add(LogLine(r.text, MessageKind.info));
    _ingest(r.events);
    _ensureTicking();
    notifyListeners();
    return r;
  }

  /// Retour en scène : étage suivant.
  void leaveBackstage() {
    final events = game.leaveBackstage();
    if (events.isEmpty) return;
    _snapshotPositions();
    turnEvents = events;
    _snapCamera = true;
    _ingest(events);
    _ensureTicking();
    notifyListeners();
  }

  /// Outil de développement : téléporte sur l'escalier.
  void debugToStairs() {
    game.debugToStairs();
    _snapshotPositions();
    _snapCamera = true;
    notifyListeners();
  }

  /// Outil de développement : ajoute une loot box.
  void debugGrantBox(BoxTier tier) {
    game.debugGrantBox(tier);
    notifyListeners();
  }

  /// Succès débloqués récemment, affichés en bandeau quelques tours.
  final achievementToasts = <(String, int)>[];

  /// Identifiants des deux succès les plus récents (pour ne pas masquer la carte).
  List<String> get visibleToasts {
    final recent = [for (final t in achievementToasts) if (game.turn - t.$2 < 5) t.$1];
    return recent.length > 2 ? recent.sublist(recent.length - 2) : recent;
  }

  /// Tap sur une case : attaque/pas si adjacente, sinon déplacement automatique.
  void tapTile(Pos target) {
    if (game.gameOver) return;
    // Visée : toucher une cible valide tire / lance, toucher ailleurs annule.
    final t = targeting;
    if (t != null) {
      final m = game.monsterAt(target);
      final prop = m == null && !t.isSpell ? game.propAt(target) : null;
      final ok = m != null && canTargetAfterReset(m, t);
      final propOk = prop != null && canTargetProp(prop);
      targeting = null;
      final id = ok ? m.id : (propOk ? prop.id : null);
      if (id != null) {
        _perform(t.isSpell
            ? CastAction(t.spellId!, id)
            : (t.isThrow ? ThrowAction(t.itemId!, id) : ShootAction(id)));
      } else {
        notifyListeners();
      }
      return;
    }
    final p = game.player.pos;
    if (target == p) {
      game.onStairs ? descend() : wait();
      return;
    }
    if (target.isAdjacent4(p)) {
      move(Dir.fromDelta(target - p)!);
      return;
    }
    if (!game.explored.contains(target) || !game.level.walkable(target)) return;
    final path = findPath(
      game.level.tiles,
      p,
      target,
      (q) =>
          game.level.walkable(q) &&
          game.explored.contains(q) &&
          game.monsterAt(q) == null &&
          game.chestAt(q) == null &&
          game.featureAt(q) == null &&
          game.propAt(q) == null &&
          !(game.trapAt(q)?.revealed ?? false),
      // On peut viser un coffre (ou un « coffre ») : le dernier pas le frappe.
      allowBlockedGoal: true,
    );
    if (path == null || path.isEmpty) return;
    _autoPath = path;
    _autoKnownMonsters = _visibleMonsterIds();
    _stepAuto();
  }

  bool canTargetAfterReset(Actor m, Targeting t) {
    final range = t.isThrow || t.isSpell ? t.range : game.shootRange;
    return m.alive && !m.disguised && game.visible.contains(m.pos) && m.pos.chebyshev(game.player.pos) <= range;
  }

  void _stepAuto() {
    if (_autoPath.isEmpty || game.gameOver) return;
    final next = _autoPath.removeAt(0);
    final dir = Dir.fromDelta(next - game.player.pos);
    final blocker = game.monsterAt(next);
    if (dir == null || (blocker != null && !blocker.disguised)) {
      _autoPath = [];
      return;
    }
    _perform(MoveAction(dir));
    // Un nouveau monstre en vue, un coup reçu ou un choix à faire interrompt la marche.
    final hurt = turnEvents.any((e) =>
        (e is AttackEvent && e.targetId == game.player.id) || e is TrapEvent || e is EvolutionEvent || e is WakeEvent);
    if (hurt || !_autoKnownMonsters.containsAll(_visibleMonsterIds())) _autoPath = [];
  }

  Set<int> _visibleMonsterIds() =>
      {for (final m in game.monsters) if (game.visible.contains(m.pos) && !m.disguised) m.id};

  void _perform(PlayerAction action) {
    if (game.gameOver) return;
    _snapshotPositions();
    final events = game.act(action);
    if (events.isEmpty) {
      _autoPath = [];
      return;
    }
    turnEvents = events;
    _snapCamera = events.any((e) => e is FloorEvent);
    if (_snapCamera) _snapshotPositions();
    _turnStartMs = nowMs;
    _ingest(events);
    _ensureTicking();
    notifyListeners();
  }

  void _snapshotPositions() {
    prevPos = {game.player.id: game.player.pos, for (final m in game.monsters) m.id: m.pos};
  }

  // --------------------------------------------------------------- événements → effets

  void _ingest(List<GameEvent> events) {
    _sounds(events);
    _effects(events);
    for (final e in events) {
      switch (e) {
        case AttackEvent():
          final x = e.to.x.toDouble(), y = e.to.y.toDouble();
          final onPlayer = e.targetId == game.player.id;
          if (e.miss) {
            floaters.add(Floater('raté', x, y, const Color(0xFFB0B0C0), nowMs));
          } else {
            floaters.add(Floater(
              e.crit ? '-${e.damage}!' : '-${e.damage}',
              x,
              y,
              onPlayer ? const Color(0xFFFF5050) : (e.crit ? const Color(0xFFFFA030) : const Color(0xFFFFFFFF)),
              nowMs,
              big: e.crit,
            ));
            if (onPlayer) {
              _shakeStartMs = nowMs;
              _buzz(HapticFeedback.lightImpact);
            }
          }
        case HealEvent():
          floaters.add(Floater('+${e.amount}', e.pos.x.toDouble(), e.pos.y.toDouble(), const Color(0xFF60FF80), nowMs));
        case PickupEvent():
          floaters.add(Floater(e.label, e.pos.x.toDouble(), e.pos.y.toDouble(), const Color(0xFFFFD84D), nowMs));
        case DeathEvent(isPlayer: final dead):
          _buzz(dead ? HapticFeedback.heavyImpact : HapticFeedback.selectionClick);
        case FloorEvent():
          _fadeStartMs = nowMs;
        case MasteryUpEvent(:final level, :final label):
          final p = game.player.pos;
          floaters.add(Floater('${label.toUpperCase()} $level', p.x.toDouble(), p.y.toDouble() - 0.8,
              const Color(0xFF9AD8FF), nowMs));
        case LevelUpEvent():
          _levelUpMs = nowMs;
          _buzz(HapticFeedback.mediumImpact);
          final p = game.player.pos;
          floaters.add(Floater('NIVEAU ${e.level}!', p.x.toDouble(), p.y.toDouble() - 0.5, const Color(0xFFFFD84D), nowMs,
              big: true));
        case MessageEvent():
          if (e.kind == MessageKind.maestro) {
            maestro = e.text;
            _maestroSinceTurn = game.turn;
          }
          log.add(LogLine(e.text, e.kind));
          if (log.length > 60) log.removeAt(0);
        case AchievementEvent():
          achievementToasts.add((e.id, game.turn));
          if (achievementToasts.length > 6) achievementToasts.removeAt(0);
        case BoxGainedEvent():
          final p = game.player.pos;
          floaters.add(Floater('+ LOOT BOX', p.x.toDouble(), p.y.toDouble() - 0.6,
              Color(BoxTier.values[e.tierIndex].color), nowMs));
        case SponsorGiftEvent():
          final p = game.player.pos;
          floaters.add(Floater('COLIS !', p.x.toDouble(), p.y.toDouble() - 0.9,
              Color(game.show.sponsors[e.sponsorIndex].def.color), nowMs,
              big: true));
        case DemolitionEvent():
          _buzz(HapticFeedback.mediumImpact);
          final p = game.player.pos;
          floaters.add(Floater('-${e.damage}', p.x.toDouble(), p.y.toDouble(), const Color(0xFFFF5050), nowMs));
          _shakeStartMs = nowMs;
        case TwistEvent():
          _shakeStartMs = nowMs;
        case StatusEvent():
          final s = Status.values[e.statusIndex];
          floaters.add(Floater(s.short, e.pos.x.toDouble(), e.pos.y.toDouble() - 0.5, Color(s.color), nowMs));
        case StatusDamageEvent():
          floaters.add(Floater('-${e.damage}', e.pos.x.toDouble(), e.pos.y.toDouble(),
              Color(Status.values[e.statusIndex].color), nowMs));
        case BossEvent():
          _shakeStartMs = nowMs;
          _buzz(HapticFeedback.heavyImpact);
        case VictoryEvent():
          final p = game.player.pos;
          floaters.add(Floater('VICTOIRE !', p.x.toDouble(), p.y.toDouble() - 0.8, const Color(0xFFFFD84D), nowMs,
              big: true));
        case TrapEvent():
          final k = TrapKind.values[e.kindIndex];
          floaters.add(Floater(e.triggered ? 'PIEGE !' : '?!', e.pos.x.toDouble(), e.pos.y.toDouble() - 0.4,
              Color(k.color), nowMs, big: e.triggered));
          if (e.triggered) {
            _shakeStartMs = nowMs;
            _buzz(HapticFeedback.mediumImpact);
          }
        case KamikazeEvent(:final exploded):
          floaters.add(Floater(exploded ? 'BOUM !' : '!!', e.pos.x.toDouble(), e.pos.y.toDouble() - 0.4,
              const Color(0xFFFF5030), nowMs, big: true));
          if (exploded) {
            _shakeStartMs = nowMs;
            _buzz(HapticFeedback.heavyImpact);
          }
        case SkillEvent():
          final p = game.player.pos;
          floaters.add(Floater(game.skill.name.toUpperCase(), p.x.toDouble(), p.y.toDouble() - 0.7,
              const Color(0xFF5EC8FF), nowMs, big: true));
        case RevealEvent():
          floaters.add(Floater('!!!', e.pos.x.toDouble(), e.pos.y.toDouble() - 0.4, const Color(0xFFFF5050), nowMs,
              big: true));
        case WeaknessEvent(:final weak):
          floaters.add(Floater(weak ? 'FAIBLE !' : 'RESISTE', e.pos.x.toDouble(), e.pos.y.toDouble() - 0.7,
              weak ? const Color(0xFFFFB020) : const Color(0xFF9AA0B0), nowMs,
              big: weak));
        case StyleEvent(:final label, :final pos):
          floaters.add(Floater(label, pos.x.toDouble(), pos.y.toDouble() - 0.8, const Color(0xFF7FE0FF), nowMs,
              big: true));
        case ChallengeEvent(:final state):
          final p = game.player.pos;
          final (String t, Color col) = switch (state) {
            ChallengeState.started => ('DEFI !', const Color(0xFFFFD84D)),
            ChallengeState.won => ('DEFI REUSSI !', const Color(0xFF8BE58B)),
            ChallengeState.lost => ('DEFI RATE', const Color(0xFF9AA0B0)),
          };
          floaters.add(Floater(t, p.x.toDouble(), p.y.toDouble() - 1.1, col, nowMs, big: true));
          if (state == ChallengeState.won) _buzz(HapticFeedback.mediumImpact);
        case ZoneEvent():
          _shakeStartMs = nowMs;
          _buzz(HapticFeedback.mediumImpact);
        case ComboEvent(:final count):
          final p = game.player.pos;
          floaters.add(Floater('COMBO x$count', p.x.toDouble(), p.y.toDouble() - 0.9,
              count >= 5 ? const Color(0xFFFF60D0) : const Color(0xFFFFE070), nowMs,
              big: count >= 5));
        case WakeEvent():
          floaters.add(Floater('!', e.pos.x.toDouble(), e.pos.y.toDouble() - 0.5, const Color(0xFFFF9040), nowMs,
              big: true));
        case EvolvedEvent():
          _levelUpMs = nowMs;
          final p = game.player.pos;
          floaters.add(Floater('EVOLUTION !', p.x.toDouble(), p.y.toDouble() - 0.8, const Color(0xFFC77DFF), nowMs,
              big: true));
        case EvolutionEvent():
          _autoPath = [];
        default:
          break;
      }
    }
  }

  // --------------------------------------------------------------- particules

  void _effects(List<GameEvent> events) {
    final now = nowMs;
    final me = game.player.pos;
    final px = me.x.toDouble(), py = me.y.toDouble();
    for (final e in events) {
      switch (e) {
        case AttackEvent(:final to, :final miss, :final crit, :final targetId):
          if (miss) break;
          if (targetId == game.player.id) {
            fx.hurt(to.x.toDouble(), to.y.toDouble(), now);
          } else {
            fx.hit(to.x.toDouble(), to.y.toDouble(), now, crit: crit);
          }
        case DeathEvent(:final pos, :final isPlayer):
          fx.death(pos.x.toDouble(), pos.y.toDouble(), now, isPlayer ? const Color(0xFFE02020) : const Color(0xFFB07050));
        case PickupEvent(:final pos, :final label):
          if (label.startsWith('-')) break;
          if (label.contains('or')) {
            fx.coins(pos.x.toDouble(), pos.y.toDouble(), now);
          } else {
            fx.sparkle(pos.x.toDouble(), pos.y.toDouble(), now);
          }
        case HealEvent(:final pos):
          fx.heal(pos.x.toDouble(), pos.y.toDouble(), now);
        case LevelUpEvent():
          fx.levelUp(px, py, now);
        case MasteryUpEvent():
          fx.sparkle(px, py, now);
        case BoxGainedEvent() || AchievementEvent() || SponsorGiftEvent():
          fx.confetti(px, py, now);
        case BossEvent(:final defeated):
          if (defeated) fx.confetti(px, py, now);
        case VictoryEvent():
          for (var i = 0; i < 3; i++) {
            fx.confetti(px + i - 1, py, now);
          }
        case KamikazeEvent(:final pos, :final exploded):
          if (exploded) fx.explosion(pos.x.toDouble(), pos.y.toDouble(), now);
        case TrapEvent(:final pos, :final triggered):
          if (triggered) fx.dust(pos.x.toDouble(), pos.y.toDouble(), now);
        case DemolitionEvent():
          fx.dust(px, py - 0.5, now);
        case StatusDamageEvent(:final pos, :final statusIndex):
          final c = Color(Status.values[statusIndex].color);
          fx.burst(pos.x.toDouble(), pos.y.toDouble(), now, colors: [c], n: 5, speed: 1.2, life: 450, upward: 1);
        case PropBreakEvent(:final pos):
          fx.dust(pos.x.toDouble(), pos.y.toDouble(), now);
        case SpellEvent(:final to, :final color):
          fx.burst(to.x.toDouble(), to.y.toDouble(), now, colors: [Color(color), const Color(0xFFFFFFFF)], n: 10,
              speed: 2.2, life: 520, upward: 0.5);
        case EvolvedEvent():
          fx.levelUp(px, py, now);
          fx.confetti(px, py, now);
        case WeaknessEvent(:final pos, :final weak):
          if (weak) fx.sparkle(pos.x.toDouble(), pos.y.toDouble(), now);
        case ZoneEvent(:final cells, :final color):
          for (final q in cells) {
            fx.burst(q.x.toDouble(), q.y.toDouble(), now,
                colors: [Color(color), const Color(0xFFFFFFFF)], n: 3, speed: 1.4, life: 420, upward: 0.8);
          }
        case ChallengeEvent(:final state):
          if (state == ChallengeState.won) fx.confetti(px, py, now);
        default:
          break;
      }
    }
  }

  // --------------------------------------------------------------- sons

  /// Un son par type d'événement et par tour (évite la cacophonie).
  void _sounds(List<GameEvent> events) {
    final played = <Sfx>{};
    void p(Sfx s) {
      if (played.add(s)) GameAudio.instance.play(s);
    }

    for (final e in events) {
      switch (e) {
        case AttackEvent(:final attackerId, :final targetId, :final miss, :final crit):
          if (miss) break;
          if (targetId == game.player.id) {
            p(Sfx.hurt);
          } else if (attackerId == game.player.id) {
            p(crit ? Sfx.crit : Sfx.hit);
          }
        case DeathEvent(:final isPlayer):
          p(isPlayer ? Sfx.death : Sfx.kill);
        case PickupEvent(:final label):
          if (!label.startsWith('-')) p(label.contains('or') ? Sfx.coin : Sfx.pickup);
        case ItemUsedEvent():
          p(Sfx.potion);
        case LevelUpEvent():
          p(Sfx.levelup);
        case MasteryUpEvent():
          p(Sfx.pickup);
        case AchievementEvent():
          p(Sfx.achievement);
        case BoxGainedEvent() || SponsorGiftEvent():
          p(Sfx.boxGained);
        case BossEvent(:final defeated):
          p(defeated ? Sfx.applause : Sfx.boss);
        case VictoryEvent():
          p(Sfx.victory);
        case TrapEvent(:final triggered):
          p(triggered ? Sfx.trap : Sfx.click);
        case FloorEvent():
          if (game.floor > 1) p(Sfx.stairs);
        case RevealEvent() || FeatureEvent():
          p(Sfx.door);
        case DemolitionEvent() || StatusDamageEvent():
          p(Sfx.hurt);
        case TwistEvent():
          p(Sfx.boss);
        case KamikazeEvent(:final exploded):
          p(exploded ? Sfx.trap : Sfx.door);
        case SkillEvent() || SpellEvent():
          p(Sfx.crit);
        case PropBreakEvent():
          p(Sfx.hit);
        case EvolvedEvent():
          p(Sfx.levelup);
        case ComboEvent(:final count):
          if (count >= 5) p(Sfx.applause);
        case ChallengeEvent(:final state):
          p(switch (state) {
            ChallengeState.started => Sfx.boss,
            ChallengeState.won => Sfx.applause,
            ChallengeState.lost => Sfx.click,
          });
        case ZoneEvent():
          p(Sfx.trap);
        case StyleEvent():
          p(Sfx.crit);
        default:
          break;
      }
    }
  }

  // --------------------------------------------------------------- horloge

  void _ensureTicking() {
    if (!_ticker.isActive) _ticker.start();
  }

  Duration _base = Duration.zero;

  void _onTick(Duration elapsed) {
    nowMs = (_base + elapsed).inMilliseconds;
    floaters.removeWhere((f) => nowMs - f.bornMs > floaterMs);
    fx.prune(nowMs);
    final turnDone = turnT >= 1;
    if (turnDone && _autoPath.isNotEmpty) {
      _stepAuto();
    }
    notifyListeners();
    if (turnDone &&
        floaters.isEmpty &&
        fx.isEmpty &&
        shake == 0 &&
        _autoPath.isEmpty &&
        floorFade == 0 &&
        levelUpGlow == 0) {
      _base += elapsed;
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }
}

/// Courbe utilisée pour les glissements de case à case.
double easeMove(double t) => Curves.easeOut.transform(t);
