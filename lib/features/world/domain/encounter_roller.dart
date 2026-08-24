import 'dart:math';

import '../../../core/data/game_content.dart';
import '../../../core/domain/dice.dart';
import '../../../core/domain/loot_generator.dart';
import '../../../core/domain/player.dart';
import '../data/world_content.dart';
import 'encounter.dart';
import 'travel_table.dart';
import 'zone.dart';

/// Turns one roll of the dice into an encounter.
///
/// Three rules drive the design, all aimed at failure modes players call out
/// in this genre:
///
/// 1. **The roll is in the open.** The d20 is rolled here, carried on the
///    [Encounter], and shown in the feed. Nothing is decided by a hidden
///    weight the player cannot learn.
/// 2. **No hollow rewards.** An encounter's message is generated alongside its
///    payload, so text can never promise loot the player does not receive.
/// 3. **No dead ends.** Resource nodes are only rolled from the set the player
///    can actually harvest, so they never repeatedly see a node they are too
///    low-level to use.
class EncounterRoller {
  const EncounterRoller({
    this.generator = const LootGenerator(),
    this.dice = const Dice(),
  });

  final LootGenerator generator;
  final Dice dice;

  Encounter roll({
    required Zone zone,
    required Player player,
    required Random random,
  }) {
    final die = dice.d20(random, modifier: zone.travelModifier);
    var outcome = TravelOutcome.forRoll(die);

    // A node the player cannot work is not a result, it is a dead end. Falling
    // back to a find keeps the roll worth something instead of wasting it.
    if (outcome == TravelOutcome.resource &&
        WorldContent.nodesFor(player.level).isEmpty) {
      outcome = TravelOutcome.find;
    }

    return switch (outcome) {
      TravelOutcome.ambushSurprised =>
        _enemy(zone, die, random, surprised: true),
      TravelOutcome.ambush => _enemy(zone, die, random),
      TravelOutcome.hazard => _hazard(die, random),
      TravelOutcome.nothing => _nothing(zone, die, random),
      TravelOutcome.resource => _resource(player, die, random),
      TravelOutcome.traveller => _npc(zone, die, random),
      TravelOutcome.find => _item(zone, die, random),
      TravelOutcome.shrine => _shrine(die, random),
      TravelOutcome.treasure => _treasure(zone, player, die, random),
    };
  }

  Encounter _enemy(
    Zone zone,
    DiceRoll die,
    Random random, {
    bool surprised = false,
  }) {
    final id = zone.enemyIds[random.nextInt(zone.enemyIds.length)];
    final enemy = GameContent.enemyById(id);

    if (enemy == null) return _nothing(zone, die, random);

    return Encounter(
      kind: EncounterKind.enemy,
      title: enemy.name,
      roll: die,
      outcome: surprised ? TravelOutcome.ambushSurprised : TravelOutcome.ambush,
      message: surprised
          ? '${enemy.name} is on you before you hear it. You give ground.'
          : '${enemy.name} blocks the way and does not intend to move.',
      enemy: enemy,
      // A natural 1 costs ground as well as picking the fight.
      rollDelta: surprised ? -1 : 0,
    );
  }

  Encounter _treasure(Zone zone, Player player, DiceRoll die, Random random) {
    // Scales with zone tier and player level so a purse stays worth finding.
    final base = 8 + (zone.lootTier * 12) + (player.level * 2);
    final gold = base + random.nextInt(base);

    // A natural 20 is the best result on the table and should feel like it:
    // doubled purse, and an item on top rolled on the boss curve.
    final jackpot = die.isCritical;
    final bonus = jackpot
        ? generator.rollOne(tier: zone.lootTier, isBoss: true, random: random)
        : null;

    return Encounter(
      kind: EncounterKind.treasure,
      title: 'Treasure',
      roll: die,
      outcome: TravelOutcome.treasure,
      message: jackpot
          ? 'A strongbox. Whoever buried this never came back for it.'
          : 'A purse, half-buried and definitely not being missed.',
      gold: jackpot ? gold * 2 : gold,
      xp: (2 + zone.lootTier) * (jackpot ? 3 : 1),
      items: bonus == null ? const [] : [bonus],
    );
  }

  Encounter _item(Zone zone, DiceRoll die, Random random) {
    final item = generator.rollOne(
      tier: zone.lootTier,
      isBoss: false,
      random: random,
    );

    if (item == null) return _nothing(zone, die, random);

    return Encounter(
      kind: EncounterKind.item,
      title: 'A find',
      roll: die,
      outcome: TravelOutcome.find,
      message: 'Something worth carrying, left where it fell.',
      items: [item],
      xp: 3 + zone.lootTier,
    );
  }

  Encounter _resource(Player player, DiceRoll die, Random random) {
    final available = WorldContent.nodesFor(player.level);
    final entry = available[random.nextInt(available.length)];
    final item = GameContent.itemById(entry.key);

    if (item == null) {
      return Encounter(
        kind: EncounterKind.ambience,
        title: 'Scenery',
        roll: die,
        outcome: TravelOutcome.nothing,
        message: 'Nothing here after all.',
      );
    }

    return Encounter(
      kind: EncounterKind.resource,
      title: 'Resource node',
      roll: die,
      outcome: TravelOutcome.resource,
      message: entry.value.description,
      resourceItemId: entry.key,
      resourceLevelRequired: entry.value.levelRequired,
    );
  }

  Encounter _npc(Zone zone, DiceRoll die, Random random) {
    final line =
        WorldContent.npcLines[random.nextInt(WorldContent.npcLines.length)];

    // Every traveller pays out something real — coin, knowledge, or both.
    final gold = 5 + random.nextInt(10 + zone.lootTier * 8);
    final xp = 4 + zone.lootTier * 2;

    return Encounter(
      kind: EncounterKind.npc,
      title: 'Traveller',
      roll: die,
      outcome: TravelOutcome.traveller,
      message: line,
      gold: gold,
      xp: xp,
    );
  }

  Encounter _hazard(DiceRoll die, Random random) {
    final line =
        WorldContent.hazardLines[random.nextInt(WorldContent.hazardLines.length)];

    // Costs a die rather than HP. With ten in the pouch, losing one is felt
    // immediately instead of being a cosmetic number.
    return Encounter(
      kind: EncounterKind.hazard,
      title: 'Hazard',
      roll: die,
      outcome: TravelOutcome.hazard,
      message: line,
      rollDelta: -1,
      xp: 2,
    );
  }

  Encounter _shrine(DiceRoll die, Random random) {
    final line =
        WorldContent.shrineLines[random.nextInt(WorldContent.shrineLines.length)];

    return Encounter(
      kind: EncounterKind.shrine,
      title: 'Shrine',
      roll: die,
      outcome: TravelOutcome.shrine,
      message: line,
      // Hands the die back, so 18-19 is a free roll rather than just flavour.
      rollDelta: 1 + random.nextInt(2),
      xp: 3,
    );
  }

  Encounter _nothing(Zone zone, DiceRoll die, Random random) {
    final line = zone.ambience[random.nextInt(zone.ambience.length)];
    return Encounter(
      kind: EncounterKind.ambience,
      title: 'Scenery',
      roll: die,
      outcome: TravelOutcome.nothing,
      message: line,
    );
  }
}
