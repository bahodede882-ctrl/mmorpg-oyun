import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/features/profession/data/gathering_content.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/core/domain/loot_roller.dart';
import 'package:mmo/core/domain/player.dart';
import 'package:mmo/features/activities/domain/activity.dart';
import 'package:mmo/features/dungeon/domain/dungeon_runner.dart';

void main() {
  group('game content integrity', () {
    test('every dungeon references enemies and a boss that exist', () {
      for (final dungeon in GameContent.dungeons) {
        expect(dungeon.enemyIds, isNotEmpty, reason: '${dungeon.id} has no enemies');

        for (final enemyId in dungeon.enemyIds) {
          expect(
            GameContent.enemyById(enemyId),
            isNotNull,
            reason: '${dungeon.id} references missing enemy $enemyId',
          );
        }

        expect(
          GameContent.enemyById(dungeon.bossId),
          isNotNull,
          reason: '${dungeon.id} references missing boss ${dungeon.bossId}',
        );
      }
    });

    test('every loot table references items that exist', () {
      for (final dungeon in GameContent.dungeons) {
        for (final drop in dungeon.guaranteedLoot) {
          expect(
            GameContent.itemById(drop.itemId),
            isNotNull,
            reason: '${dungeon.id} drops missing item ${drop.itemId}',
          );
        }
      }

      for (final entry in GatheringContent.tables.entries) {
        for (final material in entry.value) {
          expect(
            GameContent.itemById(material.itemId),
            isNotNull,
            reason: '${entry.key.name} yields missing item ${material.itemId}',
          );
        }
      }
    });

    test('drop chances are valid probabilities', () {
      final tables = [
        ...GameContent.dungeons.expand((d) => d.guaranteedLoot),
      ];

      for (final drop in tables) {
        expect(drop.chance, inInclusiveRange(0.0, 1.0));
        expect(drop.maxQuantity, greaterThan(0));
      }
    });

    test('dungeons are ordered by ascending difficulty', () {
      for (var i = 1; i < GameContent.dungeons.length; i++) {
        expect(
          GameContent.dungeons[i].minLevel,
          greaterThanOrEqualTo(GameContent.dungeons[i - 1].minLevel),
        );
      }
    });

    test('item ids match their map keys', () {
      GameContent.items.forEach((key, item) => expect(item.id, key));
    });
  });

  group('dungeon runner', () {
    final player = Player.newCharacter(id: 'p1', username: 'Hero');

    test('an overpowered player clears the first dungeon', () {
      final result = const DungeonRunner().run(
        dungeon: GameContent.dungeons.first,
        player: player,
        equippedAttack: 500,
        equippedDefense: 500,
        equippedSpeed: 100,
        equippedMaxHp: 5000,
        random: Random(1),
      );

      expect(result.victory, isTrue);
      expect(result.floorsCleared, GameContent.dungeons.first.floors);
      expect(result.xpGained, greaterThan(0));
      expect(result.log, isNotEmpty);
    });

    test('a hopeless player loses and gets only partial credit', () {
      final result = const DungeonRunner().run(
        dungeon: GameContent.dungeons.last,
        player: player,
        equippedAttack: 1,
        equippedDefense: 0,
        equippedSpeed: 1,
        equippedMaxHp: 10,
        random: Random(2),
      );

      expect(result.victory, isFalse);
      expect(result.loot, isEmpty, reason: 'no loot for a failed run');
      expect(result.floorsCleared, lessThan(GameContent.dungeons.last.floors));
    });

    test('rewards are never negative', () {
      for (var seed = 0; seed < 20; seed++) {
        final result = const DungeonRunner().run(
          dungeon: GameContent.dungeons[seed % GameContent.dungeons.length],
          player: player,
          equippedAttack: 30,
          equippedDefense: 15,
          equippedSpeed: 10,
          equippedMaxHp: 200,
          random: Random(seed),
        );

        expect(result.xpGained, greaterThanOrEqualTo(0));
        expect(result.goldGained, greaterThanOrEqualTo(0));
        expect(result.floorsCleared, greaterThanOrEqualTo(0));
      }
    });
  });

  group('activity sessions', () {
    final start = DateTime.utc(2026, 1, 1, 12);

    test('a fresh session is not immediately claimable', () {
      final session = ActivitySession(
        id: 's1',
        type: ActivityType.fishing,
        startedAt: start,
        endsAt: start.add(ActivityType.fishing.duration),
      );

      expect(session.isReady(start), isFalse);
      expect(session.progress(start), 0);
    });

    test('a session completes exactly at its end time', () {
      final session = ActivitySession(
        id: 's1',
        type: ActivityType.farming,
        startedAt: start,
        endsAt: start.add(const Duration(minutes: 30)),
      );

      expect(session.isReady(start.add(const Duration(minutes: 29))), isFalse);
      expect(session.isReady(start.add(const Duration(minutes: 30))), isTrue);
      expect(session.progress(start.add(const Duration(minutes: 15))), closeTo(0.5, 0.01));
    });

    test('progress is clamped and remaining never goes negative', () {
      final session = ActivitySession(
        id: 's1',
        type: ActivityType.hunting,
        startedAt: start,
        endsAt: start.add(const Duration(minutes: 20)),
      );

      final later = start.add(const Duration(days: 3));
      expect(session.progress(later), 1.0);
      expect(session.remaining(later), Duration.zero);
    });
  });

  group('loot roller', () {
    test('a zero-chance table yields nothing', () {
      final loot = const LootRoller().roll(
        [const LootDrop(itemId: 'river_trout', chance: 0)],
        Random(1),
      );
      expect(loot, isEmpty);
    });

    test('a guaranteed drop always yields at least one item', () {
      for (var seed = 0; seed < 20; seed++) {
        final loot = const LootRoller().roll(
          [const LootDrop(itemId: 'river_trout', chance: 1)],
          Random(seed),
        );
        expect(loot, isNotEmpty);
      }
    });

    test('unknown item ids are skipped rather than crashing', () {
      final loot = const LootRoller().roll(
        [const LootDrop(itemId: 'does_not_exist', chance: 1)],
        Random(1),
      );
      expect(loot, isEmpty);
    });
  });
}
