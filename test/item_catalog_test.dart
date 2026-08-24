import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/data/item_catalog.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/core/domain/loot_generator.dart';

void main() {
  final catalog = ItemCatalog.build();

  group('catalog size', () {
    test('every archetype has the intended number of items', () {
      final counts = <ItemArchetype, int>{};
      for (final item in catalog.values) {
        counts.update(item.archetype, (n) => n + 1, ifAbsent: () => 1);
      }

      expect(counts[ItemArchetype.oneHandMelee], 200);
      expect(counts[ItemArchetype.twoHandMelee], 200);
      expect(counts[ItemArchetype.linenArmor], 100);
      expect(counts[ItemArchetype.leatherArmor], 100);
      expect(counts[ItemArchetype.heavyArmor], 100);
      expect(counts[ItemArchetype.ranged], 120);
      expect(counts[ItemArchetype.wizard], 120);
      expect(counts[ItemArchetype.shield], 80);
    });

    test('the generated catalog is over a thousand items', () {
      expect(catalog.length, greaterThanOrEqualTo(1000));
    });

    test('declared counts match what is actually built', () {
      final actual = <ItemArchetype, int>{};
      for (final item in catalog.values) {
        actual.update(item.archetype, (n) => n + 1, ifAbsent: () => 1);
      }
      expect(actual, ItemCatalog.countsByArchetype);
    });
  });

  group('catalog integrity', () {
    test('ids are unique and match their map key', () {
      catalog.forEach((key, item) => expect(item.id, key));
      expect(catalog.keys.toSet().length, catalog.length);
    });

    test('generated ids never collide with handcrafted ones', () {
      for (final id in GameContent.handcrafted.keys) {
        expect(catalog.containsKey(id), isFalse,
            reason: '$id is defined both by hand and by the generator');
      }
      // The merged catalog must therefore contain both sets in full.
      expect(
        GameContent.items.length,
        catalog.length + GameContent.handcrafted.length,
      );
    });

    test('names are unique, so the UI never shows two identical rows', () {
      final names = catalog.values.map((i) => i.name).toSet();
      expect(names.length, catalog.length);
    });

    test('every item has a sane level requirement and tier', () {
      for (final item in catalog.values) {
        expect(item.tier, inInclusiveRange(1, ItemCatalog.tiers));
        expect(item.levelRequirement, greaterThanOrEqualTo(1));
        expect(item.sellValue, greaterThan(0));
      }
    });

    test('stats grow monotonically with tier within an archetype', () {
      final byArchetype = <ItemArchetype, List<Item>>{};
      for (final item in catalog.values) {
        (byArchetype[item.archetype] ??= []).add(item);
      }

      for (final entry in byArchetype.entries) {
        // Compare one base line across all its tiers.
        final baseName = entry.value.first.name.split(' ').last;
        final line = entry.value.where((i) => i.name.endsWith(baseName)).toList()
          ..sort((a, b) => a.tier.compareTo(b.tier));

        for (var i = 1; i < line.length; i++) {
          expect(
            line[i].totalStatValue,
            greaterThan(line[i - 1].totalStatValue),
            reason: '${line[i].name} is not stronger than ${line[i - 1].name}',
          );
        }
      }
    });

    test('archetypes have genuinely different stat profiles', () {
      Item sample(ItemArchetype a) =>
          catalog.values.firstWhere((i) => i.archetype == a && i.tier == 8);

      final twoHand = sample(ItemArchetype.twoHandMelee);
      final oneHand = sample(ItemArchetype.oneHandMelee);
      final heavy = sample(ItemArchetype.heavyArmor);
      final linen = sample(ItemArchetype.linenArmor);
      final ranged = sample(ItemArchetype.ranged);

      // Two-handers trade speed for raw damage.
      expect(twoHand.attackBonus, greaterThan(oneHand.attackBonus));
      expect(twoHand.speedBonus, lessThan(0));

      // Heavy armor out-tanks linen but slows you down; linen keeps you quick.
      expect(heavy.defenseBonus, greaterThan(linen.defenseBonus));
      expect(heavy.speedBonus, lessThan(linen.speedBonus));

      // Ranged is the speed archetype.
      expect(ranged.speedBonus, greaterThan(oneHand.speedBonus));
    });

    test('rarity tracks tier', () {
      for (final item in catalog.values) {
        expect(item.rarity, ItemCatalog.rarityForTier(item.tier));
      }
      expect(ItemCatalog.rarityForTier(1), ItemRarity.common);
      expect(ItemCatalog.rarityForTier(10), ItemRarity.legendary);
    });
  });

  group('equipment slot rules', () {
    Item find(ItemArchetype a) =>
        catalog.values.firstWhere((i) => i.archetype == a && i.tier == 3);

    test('a two-hander displaces both hands', () {
      final greatsword = find(ItemArchetype.twoHandMelee);
      expect(greatsword.displaces(find(ItemArchetype.oneHandMelee)), isTrue);
      expect(greatsword.displaces(find(ItemArchetype.shield)), isTrue);
      expect(greatsword.displaces(find(ItemArchetype.twoHandMelee)), isTrue);
      expect(greatsword.displaces(find(ItemArchetype.heavyArmor)), isFalse);
    });

    test('equipping a one-hander puts away a two-hander', () {
      final sword = find(ItemArchetype.oneHandMelee);
      expect(sword.displaces(find(ItemArchetype.twoHandMelee)), isTrue);
      expect(sword.displaces(find(ItemArchetype.oneHandMelee)), isTrue);
      // ...but not the shield in the other hand.
      expect(sword.displaces(find(ItemArchetype.shield)), isFalse);
    });

    test('armor of different weights shares one slot', () {
      final plate = find(ItemArchetype.heavyArmor);
      expect(plate.displaces(find(ItemArchetype.linenArmor)), isTrue);
      expect(plate.displaces(find(ItemArchetype.leatherArmor)), isTrue);
      expect(plate.displaces(find(ItemArchetype.oneHandMelee)), isFalse);
    });

    test('weapons and armor are equippable, materials are not', () {
      expect(find(ItemArchetype.oneHandMelee).isEquippable, isTrue);
      expect(find(ItemArchetype.heavyArmor).isEquippable, isTrue);
      expect(GameContent.items['river_trout']!.isEquippable, isFalse);
      expect(GameContent.items['river_trout']!.isStackable, isTrue);
    });
  });

  group('loot generator', () {
    const generator = LootGenerator();

    test('bosses always drop something, trash usually does not', () {
      var bossDrops = 0;
      var trashDrops = 0;

      for (var seed = 0; seed < 300; seed++) {
        bossDrops += generator
            .rollDrops(tier: 3, isBoss: true, random: Random(seed))
            .length;
        trashDrops += generator
            .rollDrops(tier: 3, isBoss: false, random: Random(seed))
            .length;
      }

      expect(bossDrops, greaterThan(300 * 1.9),
          reason: 'a boss should reliably pay out at least 2 items');
      expect(trashDrops, lessThan(bossDrops / 2),
          reason: 'trash drops should feel like an event, not a guarantee');
    });

    test('drops cluster around the dungeon tier but vary', () {
      final tiers = <int>{};
      for (var seed = 0; seed < 400; seed++) {
        final item = generator.rollOne(tier: 5, isBoss: false, random: Random(seed));
        if (item != null) tiers.add(item.tier);
      }

      // Variance is the point: a run should be able to surprise you.
      expect(tiers.length, greaterThan(1));
      expect(tiers.every((t) => t >= 4 && t <= 7), isTrue,
          reason: 'tier drift should stay near the dungeon tier, got $tiers');
    });

    test('tier never escapes the catalog bounds', () {
      for (var seed = 0; seed < 200; seed++) {
        final low = generator.rollOne(tier: 1, isBoss: true, random: Random(seed));
        final high = generator.rollOne(
            tier: GameContent.maxItemTier, isBoss: true, random: Random(seed));

        if (low != null) expect(low.tier, greaterThanOrEqualTo(1));
        if (high != null) {
          expect(high.tier, lessThanOrEqualTo(GameContent.maxItemTier));
        }
      }
    });

    test('loot spans every equipment archetype over many rolls', () {
      final seen = <ItemArchetype>{};
      for (var seed = 0; seed < 600; seed++) {
        final item = generator.rollOne(tier: 4, isBoss: true, random: Random(seed));
        if (item != null) seen.add(item.archetype);
      }

      // Every weapon and armor family must actually be reachable, otherwise
      // whole swathes of the catalog would be dead content.
      expect(seen, containsAll(ItemCatalog.countsByArchetype.keys));
    });

    test('the same seed produces the same drop', () {
      final a = generator.rollDrops(tier: 4, isBoss: true, random: Random(99));
      final b = generator.rollDrops(tier: 4, isBoss: true, random: Random(99));
      expect(a.map((i) => i.id).toList(), b.map((i) => i.id).toList());
    });

    test('different seeds generally produce different drops', () {
      final results = <String>{};
      for (var seed = 0; seed < 40; seed++) {
        final drop = generator.rollDrops(tier: 4, isBoss: true, random: Random(seed));
        results.add(drop.map((i) => i.id).join(','));
      }
      expect(results.length, greaterThan(20),
          reason: 'loot should feel random, not scripted');
    });
  });
}
