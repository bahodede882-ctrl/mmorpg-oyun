enum ItemRarity { common, uncommon, rare, epic, legendary }

/// Equipment slots. Split into main/off/two-hand so a greatsword can occupy
/// both hands and correctly displace a sword-and-shield loadout.
enum ItemSlot { mainHand, offHand, twoHand, armor, trinket, consumable, material }

/// What kind of thing an item is. Drives both the generated stat spread and
/// the inventory filters, and is what loot tables roll against.
enum ItemArchetype {
  oneHandMelee,
  twoHandMelee,
  ranged,
  wizard,
  linenArmor,
  leatherArmor,
  heavyArmor,
  shield,
  trinket,
  consumable,
  material,
}

extension ItemArchetypeX on ItemArchetype {
  String get label => switch (this) {
        ItemArchetype.oneHandMelee => 'One-handed',
        ItemArchetype.twoHandMelee => 'Two-handed',
        ItemArchetype.ranged => 'Ranged',
        ItemArchetype.wizard => 'Arcane',
        ItemArchetype.linenArmor => 'Linen',
        ItemArchetype.leatherArmor => 'Leather',
        ItemArchetype.heavyArmor => 'Heavy',
        ItemArchetype.shield => 'Shield',
        ItemArchetype.trinket => 'Trinket',
        ItemArchetype.consumable => 'Consumable',
        ItemArchetype.material => 'Material',
      };

  ItemSlot get slot => switch (this) {
        ItemArchetype.oneHandMelee => ItemSlot.mainHand,
        ItemArchetype.ranged => ItemSlot.mainHand,
        ItemArchetype.wizard => ItemSlot.mainHand,
        ItemArchetype.twoHandMelee => ItemSlot.twoHand,
        ItemArchetype.shield => ItemSlot.offHand,
        ItemArchetype.linenArmor => ItemSlot.armor,
        ItemArchetype.leatherArmor => ItemSlot.armor,
        ItemArchetype.heavyArmor => ItemSlot.armor,
        ItemArchetype.trinket => ItemSlot.trinket,
        ItemArchetype.consumable => ItemSlot.consumable,
        ItemArchetype.material => ItemSlot.material,
      };

  bool get isWeapon => switch (this) {
        ItemArchetype.oneHandMelee ||
        ItemArchetype.twoHandMelee ||
        ItemArchetype.ranged ||
        ItemArchetype.wizard =>
          true,
        _ => false,
      };

  bool get isArmor => switch (this) {
        ItemArchetype.linenArmor ||
        ItemArchetype.leatherArmor ||
        ItemArchetype.heavyArmor ||
        ItemArchetype.shield =>
          true,
        _ => false,
      };
}

class Item {
  const Item({
    required this.id,
    required this.name,
    required this.description,
    required this.rarity,
    required this.archetype,
    this.attackBonus = 0,
    this.defenseBonus = 0,
    this.speedBonus = 0,
    this.hpBonus = 0,
    this.critRating = 0,
    this.sellValue = 1,
    this.levelRequirement = 1,
    this.tier = 1,
    this.enchant = 0,
    this.iconUrl,
  });

  final String id;
  final String name;
  final String description;
  final ItemRarity rarity;
  final ItemArchetype archetype;
  final int attackBonus;
  final int defenseBonus;
  final int speedBonus;
  final int hpBonus;

  /// Feeds the crit-chance curve rather than being a percentage itself, so
  /// crit can be stacked without ever reaching a guaranteed hit.
  final int critRating;

  final int sellValue;
  final int levelRequirement;
  final int tier;

  /// Enchantment level, 0–4. One enchant is worth roughly one tier, which is
  /// what keeps a highly-enchanted low tier from overtaking the progression.
  final int enchant;

  final String? iconUrl;

  static const maxEnchant = 4;

  ItemSlot get slot => archetype.slot;

  /// The item's contribution to power. Tier and enchant are interchangeable
  /// by design: T5.4 and T9.0 sit at the same item level.
  int get itemLevel => (tier + enchant) * 100;

  /// Effective power tier — tier plus enchantment.
  int get powerTier => tier + enchant;

  /// Displayed as Albion-style `T5.2`.
  String get tierLabel => enchant == 0 ? 'T$tier' : 'T$tier.$enchant';

  bool get isEquippable => switch (slot) {
        ItemSlot.consumable || ItemSlot.material => false,
        _ => true,
      };

  bool get isStackable => !isEquippable;

  int get totalStatValue =>
      attackBonus + defenseBonus + speedBonus + (hpBonus ~/ 4) + (critRating ~/ 2);

  bool usableBy(int playerLevel) => playerLevel >= levelRequirement;

  /// Gear gates on item level, not character level — the progression metric
  /// this game is built around.
  bool usableAtItemLevel(int playerItemLevel) =>
      playerItemLevel + 200 >= itemLevel;

  /// True when equipping [this] should force [other] off. Encodes the
  /// two-handed rule: a two-hander claims both hands, and equipping anything
  /// into either hand puts a two-hander away.
  bool displaces(Item other) {
    if (slot == ItemSlot.twoHand) {
      return other.slot == ItemSlot.twoHand ||
          other.slot == ItemSlot.mainHand ||
          other.slot == ItemSlot.offHand;
    }
    if (slot == ItemSlot.mainHand || slot == ItemSlot.offHand) {
      return other.slot == slot || other.slot == ItemSlot.twoHand;
    }
    return other.slot == slot;
  }
}

/// An [Item] as actually held by a player: quantity plus equipped state.
class InventoryEntry {
  const InventoryEntry({
    required this.item,
    required this.quantity,
    this.isEquipped = false,
  });

  final Item item;
  final int quantity;
  final bool isEquipped;

  InventoryEntry copyWith({int? quantity, bool? isEquipped}) => InventoryEntry(
        item: item,
        quantity: quantity ?? this.quantity,
        isEquipped: isEquipped ?? this.isEquipped,
      );
}

/// A weighted drop-table row for a *specific* item. Used for guaranteed and
/// hand-authored drops; the bulk of loot comes from the procedural generator.
class LootDrop {
  const LootDrop({required this.itemId, required this.chance, this.maxQuantity = 1});

  final String itemId;
  final double chance;
  final int maxQuantity;
}
