import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/data/item_catalog.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/features/crafting/domain/recipe.dart';
import 'package:mmo/features/profession/data/gathering_content.dart';
import 'package:mmo/features/profession/domain/catch_roll.dart';
import 'package:mmo/features/profession/domain/profession.dart';

/// A d100 fixed to one face, so a band can be checked directly.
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

void main() {
  const catcher = CatchRoller();

  group('gathering content', () {
    test('every line runs grade 1 to 5 without gaps', () {
      for (final entry in GatheringContent.tables.entries) {
        final grades = entry.value.map((m) => m.grade).toList()..sort();
        expect(grades, [1, 2, 3, 4, 5],
            reason: '${entry.key.name} has an odd grade ladder');
      }
    });

    test('every material exists and is actually a material', () {
      for (final id in GatheringContent.allItemIds) {
        final item = GameContent.itemById(id);
        expect(item, isNotNull, reason: '$id has no item definition');
        expect(item!.archetype, ItemArchetype.material, reason: id);
      }
    });

    test('a rarer grade is always worth more than a commoner one', () {
      for (final entry in GatheringContent.tables.entries) {
        final sorted = [...entry.value]..sort((a, b) => a.grade - b.grade);
        for (var i = 1; i < sorted.length; i++) {
          final lower = GameContent.itemById(sorted[i - 1].itemId)!;
          final higher = GameContent.itemById(sorted[i].itemId)!;
          expect(higher.sellValue, greaterThan(lower.sellValue),
              reason: '${entry.key.name}: ${higher.id} must beat ${lower.id}');
        }
      }
    });

    test('the rarest grades never come in handfuls', () {
      for (final entry in GatheringContent.tables.entries) {
        for (final material in entry.value) {
          if (material.grade >= 4) {
            expect(material.maxQuantity, 1,
                reason: '${material.itemId} would be ordinary in bulk');
          }
        }
      }
    });

    test('asking for a grade a line does not stock clamps down', () {
      // Returning null would make a recipe uncraftable forever.
      final material = GatheringContent.at(ProfessionKind.fishing, 99);
      expect(material, isNotNull);
      expect(material!.grade, lessThanOrEqualTo(GatheredMaterial.maxGrade));
    });
  });

  group('the catch roll', () {
    test('reads worst to best up the d100', () {
      int gradeAt(int face, {int level = 1}) =>
          catcher.rollOne(ProfessionKind.fishing, _LoadedDie(face),
                  professionLevel: level)!
              .grade;

      expect(gradeAt(20), 1);
      expect(gradeAt(60), 2);
      expect(gradeAt(85), 3);
      expect(gradeAt(96), 4);
      expect(gradeAt(100), 5);
    });

    test('grade never falls as the roll rises', () {
      var previous = 0;
      for (var face = 1; face <= 100; face++) {
        final grade =
            catcher.rollOne(ProfessionKind.fishing, _LoadedDie(face))!.grade;
        expect(grade, greaterThanOrEqualTo(previous), reason: 'roll $face');
        previous = grade;
      }
    });

    test('a natural 100 is the top grade even for a novice', () {
      final result = catcher.rollOne(
        ProfessionKind.fishing,
        _LoadedDie(100),
        professionLevel: 1,
      );
      expect(result!.grade, GatheredMaterial.maxGrade);
      expect(result.itemId, 'abyssal_ray');
    });

    test('a natural 1 is the bottom grade even for a master', () {
      final result = catcher.rollOne(
        ProfessionKind.fishing,
        _LoadedDie(1),
        professionLevel: ProfessionProgress.maxLevel,
      );
      expect(result!.grade, 1);
      expect(result.itemId, 'river_trout');
    });

    test('skill tilts the ladder without replacing it', () {
      // The same face reads better at high level -- one table, shifted.
      final novice = catcher.rollOne(ProfessionKind.fishing, _LoadedDie(75),
          professionLevel: 1)!;
      final master = catcher.rollOne(ProfessionKind.fishing, _LoadedDie(75),
          professionLevel: ProfessionProgress.maxLevel)!;

      expect(master.grade, greaterThan(novice.grade));
    });

    test('skill bonus runs from nothing to the stated maximum', () {
      expect(CatchRoller.skillBonusFor(1), 0);
      expect(CatchRoller.skillBonusFor(ProfessionProgress.maxLevel),
          CatchRoller.maxSkillBonus);
      // Monotonic in between, so a level never makes you worse at fishing.
      var previous = -1;
      for (var level = 1; level <= ProfessionProgress.maxLevel; level++) {
        final bonus = CatchRoller.skillBonusFor(level);
        expect(bonus, greaterThanOrEqualTo(previous));
        previous = bonus;
      }
    });

    test('a master still mostly lands common fish', () {
      // Skill must not turn the ladder into a guarantee, or the rare catch
      // stops being a moment.
      final random = Random(4);
      var top = 0;
      const runs = 20000;
      for (var i = 0; i < runs; i++) {
        final result = catcher.rollOne(ProfessionKind.fishing, random,
            professionLevel: ProfessionProgress.maxLevel);
        if (result!.grade >= 5) top++;
      }
      expect(top / runs, lessThan(0.25));
    });

    test('a session rolls each cast independently', () {
      final haul = catcher.rollSession(ProfessionKind.fishing, Random(9),
          professionLevel: 20, casts: 4);
      expect(haul, hasLength(4));
      for (final result in haul) {
        expect(result.roll.sides, 100);
        expect(result.quantity, greaterThan(0));
        expect(result.quantity,
            lessThanOrEqualTo(result.material.maxQuantity));
      }
    });
  });

  group('recipes are fed by professions', () {
    Recipe recipeFor(ItemArchetype archetype, int tier) {
      final item = GameContent.itemsFor(archetype, tier).first;
      return Recipe.forItem(item)!;
    }

    test('a starter craft needs nothing rare', () {
      final recipe = recipeFor(ItemArchetype.leatherArmor, 1);

      for (final ingredient in recipe.ingredients) {
        final grade =
            GatheringContent.materialById(ingredient.itemId)?.grade ?? 1;
        expect(grade, 1,
            reason: 'tier 1 must be craftable from what a new character finds');
      }
    });

    test('a high-tier craft demands a rare catch, not just more common ones',
        () {
      final recipe = recipeFor(ItemArchetype.leatherArmor, 9);

      final grades = [
        for (final ingredient in recipe.ingredients)
          GatheringContent.materialById(ingredient.itemId)?.grade ?? 0,
      ];

      expect(grades.any((g) => g >= 4), isTrue,
          reason: 'a T9 piece must need something you had to fish for');
    });

    test('the catalyst grade climbs with the item, monotonically', () {
      var previous = 0;
      for (var tier = 1; tier <= 10; tier++) {
        final grade = Recipe.catalystGradeFor(tier);
        expect(grade, greaterThanOrEqualTo(previous), reason: 'tier $tier');
        previous = grade;
      }
      expect(Recipe.catalystGradeFor(1), 0);
      expect(Recipe.catalystGradeFor(10), GatheredMaterial.maxGrade);
    });

    test('leatherwork is fed by fishing', () {
      // The design claim the whole grade system rests on: a rare fish is
      // worth more crafted than vendored.
      final recipe = recipeFor(ItemArchetype.leatherArmor, 9);
      final lines = [
        for (final ingredient in recipe.ingredients)
          GatheringContent.lineOf(ingredient.itemId),
      ];

      expect(lines, contains(ProfessionKind.fishing));
      expect(lines, contains(ProfessionKind.hunting));
    });

    test('every recipe asks only for materials that exist', () {
      for (final item in GameContent.items.values) {
        final recipe = Recipe.forItem(item);
        if (recipe == null) continue;

        expect(recipe.ingredients, isNotEmpty, reason: item.id);
        for (final ingredient in recipe.ingredients) {
          expect(GameContent.itemById(ingredient.itemId), isNotNull,
              reason: '${item.id} needs missing ${ingredient.itemId}');
          expect(ingredient.quantity, greaterThan(0), reason: item.id);
        }
      }
    });

    test('wood is needed from tier 3 up, and never below', () {
      for (var tier = 1; tier <= ItemCatalog.tiers; tier++) {
        final recipe = recipeFor(ItemArchetype.heavyArmor, tier);
        final usesWood = recipe.ingredients.any((i) =>
            GatheringContent.lineOf(i.itemId) ==
            GatheringContent.secondaryLine);

        expect(usesWood, tier >= 3, reason: 'tier $tier');
      }
    });
  });
}
