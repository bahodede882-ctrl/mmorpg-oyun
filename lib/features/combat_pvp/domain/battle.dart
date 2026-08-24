import '../../../core/domain/attack_roll.dart';

enum BattleSide { player, opponent }

enum BattleEventType { attack, critical, miss, defend, victory, defeat, floorCleared }

class BattleEvent {
  const BattleEvent({
    required this.type,
    required this.actor,
    required this.message,
    this.damage = 0,
    this.roll,
    this.playerHpAfter,
    this.enemyHpAfter,
  });

  final BattleEventType type;
  final BattleSide actor;
  final String message;
  final int damage;

  /// The attack die behind this event, present on strikes and absent on the
  /// bookend victory/defeat lines. Carried so the replay animates the same
  /// roll the engine resolved rather than inventing one for show.
  final AttackRoll? roll;

  /// HP on each side *after* this event, always from the same viewpoint
  /// whoever swung. The old actor/target pair meant a reader had to know
  /// which side acted before it could tell whose health it was looking at --
  /// fine inside the engine, useless to a health bar.
  final int? playerHpAfter;
  final int? enemyHpAfter;
}

/// A fighter snapshot fed into the deterministic combat resolver. Both PvE
/// enemies and PvP opponents are normalised into this shape.
class Combatant {
  const Combatant({
    required this.name,
    required this.maxHp,
    required this.attack,
    required this.defense,
    required this.speed,
    this.critRating = 0,
    this.itemLevel = 100,
    this.imageUrl,
  });

  final String name;
  final int maxHp;
  final int attack;
  final int defense;
  final int speed;

  /// Feeds the diminishing crit curve — a rating, not a percentage.
  final int critRating;

  /// Drives how much the *defender's* armor is worth against these attacks.
  /// Scaling mitigation against attacker power is what keeps a T3 fight and a
  /// T10 fight feeling similar instead of armor becoming useless or absolute.
  final int itemLevel;

  final String? imageUrl;
}

class BattleOutcome {
  const BattleOutcome({
    required this.playerWon,
    required this.events,
    required this.playerHpRemaining,
    required this.turnsTaken,
    required this.playerMaxHp,
    required this.enemyMaxHp,
  });

  final bool playerWon;
  final List<BattleEvent> events;
  final int playerHpRemaining;
  final int turnsTaken;

  /// Denominators for the health bars, so a screen never has to reach back
  /// into the combatants it fed in to draw the result.
  final int playerMaxHp;
  final int enemyMaxHp;
}

/// Result of a ranked PvP match, as reported by the authoritative server.
class PvpResult {
  const PvpResult({
    required this.matchId,
    required this.won,
    required this.ratingDelta,
    required this.newRating,
    required this.opponentName,
    required this.events,
  });

  final String matchId;
  final bool won;
  final int ratingDelta;
  final int newRating;
  final String opponentName;
  final List<BattleEvent> events;
}
