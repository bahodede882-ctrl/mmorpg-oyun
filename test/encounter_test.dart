import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/domain/player.dart';
import 'package:mmo/features/world/data/world_content.dart';
import 'package:mmo/features/world/domain/encounter.dart';
import 'package:mmo/features/world/domain/encounter_roller.dart';
import 'package:mmo/features/world/domain/zone.dart';

void main() {
  const roller = EncounterRoller();
  final zone = WorldContent.zones.first;

  Player playerAt(int level) =>
      Player.newCharacter(id: 'p', username: 'Walker').copyWith(level: level);

  List<Encounter> walk({
    required Zone zone,
    required int level,
    int rolls = 500,
  }) {
    final player = playerAt(level);
    return [
      for (var seed = 0; seed < rolls; seed++)
        roller.roll(zone: zone, player: player, random: Random(seed)),
    ];
  }

  group('world content integrity', () {
    test('every zone references enemies that exist', () {
      for (final z in WorldContent.zones) {
        expect(z.enemyIds, isNotEmpty);
        for (final id in z.enemyIds) {
          expect(GameContent.enemyById(id), isNotNull,
              reason: '${z.id} references missing enemy $id');
        }
      }
    });

    test('every resource node maps to a real item', () {
      WorldContent.resourceNodes.forEach((id, node) {
        expect(GameContent.itemById(id), isNotNull,
            reason: 'resource node $id has no item');
        expect(node.levelRequired, greaterThanOrEqualTo(1));
      });
    });

    test('every zone has ambience lines and a sane danger rating', () {
      for (final z in WorldContent.zones) {
        expect(z.ambience, isNotEmpty);
        // A modifier past -9 would push every non-natural roll into the
        // ambush band and make the zone unplayable rather than dangerous.
        expect(z.travelModifier, inInclusiveRange(-9, 9));
      }
    });

    test('deeper zones are more dangerous and pay better', () {
      for (var i = 1; i < WorldContent.zones.length; i++) {
        final prev = WorldContent.zones[i - 1];
        final zone = WorldContent.zones[i];
        // The trade is the design: worse odds, better loot tier. A zone that
        // is both safer and richer than the one before it is strictly
        // dominant and makes the earlier one dead content.
        expect(zone.travelModifier, lessThanOrEqualTo(prev.travelModifier));
        expect(zone.lootTier, greaterThanOrEqualTo(prev.lootTier));
      }
    });

    test('zones are ordered by ascending level requirement', () {
      for (var i = 1; i < WorldContent.zones.length; i++) {
        expect(WorldContent.zones[i].minLevel,
            greaterThanOrEqualTo(WorldContent.zones[i - 1].minLevel));
      }
    });
  });

  group('no hollow rewards', () {
    test('an encounter that promises nothing delivers nothing, and vice versa',
        () {
      for (final z in WorldContent.zones) {
        for (final encounter in walk(zone: z, level: 25, rolls: 300)) {
          final summary = encounter.rewardSummary;

          if (encounter.hasReward) {
            expect(summary, isNotNull,
                reason: '${encounter.kind} paid out but showed no summary');
          } else {
            expect(summary, isNull,
                reason: '${encounter.kind} showed a summary with no payout');
          }
        }
      }
    });

    test('scenery never carries a reward', () {
      final ambient = walk(zone: zone, level: 20)
          .where((e) => e.kind == EncounterKind.ambience);

      expect(ambient, isNotEmpty);
      for (final e in ambient) {
        expect(e.hasReward, isFalse);
        expect(e.rewardSummary, isNull);
      }
    });

    test('travellers always actually hand something over', () {
      final npcs = walk(zone: zone, level: 20)
          .where((e) => e.kind == EncounterKind.npc);

      expect(npcs, isNotEmpty);
      for (final e in npcs) {
        expect(e.hasReward, isTrue,
            reason: 'an NPC encounter that gives nothing is the exact '
                'failure this design set out to avoid');
      }
    });

    test('treasure always contains gold', () {
      final treasure = walk(zone: zone, level: 10)
          .where((e) => e.kind == EncounterKind.treasure);

      expect(treasure, isNotEmpty);
      for (final e in treasure) {
        expect(e.gold, greaterThan(0));
      }
    });

    test('item finds always carry an item', () {
      final finds =
          walk(zone: zone, level: 10).where((e) => e.kind == EncounterKind.item);

      expect(finds, isNotEmpty);
      for (final e in finds) {
        expect(e.items, isNotEmpty);
      }
    });
  });

  group('no dead ends', () {
    test('resource nodes are never rolled above the player level', () {
      for (final level in [1, 3, 8, 15, 30]) {
        final nodes = walk(zone: zone, level: level)
            .where((e) => e.kind == EncounterKind.resource);

        for (final node in nodes) {
          expect(
            node.resourceLevelRequired,
            lessThanOrEqualTo(level),
            reason: 'a level-$level player was shown a node requiring '
                '${node.resourceLevelRequired} — the exact wall players '
                'complain about in this genre',
          );
        }
      }
    });

    test('a level-1 player still gets harvestable nodes', () {
      final nodes = walk(zone: zone, level: 1)
          .where((e) => e.kind == EncounterKind.resource);
      expect(nodes, isNotEmpty);
    });

    test('every rolled resource node resolves to a real item', () {
      for (final e in walk(zone: zone, level: 30)
          .where((e) => e.kind == EncounterKind.resource)) {
        expect(GameContent.itemById(e.resourceItemId!), isNotNull);
      }
    });
  });

  group('encounter mix', () {
    test('a walk produces a genuine variety of encounters', () {
      final kinds = walk(zone: zone, level: 20).map((e) => e.kind).toSet();
      expect(kinds.length, greaterThanOrEqualTo(6),
          reason: 'walking should not feel repetitive, saw $kinds');
    });

    test('dangerous zones fight back more than safe ones', () {
      double enemyRate(Zone z) {
        final walked = walk(zone: z, level: 30);
        final fights = walked.where((e) => e.kind == EncounterKind.enemy).length;
        return fights / walked.length;
      }

      expect(enemyRate(WorldContent.zones.last),
          greaterThan(enemyRate(WorldContent.zones.first)));
    });

    test('enemy encounters always carry an enemy to fight', () {
      for (final e in walk(zone: zone, level: 20)
          .where((e) => e.kind == EncounterKind.enemy)) {
        expect(e.enemy, isNotNull);
      }
    });

    test('hazards cost rolls and shrines give them back', () {
      final walked = walk(zone: WorldContent.zones[2], level: 30, rolls: 600);

      final hazards = walked.where((e) => e.kind == EncounterKind.hazard);
      final shrines = walked.where((e) => e.kind == EncounterKind.shrine);

      expect(hazards, isNotEmpty);
      for (final h in hazards) {
        expect(h.rollDelta, lessThan(0));
      }
      for (final s in shrines) {
        expect(s.rollDelta, greaterThan(0));
      }
    });

    test('only fights and resource nodes require a decision', () {
      for (final e in walk(zone: zone, level: 20)) {
        final needsInput = e.kind.isInteractive;
        expect(
          needsInput,
          e.kind == EncounterKind.enemy || e.kind == EncounterKind.resource,
        );
      }
    });

    test('the same seed reproduces the same encounter', () {
      final player = playerAt(10);
      final a = roller.roll(zone: zone, player: player, random: Random(42));
      final b = roller.roll(zone: zone, player: player, random: Random(42));
      expect(a.kind, b.kind);
      expect(a.message, b.message);
      expect(a.gold, b.gold);
    });
  });
}
