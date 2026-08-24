import 'dart:math';

import '../../../core/data/game_content.dart';
import '../../../core/domain/combat_engine.dart';
import '../../../core/domain/item.dart';
import '../../../core/domain/loot_generator.dart';
import '../../../core/domain/loot_roller.dart';
import '../../../core/domain/player.dart';
import '../../combat_pvp/domain/battle.dart';
import 'dungeon.dart';

/// Resolves a full dungeon attempt: sequential floors, a boss on the last one,
/// carrying HP between fights. Client-side by design — PvE outcomes are low
/// stakes, and the server revalidates rewards on submit.
class DungeonRunner {
  const DungeonRunner({
    this.engine = const CombatEngine(),
    this.looter = const LootRoller(),
    this.generator = const LootGenerator(),
  });

  final CombatEngine engine;
  final LootRoller looter;
  final LootGenerator generator;

  DungeonResult run({
    required Dungeon dungeon,
    required Player player,
    required int equippedAttack,
    required int equippedDefense,
    required int equippedSpeed,
    required int equippedMaxHp,
    int equippedCritRating = 0,
    int equippedItemLevel = 100,
    Random? random,
  }) {
    final rng = random ?? Random();
    final log = <DungeonLogLine>[];
    final loot = <Item>[];
    var xpGained = 0;
    var goldGained = 0;
    var floorsCleared = 0;
    var currentHp = equippedMaxHp;

    final hero = Combatant(
      name: player.username,
      maxHp: equippedMaxHp,
      attack: equippedAttack,
      defense: equippedDefense,
      speed: equippedSpeed,
      critRating: equippedCritRating,
      // Floored so a bare-handed character is still measured against tier 1
      // rather than dividing by zero-power gear.
      itemLevel: equippedItemLevel < 100 ? 100 : equippedItemLevel,
    );

    for (var floor = 1; floor <= dungeon.floors; floor++) {
      final isBossFloor = floor == dungeon.floors;
      final enemyId = isBossFloor
          ? dungeon.bossId
          : dungeon.enemyIds[rng.nextInt(dungeon.enemyIds.length)];

      final template = GameContent.enemyById(enemyId);
      if (template == null) continue;

      final enemy = template.scaledTo(floor);
      final foe = enemy.toCombatant();

      log.add(DungeonLogLine.floorHeader(
        'Floor $floor: ${enemy.name}',
        enemy: foe,
        playerHpAtStart: currentHp,
      ));

      final outcome = engine.resolve(
        player: hero,
        enemy: foe,
        random: rng,
        playerStartingHp: currentHp,
      );

      log.addAll(outcome.events.map(DungeonLogLine.strike));
      currentHp = outcome.playerHpRemaining;

      if (!outcome.playerWon) {
        // Partial credit: keep what was earned on cleared floors, including
        // anything already looted — dying should sting, not erase the run.
        return DungeonResult(
          dungeonId: dungeon.id,
          victory: false,
          floorsCleared: floorsCleared,
          xpGained: xpGained ~/ 2,
          goldGained: goldGained ~/ 2,
          loot: loot,
          log: log,
        );
      }

      floorsCleared++;
      xpGained += enemy.xpReward;
      goldGained += enemy.goldReward;

      // Every kill rolls its own drop, so loot arrives throughout the run
      // rather than as one lump at the end.
      final dropped = generator.rollDrops(
        tier: dungeon.lootTier,
        isBoss: enemy.isBoss,
        random: rng,
      );
      for (final item in dropped) {
        log.add(DungeonLogLine.loot('Found: ${item.name}.'));
      }
      loot.addAll(dropped);

      // Breather between floors so a long dungeon isn't a pure HP race.
      currentHp = min(equippedMaxHp, currentHp + (equippedMaxHp * 0.15).round());
    }

    // Hand-authored drops layer on top of everything rolled during the run.
    loot.addAll(looter.roll(dungeon.guaranteedLoot, rng));
    log.add(const DungeonLogLine.result('Dungeon cleared.'));

    return DungeonResult(
      dungeonId: dungeon.id,
      victory: true,
      floorsCleared: floorsCleared,
      xpGained: xpGained,
      goldGained: goldGained,
      loot: loot,
      log: log,
    );
  }
}
