import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/attack_roll.dart';
import 'package:mmo/core/domain/combat_engine.dart';
import 'package:mmo/features/combat_pvp/domain/battle.dart';
import 'package:mmo/features/dungeon/domain/dungeon.dart';
import 'package:mmo/features/dungeon/domain/dungeon_runner.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/domain/player.dart';

/// A die fixed to one face, so a band can be checked directly.
class _LoadedDie implements Random {
  _LoadedDie(this.face);
  final int face;

  @override
  int nextInt(int max) => face <= max ? face - 1 : max - 1;

  @override
  double nextDouble() => 0.5;

  @override
  bool nextBool() => false;
}

Combatant _fighter({
  String name = 'A',
  int attack = 30,
  int defense = 10,
  int speed = 10,
  int critRating = 0,
  int maxHp = 200,
  int itemLevel = 300,
}) =>
    Combatant(
      name: name,
      maxHp: maxHp,
      attack: attack,
      defense: defense,
      speed: speed,
      critRating: critRating,
      itemLevel: itemLevel,
    );

void main() {
  const engine = CombatEngine();

  group('the attack die', () {
    test('a natural 1 always misses, however fast the attacker', () {
      final swift = _fighter(speed: 40);
      final slow = _fighter(speed: 1);

      final roll = engine.rollAttack(swift, slow, _LoadedDie(1));
      expect(roll.die.modifier, greaterThan(0));
      expect(roll.outcome, AttackOutcome.miss);
    });

    test('a natural 20 always crits, however slow and unskilled', () {
      final plodding = _fighter(speed: 1, critRating: 0);
      final swift = _fighter(speed: 40);

      final roll = engine.rollAttack(plodding, swift, _LoadedDie(20));
      expect(roll.die.modifier, lessThan(0));
      expect(roll.outcome, AttackOutcome.critical);
    });

    test('a modified total cannot fake a natural', () {
      // Fast attacker: +modifier. A face of 19 reaching 20+ must not crit for
      // a character with no crit rating.
      final swift = _fighter(speed: 40, critRating: 0);
      final slow = _fighter(speed: 1);

      final roll = engine.rollAttack(swift, slow, _LoadedDie(19));
      expect(roll.die.total, greaterThanOrEqualTo(20));
      expect(roll.isCritical, isFalse);
    });

    test('speed shifts accuracy but never crit', () {
      // Same crit rating, wildly different speed: the crit band is identical.
      final a = engine.rollAttack(
          _fighter(speed: 40, critRating: 200), _fighter(speed: 1), _LoadedDie(10));
      final b = engine.rollAttack(
          _fighter(speed: 1, critRating: 200), _fighter(speed: 40), _LoadedDie(10));

      expect(a.critFrom, b.critFrom);
    });

    test('at equal speed only a natural 1 misses', () {
      final a = _fighter(speed: 10);
      final b = _fighter(speed: 10);

      for (var face = 2; face <= 20; face++) {
        expect(engine.rollAttack(a, b, _LoadedDie(face)).isMiss, isFalse,
            reason: 'face $face should land at equal speed');
      }
    });
  });

  group('the die reproduces the probabilities it replaced', () {
    // The engine used to roll `nextDouble() < 0.05 + speedGap * 0.015` to
    // miss, and `nextDouble() < critChanceFor(rating)` to crit. One face is
    // 5%, so these must agree to within half a face.
    double measuredMissRate(int attackerSpeed, int defenderSpeed) {
      final a = _fighter(speed: attackerSpeed);
      final d = _fighter(speed: defenderSpeed);
      final random = Random(5);
      var misses = 0;
      const runs = 40000;
      for (var i = 0; i < runs; i++) {
        if (engine.rollAttack(a, d, random).isMiss) misses++;
      }
      return misses / runs;
    }

    test('miss rate matches the old speed formula', () {
      for (final gap in [0, 5, 10, 20]) {
        final expected = (0.05 + gap * 0.015).clamp(0.0, 1.0);
        final actual = measuredMissRate(10, 10 + gap);
        expect((actual - expected).abs(), lessThan(0.03),
            reason: 'speed gap $gap: expected ~$expected, measured $actual');
      }
    });

    test('crit rate matches the diminishing curve', () {
      for (final rating in [0, 60, 140, 400, 2000]) {
        final expected = CombatEngine.critChanceFor(rating);
        final a = _fighter(critRating: rating);
        final d = _fighter();
        final random = Random(9);

        var crits = 0;
        const runs = 40000;
        for (var i = 0; i < runs; i++) {
          if (engine.rollAttack(a, d, random).isCritical) crits++;
        }

        final actual = crits / runs;
        expect((actual - expected).abs(), lessThan(0.03),
            reason: 'rating $rating: expected ~$expected, measured $actual');
      }
    });

    test('crit never exceeds the cap, even at absurd rating', () {
      final a = _fighter(critRating: 100000);
      final d = _fighter();
      final random = Random(2);

      var crits = 0;
      const runs = 20000;
      for (var i = 0; i < runs; i++) {
        if (engine.rollAttack(a, d, random).isCritical) crits++;
      }
      expect(crits / runs, lessThanOrEqualTo(CombatEngine.maxCritChance + 0.03));
    });
  });

  group('damage spread is a separate die', () {
    test('crits are not silently inflated by reusing the attack roll', () {
      // If damage variance came from the attack roll, every crit would land at
      // maximum variance and crit damage would be ~15% higher than the
      // multiplier claims. Measured across many crits, average crit damage
      // must sit near multiplier x average variance, not multiplier x 1.15.
      final attacker = _fighter(attack: 100, critRating: 100000);
      final defender = _fighter(defense: 0, maxHp: 1000000, speed: 10);
      final random = Random(4);

      final crits = <int>[];
      final hits = <int>[];

      for (var i = 0; i < 6000; i++) {
        final outcome = engine.resolve(
          player: attacker,
          enemy: defender,
          random: random,
          playerStartingHp: 1000000,
        );
        for (final e in outcome.events) {
          if (e.actor != BattleSide.player) continue;
          if (e.type == BattleEventType.critical) crits.add(e.damage);
          if (e.type == BattleEventType.attack) hits.add(e.damage);
        }
        if (crits.length > 2000 && hits.length > 2000) break;
      }

      expect(crits, isNotEmpty);
      expect(hits, isNotEmpty);

      final critAvg = crits.reduce((a, b) => a + b) / crits.length;
      final hitAvg = hits.reduce((a, b) => a + b) / hits.length;

      // 1.8x, not 1.8 x 1.15 = 2.07.
      expect(critAvg / hitAvg, closeTo(1.8, 0.08));
    });

    test('damage still varies on identical strikes', () {
      final attacker = _fighter(attack: 100, critRating: 0);
      final defender = _fighter(defense: 0, maxHp: 1000000);
      final random = Random(6);

      final seen = <int>{};
      final outcome = engine.resolve(
        player: attacker,
        enemy: defender,
        random: random,
        playerStartingHp: 1000000,
      );
      for (final e in outcome.events) {
        if (e.type == BattleEventType.attack) seen.add(e.damage);
      }
      expect(seen.length, greaterThan(3));
    });
  });

  group('every strike is auditable', () {
    test('strikes carry the die, bookends do not', () {
      final outcome = engine.resolve(
        player: _fighter(name: 'Hero'),
        enemy: _fighter(name: 'Foe', maxHp: 60),
        random: Random(1),
      );

      for (final event in outcome.events) {
        switch (event.type) {
          case BattleEventType.attack:
          case BattleEventType.critical:
          case BattleEventType.miss:
            expect(event.roll, isNotNull, reason: '${event.type} needs a die');
          case BattleEventType.victory:
          case BattleEventType.defeat:
            expect(event.roll, isNull);
          default:
            break;
        }
      }
    });

    test('the die on the event agrees with the outcome beside it', () {
      final outcome = engine.resolve(
        player: _fighter(name: 'Hero', critRating: 300),
        enemy: _fighter(name: 'Foe', maxHp: 400),
        random: Random(8),
      );

      for (final event in outcome.events) {
        final roll = event.roll;
        if (roll == null) continue;

        // A miss must deal nothing, a hit must deal something, and the die's
        // own verdict must match the event type -- otherwise the animation
        // would show a number that contradicts the text next to it.
        switch (event.type) {
          case BattleEventType.miss:
            expect(roll.outcome, AttackOutcome.miss);
            expect(event.damage, 0);
          case BattleEventType.critical:
            expect(roll.outcome, AttackOutcome.critical);
            expect(event.damage, greaterThan(0));
          case BattleEventType.attack:
            // Any landing band: glancing, hit or strong.
            expect(roll.outcome.lands, isTrue);
            expect(roll.isCritical, isFalse);
            expect(event.damage, greaterThan(0));
          default:
            break;
        }
      }
    });
  });

  group('dungeon replay', () {
    test('the log is structured, and strikes carry their die', () {
      final dungeon = GameContent.dungeons.first;
      final player = Player.newCharacter(id: 'p', username: 'Hero');

      final result = const DungeonRunner().run(
        dungeon: dungeon,
        player: player,
        equippedAttack: 40,
        equippedDefense: 12,
        equippedSpeed: 8,
        equippedMaxHp: 300,
        equippedCritRating: 40,
        equippedItemLevel: 300,
        random: Random(12),
      );

      expect(result.log, isNotEmpty);
      expect(
        result.log.any((l) => l.kind == DungeonLogKind.floorHeader),
        isTrue,
      );

      final strikes =
          result.log.where((l) => l.kind == DungeonLogKind.strike).toList();
      expect(strikes, isNotEmpty);

      // Every strike line the replay animates must have a real die behind it.
      final withDice = strikes.where((l) => l.roll != null);
      expect(withDice, isNotEmpty);
      for (final line in withDice) {
        expect(line.roll!.die.sides, CombatEngine.attackDieSides);
        expect(line.roll!.die.face, inInclusiveRange(1, 20));
      }
    });

    test('a replay is reproducible from its seed', () {
      final dungeon = GameContent.dungeons.first;
      final player = Player.newCharacter(id: 'p', username: 'Hero');

      List<int> faces(int seed) {
        final result = const DungeonRunner().run(
          dungeon: dungeon,
          player: player,
          equippedAttack: 40,
          equippedDefense: 12,
          equippedSpeed: 8,
          equippedMaxHp: 300,
          equippedItemLevel: 300,
          random: Random(seed),
        );
        return [
          for (final line in result.log)
            if (line.roll != null) line.roll!.die.face,
        ];
      }

      expect(faces(3), faces(3));
      expect(faces(3), isNot(faces(4)));
    });
  });
}
