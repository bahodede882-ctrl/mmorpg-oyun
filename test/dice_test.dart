import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/dice.dart';
import 'package:mmo/core/domain/loot_generator.dart';
import 'package:mmo/core/domain/loot_roller.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/core/domain/player.dart';
import 'package:mmo/features/world/data/world_content.dart';
import 'package:mmo/features/world/domain/encounter_roller.dart';
import 'package:mmo/features/world/domain/travel_table.dart';
import 'package:mmo/features/world/domain/zone.dart';

/// A die fixed to one face, so a table can be checked band by band instead of
/// inferred from thousands of samples.
class _LoadedDie implements Random {
  _LoadedDie(this.face);

  /// The face the die should show, 1..sides.
  final int face;

  @override
  int nextInt(int max) => face <= max ? face - 1 : max - 1;

  @override
  double nextDouble() => 0.5;

  @override
  bool nextBool() => false;
}

void main() {
  const dice = Dice();

  group('dice', () {
    test('a die never rolls outside its faces', () {
      final random = Random(7);
      for (var i = 0; i < 2000; i++) {
        final roll = dice.d20(random);
        expect(roll.face, inInclusiveRange(1, 20));
      }
    });

    test('every face is reachable', () {
      final random = Random(11);
      final seen = <int>{};
      for (var i = 0; i < 4000; i++) {
        seen.add(dice.d20(random).face);
      }
      expect(seen.length, 20);
    });

    test('the modifier moves the total but never the face', () {
      final roll = dice.d20(_LoadedDie(13), modifier: -3);
      expect(roll.face, 13);
      expect(roll.total, 10);
    });

    test('naturals are read off the face, so a modifier cannot fake one', () {
      // A modifier that brings the total to 20 is still not a natural 20 --
      // that is the rule the whole travel table leans on.
      final nearMiss = dice.d20(_LoadedDie(17), modifier: 3);
      expect(nearMiss.total, 20);
      expect(nearMiss.isCritical, isFalse);

      final real = dice.d20(_LoadedDie(20), modifier: -5);
      expect(real.isCritical, isTrue);

      final fumble = dice.d20(_LoadedDie(1), modifier: 8);
      expect(fumble.isFumble, isTrue);
    });

    test('the label hides the arithmetic when nothing modified it', () {
      expect(dice.d20(_LoadedDie(9)).label, 'd20 · 9');
      expect(dice.d20(_LoadedDie(9), modifier: -2).label, 'd20 · 9 (7)');
    });
  });

  group('travel table', () {
    TravelOutcome at(int face, {int modifier = 0}) =>
        TravelOutcome.forRoll(dice.d20(_LoadedDie(face), modifier: modifier));

    test('reads worst to best up the die', () {
      expect(at(1), TravelOutcome.ambushSurprised);
      expect(at(3), TravelOutcome.ambush);
      expect(at(5), TravelOutcome.hazard);
      expect(at(8), TravelOutcome.nothing);
      expect(at(12), TravelOutcome.resource);
      expect(at(15), TravelOutcome.traveller);
      expect(at(17), TravelOutcome.find);
      expect(at(19), TravelOutcome.shrine);
      expect(at(20), TravelOutcome.treasure);
    });

    test('outcomes only improve as the roll rises', () {
      var previous = TravelOutcome.forRoll(dice.d20(_LoadedDie(1))).tone;
      for (var face = 2; face <= 20; face++) {
        final tone = at(face).tone;
        expect(tone, greaterThanOrEqualTo(previous),
            reason: 'roll $face is worse than $previous');
        previous = tone;
      }
    });

    test('a natural 20 is treasure however hostile the zone', () {
      expect(at(20, modifier: -15), TravelOutcome.treasure);
    });

    test('a natural 1 is an ambush however safe the road', () {
      expect(at(1, modifier: 15), TravelOutcome.ambushSurprised);
    });

    test('a hostile zone shifts results down without changing the table', () {
      // 12 is a resource node on a safe road and a hazard three deep.
      expect(at(12), TravelOutcome.resource);
      expect(at(12, modifier: -6), TravelOutcome.hazard);
    });
  });

  group('travel rolls', () {
    test('ten dice refill in exactly two hours', () {
      expect(Player.maxRolls, 10);
      // Asserted against the designed cadence, so a local
      // --dart-define=ROLL_SECONDS never makes this pass or fail spuriously.
      expect(
        Player.maxRolls * Player.designedSecondsPerRoll,
        const Duration(hours: 2).inSeconds,
      );
    });

    test('an empty pouch reports two hours to full', () {
      final now = DateTime.utc(2026, 1, 1, 12);
      final player = Player.newCharacter(id: 'p', username: 'Test')
          .copyWith(rolls: 0, rollsUpdatedAt: now);

      expect(player.timeToFullRolls(now), const Duration(hours: 2));
      expect(player.timeToNextRoll(now), const Duration(minutes: 12));
    });

    test('the pouch fills while the app is closed, and stops at the cap', () {
      final start = DateTime.utc(2026, 1, 1, 12);
      final player = Player.newCharacter(id: 'p', username: 'Test')
          .copyWith(rolls: 0, rollsUpdatedAt: start);

      expect(player.currentRolls(start.add(const Duration(minutes: 11))), 0);
      expect(player.currentRolls(start.add(const Duration(minutes: 12))), 1);
      expect(player.currentRolls(start.add(const Duration(hours: 1))), 5);
      expect(player.currentRolls(start.add(const Duration(hours: 2))), 10);
      // Leaving for a week does not bank a week of dice.
      expect(player.currentRolls(start.add(const Duration(days: 7))), 10);
      expect(player.timeToFullRolls(start.add(const Duration(days: 7))),
          Duration.zero);
    });
  });

  group('travel outcomes pay what the roll promises', () {
    final zone = WorldContent.zones.first;
    final player = Player.newCharacter(id: 'p', username: 'Test');

    Iterable<dynamic> rollsWith(int face) sync* {
      // A loaded die fixes the d20; everything downstream still varies with
      // the same source, which is enough to exercise the payload.
      yield const EncounterRoller().roll(
        zone: zone,
        player: player,
        random: _LoadedDie(face),
      );
    }

    test('a natural 20 always pays gold', () {
      final encounter = rollsWith(20).first;
      expect(encounter.outcome, TravelOutcome.treasure);
      expect(encounter.gold, greaterThan(0));
    });

    test('a natural 1 costs a die as well as picking the fight', () {
      final encounter = rollsWith(1).first;
      expect(encounter.outcome, TravelOutcome.ambushSurprised);
      expect(encounter.enemy, isNotNull);
      expect(encounter.rollDelta, lessThan(0));
    });

    test('every encounter carries the die it came from', () {
      final random = Random(3);
      for (var i = 0; i < 200; i++) {
        final encounter = const EncounterRoller()
            .roll(zone: zone, player: player, random: random);
        expect(encounter.roll.sides, 20);
        expect(encounter.roll.face, inInclusiveRange(1, 20));
        expect(encounter.outcome, TravelOutcome.forRoll(encounter.roll));
      }
    });
  });

  group('loot dice', () {
    test('a natural 20 on the tier die always gives the two-tier jump', () {
      // Rolled at tier 3 so the result is not clamped by the catalog ceiling.
      final item = const LootGenerator()
          .rollOne(tier: 3, isBoss: false, random: _LoadedDie(20));
      expect(item, isNotNull);
      expect(item!.tier, 5);
    });

    test('a low tier die downgrades', () {
      final item = const LootGenerator()
          .rollOne(tier: 3, isBoss: false, random: _LoadedDie(2));
      expect(item!.tier, 2);
    });

    test('a drop table row hits exactly as often as it claims', () {
      const table = [LootDrop(itemId: 'river_trout', chance: 0.85)];
      const roller = LootRoller();

      // 85 succeeds, 86 does not -- the boundary a bare nextDouble() made
      // impossible to state.
      expect(roller.roll(table, _LoadedDie(85)), isNotEmpty);
      expect(roller.roll(table, _LoadedDie(86)), isEmpty);
    });

    test('misses are reported, not silently dropped', () {
      const table = [
        LootDrop(itemId: 'river_trout', chance: 0.85),
        LootDrop(itemId: 'glass_eel', chance: 0.18),
      ];

      final results = const LootRoller().rollDetailed(table, _LoadedDie(50));
      expect(results, hasLength(2));
      expect(results.first.succeeded, isTrue);
      expect(results.last.succeeded, isFalse);
      expect(results.last.roll.face, 50);
      expect(results.last.target, 18);
    });

    test('quantity is its own die', () {
      const table = [
        LootDrop(itemId: 'wheat_sheaf', chance: 1.0, maxQuantity: 4)
      ];

      // The same die drives both rolls here, so this pins the contract that
      // quantity is rolled at all rather than fixed at the maximum.
      final few = const LootRoller().roll(table, _LoadedDie(1));
      expect(few, hasLength(1));

      final many = const LootRoller().roll(table, _LoadedDie(4));
      expect(many, hasLength(4));
    });
  });

  group('zone danger is a real trade', () {
    test('a deep zone ambushes more often than a safe one', () {
      int ambushes(Zone zone) {
        final random = Random(19);
        final player = Player.newCharacter(id: 'p', username: 'Test')
            .copyWith(level: 30);
        var count = 0;
        for (var i = 0; i < 600; i++) {
          final e = const EncounterRoller()
              .roll(zone: zone, player: player, random: random);
          if (e.outcome == TravelOutcome.ambush ||
              e.outcome == TravelOutcome.ambushSurprised) {
            count++;
          }
        }
        return count;
      }

      final safe = ambushes(WorldContent.zones.first);
      final deep = ambushes(WorldContent.zones.last);
      expect(deep, greaterThan(safe));
    });
  });
}
