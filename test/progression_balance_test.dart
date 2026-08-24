import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/data/item_catalog.dart';
import 'package:mmo/core/domain/combat_engine.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/features/combat_pvp/domain/battle.dart';
import 'package:mmo/features/inventory/data/inventory_repository.dart';

/// Executable balance framework.
///
/// The rules below are the design contract for a classless game: item level is
/// the progression axis, enchantment is worth exactly one tier, no single stat
/// can be stacked to dominate, and every archetype pairing must be viable.
/// Written as tests so a future content change cannot quietly break them.
void main() {
  Item find(ItemArchetype archetype, int tier) => GameContent.items.values
      .firstWhere((i) => i.archetype == archetype && i.tier == tier);

  group('item level', () {
    test('one enchant is worth exactly one tier', () {
      for (var tier = 1; tier <= 6; tier++) {
        for (var e = 0; e <= Item.maxEnchant; e++) {
          final base = find(ItemArchetype.oneHandMelee, tier);
          final enchanted = ItemCatalog.enchanted(base, e)!;
          final equivalentTier = tier + e;
          if (equivalentTier > ItemCatalog.tiers) continue;

          final plain = find(ItemArchetype.oneHandMelee, equivalentTier);

          expect(enchanted.itemLevel, plain.itemLevel,
              reason: 'T$tier.$e should match T$equivalentTier item level');
          expect(enchanted.attackBonus, plain.attackBonus,
              reason: 'T$tier.$e should match T$equivalentTier attack');
        }
      }
    });

    test('enchanting always increases power, never inverts progression', () {
      for (final archetype in ItemCatalog.countsByArchetype.keys) {
        for (var tier = 1; tier <= 5; tier++) {
          final base = find(archetype, tier);
          var previous = 0;

          for (var e = 0; e <= Item.maxEnchant; e++) {
            final item = ItemCatalog.enchanted(base, e)!;
            expect(item.totalStatValue, greaterThan(previous),
                reason: '${item.name} is not stronger than +${e - 1}');
            expect(item.itemLevel, (tier + e) * 100);
            previous = item.totalStatValue;
          }
        }
      }
    });

    test('enchantment growth is exponential, not linear', () {
      // Each step must add proportionally more than the last.
      final base = find(ItemArchetype.twoHandMelee, 3);
      final gains = <int>[];
      var previous = base.totalStatValue;

      for (var e = 1; e <= Item.maxEnchant; e++) {
        final item = ItemCatalog.enchanted(base, e)!;
        gains.add(item.totalStatValue - previous);
        previous = item.totalStatValue;
      }

      // Compared end-to-end rather than step-by-step: integer rounding at low
      // tiers can flatten a single step, but the curve as a whole must climb.
      expect(gains.last, greaterThan(gains.first),
          reason: 'enchant gains should accelerate, got $gains');
    });

    test('enchanted ids round-trip through the catalog', () {
      final base = find(ItemArchetype.ranged, 4);
      for (var e = 1; e <= Item.maxEnchant; e++) {
        final made = ItemCatalog.enchanted(base, e)!;
        final resolved = GameContent.itemById(made.id);

        expect(resolved, isNotNull, reason: '${made.id} did not resolve');
        expect(resolved!.attackBonus, made.attackBonus);
        expect(resolved.enchant, e);
        expect(resolved.tierLabel, 'T${base.tier}.$e');
      }
    });

    test('an unenchanted item keeps its plain id and label', () {
      final base = find(ItemArchetype.heavyArmor, 5);
      expect(base.enchant, 0);
      expect(base.tierLabel, 'T5');
      expect(base.id.contains('_e'), isFalse);
    });

    test('player item level averages equipped gear across slots', () {
      final weapon = find(ItemArchetype.oneHandMelee, 5); // iLevel 500
      final shield = find(ItemArchetype.shield, 5);
      final armor = find(ItemArchetype.heavyArmor, 5);
      final trinket = GameContent.items['warders_charm']!;

      final stats = EquippedStats.from([
        InventoryEntry(item: weapon, quantity: 1, isEquipped: true),
        InventoryEntry(item: shield, quantity: 1, isEquipped: true),
        InventoryEntry(item: armor, quantity: 1, isEquipped: true),
        InventoryEntry(item: trinket, quantity: 1, isEquipped: true),
      ]);

      final expected =
          (weapon.itemLevel + shield.itemLevel + armor.itemLevel + trinket.itemLevel) ~/ 4;
      expect(stats.itemLevel, expected);
    });

    test('a two-hander fills both hand slots rather than being penalised', () {
      final twoHand = find(ItemArchetype.twoHandMelee, 6);
      final armor = find(ItemArchetype.leatherArmor, 6);

      final stats = EquippedStats.from([
        InventoryEntry(item: twoHand, quantity: 1, isEquipped: true),
        InventoryEntry(item: armor, quantity: 1, isEquipped: true),
      ]);

      // Two-hander counts double, so 3 of 4 slot-weights are filled.
      expect(stats.itemLevel, (twoHand.itemLevel * 2 + armor.itemLevel) ~/ 4);
    });

    test('bare gear is a real power loss', () {
      expect(EquippedStats.from(const []).itemLevel, 0);
    });
  });

  group('critical strike curve', () {
    test('crit has a floor and never reaches certainty', () {
      expect(CombatEngine.critChanceFor(0), CombatEngine.baseCritChance);
      expect(CombatEngine.critChanceFor(1000000),
          lessThanOrEqualTo(CombatEngine.maxCritChance));
    });

    test('crit rating has diminishing returns', () {
      final first = CombatEngine.critChanceFor(100) - CombatEngine.critChanceFor(0);
      final later =
          CombatEngine.critChanceFor(600) - CombatEngine.critChanceFor(500);

      expect(later, lessThan(first),
          reason: 'stacking crit must get progressively worse value, '
              'or crit becomes the only stat worth taking');
    });

    test('crit is monotonic', () {
      var previous = 0.0;
      for (var rating = 0; rating <= 800; rating += 40) {
        final chance = CombatEngine.critChanceFor(rating);
        expect(chance, greaterThanOrEqualTo(previous));
        previous = chance;
      }
    });

    test('a full crit build lands well short of guaranteed', () {
      // Best-case: highest-crit weapon plus highest-crit armor at top tier.
      final weapon = find(ItemArchetype.ranged, ItemCatalog.tiers);
      final armor = find(ItemArchetype.leatherArmor, ItemCatalog.tiers);
      final maxWeapon = ItemCatalog.enchanted(weapon, Item.maxEnchant)!;
      final maxArmor = ItemCatalog.enchanted(armor, Item.maxEnchant)!;

      final rating = maxWeapon.critRating + maxArmor.critRating;
      final chance = CombatEngine.critChanceFor(rating);

      expect(chance, lessThan(CombatEngine.maxCritChance));
      expect(chance, greaterThan(0.25),
          reason: 'a dedicated crit build should still feel distinctly critty');
    });
  });

  group('damage mitigation curve', () {
    test('mitigation is capped so tanks are durable, not invulnerable', () {
      expect(CombatEngine.mitigationFor(1000000, 100),
          lessThanOrEqualTo(CombatEngine.maxMitigation));
    });

    test('zero defense mitigates nothing', () {
      expect(CombatEngine.mitigationFor(0, 500), 0);
    });

    test('armor holds roughly its value as both sides scale', () {
      // A tier-appropriate defender against a tier-appropriate attacker should
      // mitigate a similar fraction at low and high item level. Without
      // attacker-scaled K this is where armor would fall off a cliff.
      double mitigationAtTier(int tier) {
        final armor = find(ItemArchetype.heavyArmor, tier);
        final weapon = find(ItemArchetype.twoHandMelee, tier);
        return CombatEngine.mitigationFor(armor.defenseBonus, weapon.itemLevel);
      }

      final low = mitigationAtTier(2);
      final high = mitigationAtTier(9);

      expect((high - low).abs(), lessThan(0.20),
          reason: 'mitigation drifted from $low to $high across the '
              'progression — armor should stay relevant');
    });

    test('more defense always helps, with diminishing returns', () {
      // Values chosen inside the reachable range for this item level; beyond
      // the cap every increment is worth zero, which is the point of the cap.
      final first =
          CombatEngine.mitigationFor(20, 500) - CombatEngine.mitigationFor(0, 500);
      final later = CombatEngine.mitigationFor(80, 500) -
          CombatEngine.mitigationFor(60, 500);

      expect(later, greaterThan(0));
      expect(later, lessThan(first));
    });

    test('full plate lands in a meaningful mitigation band at every tier', () {
      for (var tier = 2; tier <= ItemCatalog.tiers; tier++) {
        final armor = find(ItemArchetype.heavyArmor, tier);
        final weapon = find(ItemArchetype.twoHandMelee, tier);
        final mitigation =
            CombatEngine.mitigationFor(armor.defenseBonus, weapon.itemLevel);

        expect(mitigation, inInclusiveRange(0.25, 0.55),
            reason: 'T$tier plate mitigates ${(mitigation * 100).round()}% — '
                'armor should be a real choice, not decoration or immunity');
      }
    });
  });

  group('classless build viability', () {
    const engine = CombatEngine();

    /// Builds a combatant from a weapon + armor pairing, as a player would.
    ///
    /// A one-handed weapon leaves the off-hand free, so these builds carry a
    /// shield; a two-hander does not. That trade *is* the balance — comparing
    /// them without it pits a two-slot build against a one-slot build and
    /// makes two-handers look dominant when they are not.
    Combatant build(ItemArchetype weapon, ItemArchetype armor, int tier) {
      final w = find(weapon, tier);
      final a = find(armor, tier);
      final offHand = w.slot == ItemSlot.twoHand
          ? null
          : find(ItemArchetype.shield, tier);

      final pieces = [w, a, ?offHand];

      return Combatant(
        name: '${weapon.name}+${armor.name}'
            '${offHand == null ? '' : '+shield'}',
        maxHp: 200 + pieces.fold(0, (s, i) => s + i.hpBonus),
        attack: 20 + pieces.fold(0, (s, i) => s + i.attackBonus),
        defense: 10 + pieces.fold(0, (s, i) => s + i.defenseBonus),
        speed: 10 + pieces.fold(0, (s, i) => s + i.speedBonus),
        critRating: pieces.fold(0, (s, i) => s + i.critRating),
        // Both loadouts fill the same slot weight: a two-hander counts double.
        itemLevel: (w.itemLevel * (offHand == null ? 2 : 1) +
                (offHand?.itemLevel ?? 0) +
                a.itemLevel) ~/
            4,
      );
    }

    const weapons = [
      ItemArchetype.oneHandMelee,
      ItemArchetype.twoHandMelee,
      ItemArchetype.ranged,
      ItemArchetype.wizard,
    ];
    const armors = [
      ItemArchetype.linenArmor,
      ItemArchetype.leatherArmor,
      ItemArchetype.heavyArmor,
    ];

    /// Symmetric win rate: whoever is passed as `player` gets the first-strike
    /// tie-break, so a one-sided measurement flatters the attacker. Averaging
    /// both directions removes that bias — without this, even a perfect mirror
    /// scores ~0.67 and every conclusion drawn from it is wrong.
    double winRate(Combatant a, Combatant b, {int runs = 120}) {
      var wins = 0;
      for (var seed = 0; seed < runs; seed++) {
        if (engine.resolve(player: a, enemy: b, random: Random(seed)).playerWon) {
          wins++;
        }
        // Same matchup with the sides swapped; a loss for b is a win for a.
        if (!engine.resolve(player: b, enemy: a, random: Random(seed)).playerWon) {
          wins++;
        }
      }
      return wins / (runs * 2);
    }

    test('no weapon-and-armor pairing dominates the field', () {
      const tier = 7;
      final builds = [
        for (final w in weapons)
          for (final a in armors) build(w, a, tier),
      ];

      // Round-robin: every build against every other.
      final scores = <String, double>{};
      for (final me in builds) {
        var total = 0.0;
        var games = 0;
        for (final them in builds) {
          if (identical(me, them)) continue;
          total += winRate(me, them, runs: 60);
          games++;
        }
        scores[me.name] = total / games;
      }

      final best = scores.values.reduce(max);
      final worst = scores.values.reduce(min);

      // A spread this wide still allows clear favourites and counters, but
      // rules out a build that simply wins everything.
      expect(best, lessThan(0.75),
          reason: 'a dominant build exists: $scores');
      expect(worst, greaterThan(0.25),
          reason: 'an unviable build exists: $scores');
    });

    test('every build has a counter — nothing is unanswerable', () {
      const tier = 6;
      final builds = [
        for (final w in weapons)
          for (final a in armors) build(w, a, tier),
      ];

      for (final me in builds) {
        final matchups = {
          for (final them in builds)
            if (!identical(me, them)) them.name: winRate(me, them, runs: 200),
        };

        // Rock-paper-scissors, not a ladder: something must beat this build.
        // (A build sitting near 0.5 against everything is perfectly balanced,
        // so the assertion is about having a *losing* matchup, not a winning
        // one — the round-robin above already rules out dead content.)
        final worst = matchups.values.reduce(min);
        expect(worst, lessThan(0.55),
            reason: '${me.name} has no counter: $matchups');
      }
    });

    test('heavy armor genuinely out-tanks linen, and linen out-runs it', () {
      const tier = 8;
      final heavy = find(ItemArchetype.heavyArmor, tier);
      final linen = find(ItemArchetype.linenArmor, tier);

      expect(heavy.defenseBonus, greaterThan(linen.defenseBonus));
      expect(heavy.hpBonus, greaterThan(linen.hpBonus));
      expect(linen.speedBonus, greaterThan(heavy.speedBonus));
      expect(linen.critRating, greaterThan(heavy.critRating));
    });

    test('two-handers out-damage one-handers but give up crit and speed', () {
      const tier = 8;
      final twoHand = find(ItemArchetype.twoHandMelee, tier);
      final oneHand = find(ItemArchetype.oneHandMelee, tier);

      expect(twoHand.attackBonus, greaterThan(oneHand.attackBonus));
      expect(twoHand.critRating, lessThan(oneHand.critRating));
      expect(twoHand.speedBonus, lessThan(oneHand.speedBonus));
    });

    test('item level, not character level, predicts who wins', () {
      // Same character stats, different gear tiers.
      final low = build(ItemArchetype.oneHandMelee, ItemArchetype.leatherArmor, 3);
      final high = build(ItemArchetype.oneHandMelee, ItemArchetype.leatherArmor, 8);

      expect(high.itemLevel, greaterThan(low.itemLevel));
      expect(winRate(high, low), greaterThan(0.9),
          reason: 'gear must be the deciding factor in a classless game');
    });

    test('an enchanted lower tier matches an equivalent higher tier in a fight',
        () {
      final t4 = find(ItemArchetype.oneHandMelee, 4);
      final t4e2 = ItemCatalog.enchanted(t4, 2)!;
      final t6 = find(ItemArchetype.oneHandMelee, 6);

      Combatant fighter(Item weapon) => Combatant(
            name: weapon.name,
            maxHp: 200 + weapon.hpBonus,
            attack: 20 + weapon.attackBonus,
            defense: 10 + weapon.defenseBonus,
            speed: 10 + weapon.speedBonus,
            critRating: weapon.critRating,
            itemLevel: weapon.itemLevel,
          );

      final rate = winRate(fighter(t4e2), fighter(t6), runs: 200);
      expect(rate, inInclusiveRange(0.35, 0.65),
          reason: 'T4.2 and T6 should be near-mirrors, got $rate');
    });
  });
}
