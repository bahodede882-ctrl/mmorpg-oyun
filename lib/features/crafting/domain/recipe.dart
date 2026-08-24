import '../../../core/data/item_catalog.dart';
import '../../../core/domain/item.dart';
import '../../profession/data/gathering_content.dart';
import '../../profession/domain/profession.dart';

/// A material requirement.
class Ingredient {
  const Ingredient(this.itemId, this.quantity);

  final String itemId;
  final int quantity;
}

/// Turns materials into equipment.
///
/// Recipes are derived from the item catalog rather than hand-written: with a
/// thousand craftable items, a literal recipe list would drift out of sync the
/// moment a base type is added.
class Recipe {
  const Recipe({
    required this.output,
    required this.profession,
    required this.ingredients,
    required this.professionLevelRequired,
    required this.xpReward,
  });

  final Item output;
  final ProfessionKind profession;
  final List<Ingredient> ingredients;
  final int professionLevelRequired;
  final int xpReward;

  /// Which processing profession makes this archetype.
  static ProfessionKind professionFor(ItemArchetype archetype) =>
      switch (archetype) {
        ItemArchetype.oneHandMelee ||
        ItemArchetype.twoHandMelee ||
        ItemArchetype.heavyArmor ||
        ItemArchetype.shield =>
          ProfessionKind.smithing,
        ItemArchetype.leatherArmor || ItemArchetype.ranged =>
          ProfessionKind.tanning,
        ItemArchetype.linenArmor || ItemArchetype.wizard =>
          ProfessionKind.weaving,
        _ => ProfessionKind.alchemy,
      };

  /// The bulk material a processing profession consumes, at grade 1.
  static String materialFor(ProfessionKind profession) {
    final line = GatheringContent.feeds[profession] ?? ProfessionKind.farming;
    return GatheringContent.at(line, 1)?.itemId ?? 'wheat_sheaf';
  }

  /// Item tier at which a catalyst of each grade starts being demanded.
  ///
  /// Nothing below tier 4 needs a rare catch: the early game must be craftable
  /// out of what a new character can actually find, or the profession loop
  /// never starts.
  static int catalystGradeFor(int powerTier) => switch (powerTier) {
        < 4 => 0,
        < 6 => 2,
        < 8 => 3,
        < 10 => 4,
        _ => 5,
      };

  /// Builds the recipe for any craftable item.
  ///
  /// Three parts, and the split is the point:
  ///
  /// * **Bulk** from the paired gathering line, scaling with tier.
  /// * **A catalyst** from tier 4 up, whose *grade* climbs with the item — so
  ///   a T9 piece needs the rare catch, not simply more of the common one.
  ///   Without this a high-tier craft is the same shopping list, only longer.
  /// * **Wood** from tier 3 up. Woodcutting has no processing profession of
  ///   its own, so hafts, frames and looms are what give it a purpose.
  static Recipe? forItem(Item item) {
    if (!item.isEquippable) return null;

    final profession = professionFor(item.archetype);
    final bulkLine =
        GatheringContent.feeds[profession] ?? ProfessionKind.farming;
    final catalystLine =
        GatheringContent.catalystLine[profession] ?? bulkLine;

    // Cost scales with power tier, so a T8 piece is a project rather than a
    // slightly larger shopping list.
    final quantity = 2 + (item.powerTier * item.powerTier) ~/ 4;

    final bulk = GatheringContent.at(bulkLine, 1);
    final catalystGrade = catalystGradeFor(item.powerTier);
    final catalyst = catalystGrade == 0
        ? null
        : GatheringContent.at(catalystLine, catalystGrade);
    final wood = item.powerTier >= 3
        ? GatheringContent.at(GatheringContent.secondaryLine,
            (item.powerTier / 3).floor().clamp(1, GatheredMaterial.maxGrade))
        : null;

    return Recipe(
      output: item,
      profession: profession,
      ingredients: [
        if (bulk != null) Ingredient(bulk.itemId, quantity),
        if (catalyst != null)
          // Deliberately few. A grade-5 catch is a session's luck, so asking
          // for six of them would gate the top tier behind grinding rather
          // than behind finding.
          Ingredient(catalyst.itemId, catalystGrade >= 4 ? 1 : 2),
        if (wood != null) Ingredient(wood.itemId, 1 + item.powerTier ~/ 4),
      ],
      professionLevelRequired: (item.tier - 1) * 5 + 1,
      xpReward: ItemCatalog.budgetForTier(item.powerTier) * 2,
    );
  }
}

/// Upgrading an existing item's enchantment.
///
/// Kept separate from [Recipe] because it consumes an item the player already
/// owns rather than producing one from raw materials, and because the failure
/// mode matters: the design intentionally never destroys the input.
class EnchantRecipe {
  const EnchantRecipe({
    required this.input,
    required this.output,
    required this.essence,
    required this.essenceCount,
    required this.goldCost,
    required this.professionLevelRequired,
  });

  final Item input;
  final Item output;
  final String essence;
  final int essenceCount;
  final int goldCost;
  final int professionLevelRequired;

  static const essenceItemId = 'moonpetal';

  /// Returns null when the item is already at max enchantment.
  static EnchantRecipe? forItem(Item item) {
    if (item.enchant >= Item.maxEnchant) return null;

    final next = ItemCatalog.enchanted(item, item.enchant + 1);
    if (next == null) return null;

    // Each level costs materially more than the last, mirroring the
    // accelerating stat gain — otherwise the last enchant would be the
    // cheapest power in the game.
    final step = item.enchant + 1;

    return EnchantRecipe(
      input: item,
      output: next,
      essence: essenceItemId,
      essenceCount: step * step,
      goldCost: (next.sellValue * 1.5 * step).round(),
      professionLevelRequired: 5 + step * 6,
    );
  }
}
