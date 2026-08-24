import '../../../core/domain/attack_roll.dart';
import '../../../core/domain/item.dart';
import '../../combat_pvp/domain/battle.dart';

class Enemy {
  const Enemy({
    required this.id,
    required this.name,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.speed,
    required this.xpReward,
    required this.goldReward,
    this.itemLevel = 100,
    this.critRating = 0,
    this.isBoss = false,
    this.imageUrl,
  });

  final String id;
  final String name;
  final int hp;
  final int attack;
  final int defense;
  final int speed;
  final int xpReward;
  final int goldReward;

  /// Enemies carry an item level too, so the player's armor is measured
  /// against something meaningful. Without it every enemy would be treated as
  /// tier 1 and player defense would trivialise the game.
  final int itemLevel;

  final int critRating;
  final bool isBoss;
  final String? imageUrl;

  /// Enemies scale with the floor they appear on so one definition can be
  /// reused across a dungeon's depth.
  ///
  /// The multiplier is deliberately gentle: damage mitigation is already
  /// non-linear, so steep per-floor scaling compounds into unwinnable bosses
  /// (see test/balance_test.dart).
  Enemy scaledTo(int floor) {
    final m = 1 + (floor - 1) * 0.18;
    return Enemy(
      id: id,
      name: name,
      hp: (hp * m).round(),
      attack: (attack * m).round(),
      defense: (defense * m).round(),
      speed: speed,
      xpReward: (xpReward * m).round(),
      goldReward: (goldReward * m).round(),
      // Item level rises with depth as well, so deeper floors hit through
      // armor rather than only having bigger numbers.
      itemLevel: (itemLevel * m).round(),
      critRating: critRating,
      isBoss: isBoss,
      imageUrl: imageUrl,
    );
  }

  /// Enemies are built as [Combatant]s in several places; keeping the
  /// conversion here stops one caller forgetting to pass item level.
  Combatant toCombatant() => Combatant(
        name: name,
        maxHp: hp,
        attack: attack,
        defense: defense,
        speed: speed,
        critRating: critRating,
        itemLevel: itemLevel,
        imageUrl: imageUrl,
      );
}

class Dungeon {
  const Dungeon({
    required this.id,
    required this.name,
    required this.description,
    required this.minLevel,
    required this.energyCost,
    required this.floors,
    required this.lootTier,
    required this.enemyIds,
    required this.bossId,
    this.guaranteedLoot = const [],
    this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final int minLevel;
  final int energyCost;
  final int floors;

  /// Centre of the procedural loot roll for this dungeon. Actual drops land
  /// around it, so a run can yield a pleasant surprise or a dud.
  final int lootTier;

  final List<String> enemyIds;
  final String bossId;

  /// Hand-authored drops layered on top of the generated loot — uniques and
  /// consumables that should always be obtainable here.
  final List<LootDrop> guaranteedLoot;

  final String? imageUrl;

  bool isUnlockedFor(int playerLevel) => playerLevel >= minLevel;
}

/// Outcome of a completed dungeon attempt.
/// What kind of line this is, so the replay can style and pace it without
/// sniffing the text. The screen used to test `line.contains('finds the gap')`
/// to colour crits, which broke the moment the wording changed.
enum DungeonLogKind { floorHeader, strike, loot, result }

/// One line of a dungeon replay.
class DungeonLogLine {
  const DungeonLogLine.floorHeader(
    this.text, {
    this.enemy,
    this.playerHpAtStart,
  })  : kind = DungeonLogKind.floorHeader,
        event = null;

  const DungeonLogLine.loot(this.text)
      : kind = DungeonLogKind.loot,
        enemy = null,
        playerHpAtStart = null,
        event = null;

  const DungeonLogLine.result(this.text)
      : kind = DungeonLogKind.result,
        enemy = null,
        playerHpAtStart = null,
        event = null;

  DungeonLogLine.strike(BattleEvent this.event)
      : kind = DungeonLogKind.strike,
        enemy = null,
        playerHpAtStart = null,
        text = event.message;

  final DungeonLogKind kind;
  final String text;

  /// Present on strikes, carrying the attack die the engine rolled.
  final BattleEvent? event;

  /// Present on floor headers. The health bars need to know who they are
  /// drawing and out of how much before the first blow lands, which no strike
  /// event can tell them.
  final Combatant? enemy;

  /// Player HP entering the floor, including the between-floor breather.
  final int? playerHpAtStart;

  AttackRoll? get roll => event?.roll;
}

class DungeonResult {
  const DungeonResult({
    required this.dungeonId,
    required this.victory,
    required this.floorsCleared,
    required this.xpGained,
    required this.goldGained,
    required this.loot,
    required this.log,
  });

  final String dungeonId;
  final bool victory;
  final int floorsCleared;
  final int xpGained;
  final int goldGained;
  final List<Item> loot;
  final List<DungeonLogLine> log;
}
