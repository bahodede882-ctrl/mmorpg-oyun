import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/domain/loot_generator.dart';
import 'package:mmo/core/domain/player.dart';
import 'package:mmo/features/dungeon/domain/dungeon.dart';
import 'package:mmo/features/dungeon/domain/dungeon_runner.dart';

/// Difficulty guard rails.
///
/// Combat has variance, so a single run proves nothing — each case simulates
/// many seeds and asserts on the win *rate*. These are deliberately wide
/// bands: they catch "the first dungeon is unwinnable" and "endgame content is
/// free", not fine-grained tuning.
double winRate({
  required Dungeon dungeon,
  required Player player,
  required int attack,
  required int defense,
  required int speed,
  required int maxHp,
  int critRating = 0,
  int? itemLevel,
  int runs = 200,
}) {
  var wins = 0;
  for (var seed = 0; seed < runs; seed++) {
    final result = const DungeonRunner().run(
      dungeon: dungeon,
      player: player,
      equippedAttack: attack,
      equippedDefense: defense,
      equippedSpeed: speed,
      equippedMaxHp: maxHp,
      equippedCritRating: critRating,
      // Defaults to gear appropriate for the dungeon. Item level decides how
      // much enemy armor blunts your hits, so leaving it at the tier-1 floor
      // would make every dungeon read as unwinnable.
      equippedItemLevel: itemLevel ?? dungeon.lootTier * 100,
      random: Random(seed),
    );
    if (result.victory) wins++;
  }
  return wins / runs;
}

void main() {
  final fresh = Player.newCharacter(id: 'p', username: 'Fresh');

  group('starter experience', () {
    test('a brand-new character can clear the first dungeon', () {
      final rate = winRate(
        dungeon: GameContent.dungeons.first,
        player: fresh,
        attack: fresh.attack,
        defense: fresh.defense,
        speed: fresh.speed,
        maxHp: fresh.maxHp,
      );

      // A fresh player with no gear must reliably beat the tutorial dungeon —
      // losing your very first fight is a terrible first impression.
      expect(
        rate,
        greaterThan(0.75),
        reason: 'first dungeon win rate for a level-1 character was '
            '${(rate * 100).toStringAsFixed(0)}%',
      );
    });

    test('the first dungeon is not a pushover either', () {
      // If it were literally impossible to lose, the stat system would be
      // meaningless. A naked, badly-statted character should still struggle.
      final rate = winRate(
        dungeon: GameContent.dungeons.first,
        player: fresh,
        attack: 3,
        defense: 0,
        speed: 1,
        maxHp: 40,
      );

      expect(rate, lessThan(0.5),
          reason: 'a severely under-statted character should usually lose');
    });
  });

  group('progression gating', () {
    test('endgame content crushes an unprepared level-1 character', () {
      final rate = winRate(
        dungeon: GameContent.dungeons.last,
        player: fresh,
        attack: fresh.attack,
        defense: fresh.defense,
        speed: fresh.speed,
        maxHp: fresh.maxHp,
        runs: 50,
      );

      expect(rate, lessThan(0.05),
          reason: 'the hardest dungeon must not be beatable at level 1');
    });

    test('a level-appropriate character clears mid-tier content', () {
      // Roughly what a level-20 player in decent gear looks like.
      final geared = Player.newCharacter(id: 'p', username: 'Geared')
          .copyWith(level: 20, attack: 60, defense: 40, speed: 20);

      final rate = winRate(
        dungeon: GameContent.dungeons[2],
        player: geared,
        attack: geared.attack,
        defense: geared.defense,
        speed: geared.speed,
        maxHp: geared.maxHp,
      );

      expect(rate, greaterThan(0.6),
          reason: 'a level-appropriate character should clear tier-3 content, '
              'got ${(rate * 100).toStringAsFixed(0)}%');
    });

    test('each dungeon is harder than the one before it', () {
      // Measured with one fixed strong loadout so the comparison is fair.
      final rates = [
        for (final dungeon in GameContent.dungeons)
          winRate(
            dungeon: dungeon,
            player: fresh,
            attack: 45,
            defense: 30,
            speed: 15,
            maxHp: 400,
            runs: 60,
          ),
      ];

      for (var i = 1; i < rates.length; i++) {
        expect(
          rates[i],
          lessThanOrEqualTo(rates[i - 1] + 0.05),
          reason: 'dungeon $i (${GameContent.dungeons[i].name}) is not harder '
              'than the previous one: $rates',
        );
      }
    });
  });

  group('loot usability', () {
    const generator = LootGenerator();

    test('most starter-dungeon loot is usable by a level-1 character', () {
      var usable = 0;
      var total = 0;

      for (var seed = 0; seed < 400; seed++) {
        final item = generator.rollOne(
          tier: GameContent.dungeons.first.lootTier,
          isBoss: false,
          random: Random(seed),
        );
        if (item == null) continue;
        total++;
        if (item.usableBy(1)) usable++;
      }

      // Aspirational drops are fine, but a new player's first haul should not
      // be mostly locked behind levels they do not have.
      expect(usable / total, greaterThan(0.6),
          reason: 'only $usable/$total starter drops were usable at level 1');
    });

    test('endgame dungeons drop gear a level-1 character cannot wear', () {
      var locked = 0;
      var total = 0;

      for (var seed = 0; seed < 200; seed++) {
        final item = generator.rollOne(
          tier: GameContent.dungeons.last.lootTier,
          isBoss: true,
          random: Random(seed),
        );
        if (item == null) continue;
        total++;
        if (!item.usableBy(1)) locked++;
      }

      expect(locked / total, greaterThan(0.9),
          reason: 'endgame loot should be gated behind levels');
    });

    test('loot value scales with dungeon tier', () {
      int meanSellValue(int tier) {
        var sum = 0;
        var n = 0;
        for (var seed = 0; seed < 200; seed++) {
          final item =
              generator.rollOne(tier: tier, isBoss: false, random: Random(seed));
          if (item == null) continue;
          sum += item.sellValue;
          n++;
        }
        return n == 0 ? 0 : sum ~/ n;
      }

      final early = meanSellValue(GameContent.dungeons.first.lootTier);
      final late = meanSellValue(GameContent.dungeons.last.lootTier);
      expect(late, greaterThan(early * 3));
    });
  });

  group('economy', () {
    test('clearing a dungeon meaningfully advances a fresh character', () {
      final result = const DungeonRunner().run(
        dungeon: GameContent.dungeons.first,
        player: fresh,
        equippedAttack: fresh.attack,
        equippedDefense: fresh.defense,
        equippedSpeed: fresh.speed,
        equippedMaxHp: fresh.maxHp,
        random: Random(0),
      );

      if (!result.victory) return; // covered by the win-rate test above

      // A full clear should be worth a solid chunk of the first level, but
      // not trivially skip several.
      expect(result.xpGained, greaterThan(Player.xpForLevel(1) * 0.3));
      expect(result.xpGained, lessThan(Player.xpForLevel(1) * 4));
    });

    test('energy cost scales with dungeon tier', () {
      for (var i = 1; i < GameContent.dungeons.length; i++) {
        expect(
          GameContent.dungeons[i].energyCost,
          greaterThan(GameContent.dungeons[i - 1].energyCost),
        );
      }
    });

    test('a full energy bar affords several starter runs', () {
      final runs = Player.maxEnergy ~/ GameContent.dungeons.first.energyCost;
      expect(runs, greaterThanOrEqualTo(5),
          reason: 'players should get a real session out of a full bar');
    });
  });
}
