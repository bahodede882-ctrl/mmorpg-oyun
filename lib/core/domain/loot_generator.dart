import 'dart:math';

import '../data/game_content.dart';
import 'dice.dart';
import 'item.dart';

/// Rolls procedural loot.
///
/// Instead of a fixed list of item ids, a drop is assembled: how many items,
/// which archetype, which tier, and whether it upgrades. That means the same
/// dungeon yields a different haul every run, and adding new base types to
/// [ItemCatalog] widens the loot pool automatically.
class LootGenerator {
  const LootGenerator({this.dice = const Dice()});

  final Dice dice;

  /// Relative chance of each equipment archetype dropping. Weapons are split
  /// across four archetypes so no single one floods the pool.
  static const _archetypeWeights = <ItemArchetype, int>{
    ItemArchetype.oneHandMelee: 20,
    ItemArchetype.twoHandMelee: 14,
    ItemArchetype.ranged: 12,
    ItemArchetype.wizard: 12,
    ItemArchetype.leatherArmor: 12,
    ItemArchetype.linenArmor: 10,
    ItemArchetype.heavyArmor: 10,
    ItemArchetype.shield: 10,
  };

  static final _totalWeight =
      _archetypeWeights.values.fold<int>(0, (sum, w) => sum + w);

  /// Rolls a full drop for one kill.
  ///
  /// [tier] is the dungeon's loot tier; [luck] shifts the upgrade rolls and is
  /// where a magic-find stat would eventually plug in.
  List<Item> rollDrops({
    required int tier,
    required bool isBoss,
    required Random random,
    double luck = 0,
  }) {
    final count = _dropCount(isBoss, random, luck);
    if (count == 0) return const [];

    final drops = <Item>[];
    for (var i = 0; i < count; i++) {
      final item = rollOne(tier: tier, isBoss: isBoss, random: random, luck: luck);
      if (item != null) drops.add(item);
    }
    return drops;
  }

  /// Rolls a single item, or null if the archetype has no item at that tier.
  Item? rollOne({
    required int tier,
    required bool isBoss,
    required Random random,
    double luck = 0,
  }) {
    final archetype = _rollArchetype(random);
    final rolledTier = _rollTier(tier, isBoss, random, luck);

    final candidates = GameContent.itemsFor(archetype, rolledTier);
    if (candidates.isEmpty) return null;

    return candidates[random.nextInt(candidates.length)];
  }

  /// How many items a kill drops, on a d20.
  ///
  /// ```
  ///  1-11   nothing
  /// 12-18   one item
  /// 19-20   two items
  /// ```
  ///
  /// Trash usually drops nothing; that is what makes a drop feel like one.
  /// [luck] is a flat bonus to the die, so a magic-find stat plugs in here
  /// without changing the table.
  int _dropCount(bool isBoss, Random random, double luck) {
    if (isBoss) {
      // Bosses always pay out: 2-4 items.
      return 2 + random.nextInt(3);
    }

    final roll = dice.d20(random, modifier: luck.round());
    return switch (roll.total) {
      <= 11 => 0,
      <= 18 => 1,
      _ => 2,
    };
  }

  ItemArchetype _rollArchetype(Random random) {
    var roll = random.nextInt(_totalWeight);
    for (final entry in _archetypeWeights.entries) {
      roll -= entry.value;
      if (roll < 0) return entry.key;
    }
    return ItemArchetype.oneHandMelee;
  }

  /// Tier lands near the source's tier, on a d20.
  ///
  /// ```
  ///  1- 6   one tier down
  ///  7-16   on tier
  /// 17-19   one tier up
  ///    20   two tiers up
  /// ```
  ///
  /// A natural 20 always gives the two-tier jump, whatever the modifier, so
  /// the best possible drop is on the table at every tier of content.
  int _rollTier(int base, bool isBoss, Random random, double luck) {
    final roll = dice.d20(
      random,
      modifier: (luck * 2).round() + (isBoss ? 3 : 0),
    );

    if (roll.isCritical) {
      return (base + 2).clamp(1, GameContent.maxItemTier);
    }

    final offset = switch (roll.total) {
      <= 6 => -1,
      <= 16 => 0,
      <= 19 => 1,
      _ => 2,
    };

    return (base + offset).clamp(1, GameContent.maxItemTier);
  }
}
