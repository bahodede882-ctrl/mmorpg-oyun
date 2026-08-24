import 'dart:math';

import '../domain/item.dart';

/// Procedurally builds the equipment catalog from base types × tiers.
///
/// Writing ~1000 items as literals would be unmaintainable and impossible to
/// keep balanced; deriving them from one stat formula means the whole curve
/// can be retuned in a single place, and `test/item_catalog_test.dart` can
/// assert properties (monotonic stats, unique ids, correct counts) across
/// every item rather than spot-checking a handful.
///
/// Ids are stable and deterministic (`<archetype>_<base>_t<tier>`), so a saved
/// inventory keeps resolving across builds as long as base lists only grow.
class ItemCatalog {
  const ItemCatalog._();

  static const tiers = 10;

  /// Display prefix per tier. Also drives rarity.
  static const tierNames = <String>[
    'Rusted', 'Worn', 'Iron', 'Steel', 'Fine',
    'Tempered', 'Runed', 'Ancient', 'Astral', 'Godforged',
  ];

  static const _oneHandBases = <String>[
    'Sword', 'Axe', 'Mace', 'Dagger', 'Shortsword',
    'Sabre', 'Cleaver', 'Rapier', 'Hatchet', 'Club',
    'Flail', 'Warpick', 'Falchion', 'Scimitar', 'Gladius',
    'Kukri', 'Cudgel', 'Dirk', 'Baton', 'Handaxe',
  ];

  static const _twoHandBases = <String>[
    'Greatsword', 'Warhammer', 'Battleaxe', 'Halberd', 'Maul',
    'Glaive', 'Claymore', 'Poleaxe', 'Scythe', 'Zweihander',
    'Greataxe', 'Pike', 'Lance', 'Bardiche', 'Longspear',
    'Ranseur', 'Voulge', 'Sledge', 'Greatmace', 'Warscythe',
  ];

  static const _rangedBases = <String>[
    'Shortbow', 'Longbow', 'Recurve Bow', 'Crossbow', 'Arbalest',
    'Hand Crossbow', 'Repeater', 'Sling', 'Hunting Bow', 'Composite Bow',
    'Heavy Crossbow', 'Warbow',
  ];

  static const _wizardBases = <String>[
    'Staff', 'Wand', 'Rod', 'Scepter', 'Orb',
    'Grimoire', 'Talisman', 'Focus', 'Cane', 'Codex',
    'Sigil', 'Censer',
  ];

  static const _linenBases = <String>[
    'Robe', 'Vestment', 'Habit', 'Cassock', 'Shroud',
    'Raiment', 'Mantle', 'Frock', 'Shift', 'Cowl',
  ];

  static const _leatherBases = <String>[
    'Jerkin', 'Vest', 'Tunic', 'Brigandine', 'Hide Armor',
    'Harness', 'Doublet', 'Coat', 'Wrap', 'Jack',
  ];

  static const _heavyBases = <String>[
    'Plate', 'Hauberk', 'Breastplate', 'Cuirass', 'Scalemail',
    'Lamellar', 'Aegis', 'Bulwark', 'Carapace', 'Panoply',
  ];

  static const _shieldBases = <String>[
    'Buckler', 'Kite Shield', 'Tower Shield', 'Targe', 'Heater Shield',
    'Pavise', 'Roundshield', 'Wardshield',
  ];

  static const _basesByArchetype = <ItemArchetype, List<String>>{
    ItemArchetype.oneHandMelee: _oneHandBases,
    ItemArchetype.twoHandMelee: _twoHandBases,
    ItemArchetype.ranged: _rangedBases,
    ItemArchetype.wizard: _wizardBases,
    ItemArchetype.linenArmor: _linenBases,
    ItemArchetype.leatherArmor: _leatherBases,
    ItemArchetype.heavyArmor: _heavyBases,
    ItemArchetype.shield: _shieldBases,
  };

  /// How each archetype spends its tier stat budget. Negative speed on heavy
  /// armor and two-handers is what makes the categories play differently
  /// rather than just being reskins.
  /// Each archetype spends the same budget differently. This is the whole
  /// basis of a classless game: your build is what you wear, so heavy+two-hand
  /// must be a genuinely different (not weaker) proposition to leather+ranged.
  ///
  /// Negative speed on heavy armor and two-handers, and the crit split, are
  /// what stop every spread collapsing into "more damage".
  static const _spread = <ItemArchetype, _StatSpread>{
    ItemArchetype.oneHandMelee: _StatSpread(
        attack: 0.52, defense: 0.05, speed: 0.18, hp: 0.15, crit: 0.20),
    ItemArchetype.twoHandMelee: _StatSpread(
        attack: 0.86, defense: 0.05, speed: -0.12, hp: 0.20, crit: 0.06),
    ItemArchetype.ranged: _StatSpread(
        attack: 0.50, defense: 0.00, speed: 0.30, hp: 0.05, crit: 0.36),
    ItemArchetype.wizard: _StatSpread(
        attack: 0.64, defense: 0.00, speed: 0.22, hp: 0.05, crit: 0.22),
    ItemArchetype.linenArmor: _StatSpread(
        attack: 0.16, defense: 0.30, speed: 0.20, hp: 0.28, crit: 0.16),
    ItemArchetype.leatherArmor: _StatSpread(
        attack: 0.05, defense: 0.44, speed: 0.14, hp: 0.28, crit: 0.22),
    ItemArchetype.heavyArmor: _StatSpread(
        attack: 0.00, defense: 0.72, speed: -0.16, hp: 0.46, crit: 0.00),
    ItemArchetype.shield: _StatSpread(
        attack: 0.00, defense: 0.60, speed: -0.08, hp: 0.35, crit: 0.00),
  };

  /// Total stat points available at an effective power tier.
  ///
  /// Super-linear, so each step is a real jump rather than a rounding
  /// difference. Crucially this takes *power tier* (tier + enchant), which is
  /// what makes one enchantment worth one tier: T5.2 and T7.0 land on the same
  /// budget. Without that equivalence a cheap low-tier item could be enchanted
  /// past expensive high-tier gear and the whole progression would invert.
  static int budgetForTier(int powerTier) => (4 * pow(powerTier, 1.45)).round();

  /// A two-handed weapon occupies the main *and* off hand, so it is paid two
  /// slots' worth of budget. Without this a one-hander plus shield simply gets
  /// more total stats for the same slots and two-handers become dead content
  /// (measured: a 0.07 win rate before this was applied).
  ///
  /// Below 2.0 because consolidating everything into one item is itself worth
  /// something — one drop to find, one item to enchant.
  static const twoHandBudgetMultiplier = 1.50;

  /// Multiplier an enchantment applies to a base item's stats. Exposed for the
  /// crafting UI and for tests that assert the growth curve.
  static double enchantMultiplier(int tier, int enchant) {
    if (enchant <= 0) return 1;
    return budgetForTier(tier + enchant) / budgetForTier(tier);
  }

  static ItemRarity rarityForTier(int tier) => switch (tier) {
        <= 2 => ItemRarity.common,
        <= 4 => ItemRarity.uncommon,
        <= 6 => ItemRarity.rare,
        <= 8 => ItemRarity.epic,
        _ => ItemRarity.legendary,
      };

  static int levelForTier(int tier) => tier == 1 ? 1 : (tier - 1) * 5;

  static String _slug(String base) =>
      base.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');

  /// Builds every generated item. Called once and cached by [GameContent].
  static Map<String, Item> build() {
    final catalog = <String, Item>{};

    for (final entry in _basesByArchetype.entries) {
      final archetype = entry.key;
      final spread = _spread[archetype]!;

      for (final base in entry.value) {
        for (var tier = 1; tier <= tiers; tier++) {
          final item = _make(archetype, base, tier, spread);
          catalog[item.id] = item;
        }
      }
    }

    return catalog;
  }

  static Item _make(
    ItemArchetype archetype,
    String base,
    int tier,
    _StatSpread spread, {
    int enchant = 0,
  }) {
    // Budget is driven by power tier, so enchanting genuinely advances the
    // item rather than applying a cosmetic multiplier on top of its tier.
    final powerTier = tier + enchant;
    final slotBudget = archetype.slot == ItemSlot.twoHand
        ? twoHandBudgetMultiplier
        : 1.0;
    final budget = (budgetForTier(powerTier) * slotBudget).round();

    final id = enchant == 0
        ? '${_slug(archetype.name)}_${_slug(base)}_t$tier'
        : '${_slug(archetype.name)}_${_slug(base)}_t${tier}_e$enchant';

    // Speed is disproportionately strong in the combat model (it drives turn
    // order and dodge), so it gets a fraction of a normal stat point. Crit is
    // a rating fed into a diminishing curve, so it can be granted generously.
    final attack = (budget * spread.attack).round();
    final defense = (budget * spread.defense).round();
    final speed = (budget * spread.speed * 0.45).round();
    final hp = (budget * spread.hp * 4).round();
    final crit = (budget * spread.crit * 2.0).round();

    // Rarity reflects total power, so an enchanted item reads as the rarity
    // its stats actually justify.
    final rarity = rarityForTier(powerTier.clamp(1, tiers));

    final name = enchant == 0
        ? '${tierNames[tier - 1]} $base'
        : '${tierNames[tier - 1]} $base +$enchant';

    return Item(
      id: id,
      name: name,
      description: _describe(archetype, tier),
      rarity: rarity,
      archetype: archetype,
      attackBonus: attack,
      defenseBonus: defense,
      speedBonus: speed,
      hpBonus: hp,
      critRating: crit,
      // Enchanting compounds value faster than stats: the material cost of
      // reaching .4 should be felt in the market price.
      sellValue: ((budget * 1.6) * (1 + enchant * 0.5)).round() +
          (rarity.index * 12),
      levelRequirement: levelForTier(tier),
      tier: tier,
      enchant: enchant,
    );
  }

  /// Produces the enchanted variant of a base item.
  ///
  /// Variants are derived on demand rather than pre-generated: 1,020 bases ×
  /// 5 enchant levels would be 5,100 rows to hold in memory for no benefit,
  /// and ids stay parseable so a stored inventory can always be resolved.
  static Item? enchanted(Item base, int enchant) {
    if (enchant < 0 || enchant > Item.maxEnchant) return null;
    if (enchant == 0) return base;

    final spread = _spread[base.archetype];
    final bases = _basesByArchetype[base.archetype];
    if (spread == null || bases == null) return null;

    // Recover the base name from the id so the variant keeps its identity.
    final baseName = bases.firstWhere(
      (b) => base.id.contains('_${_slug(b)}_'),
      orElse: () => '',
    );
    if (baseName.isEmpty) return null;

    return _make(base.archetype, baseName, base.tier, spread, enchant: enchant);
  }

  static String _describe(ItemArchetype archetype, int tier) {
    final quality = switch (tier) {
      <= 2 => 'Scavenged and barely serviceable.',
      <= 4 => 'Honest work from a village forge.',
      <= 6 => 'Balanced, well-kept, and clearly loved.',
      <= 8 => 'Older than the kingdom that names it.',
      _ => 'It hums when you are not listening.',
    };

    final flavour = switch (archetype) {
      ItemArchetype.oneHandMelee => 'Quick in the hand.',
      ItemArchetype.twoHandMelee => 'Slow to bring around, ruinous on arrival.',
      ItemArchetype.ranged => 'Ends fights before they start.',
      ItemArchetype.wizard => 'The air bends around it.',
      ItemArchetype.linenArmor => 'Light enough to forget you are wearing it.',
      ItemArchetype.leatherArmor => 'Supple, quiet, and stubbornly tough.',
      ItemArchetype.heavyArmor => 'You will feel every step. So will they.',
      ItemArchetype.shield => 'Between you and the next mistake.',
      _ => '',
    };

    return '$quality $flavour';
  }

  /// Counts per archetype, used by tests and the inventory header.
  static Map<ItemArchetype, int> get countsByArchetype => {
        for (final e in _basesByArchetype.entries) e.key: e.value.length * tiers,
      };
}

class _StatSpread {
  const _StatSpread({
    required this.attack,
    required this.defense,
    required this.speed,
    required this.hp,
    this.crit = 0,
  });

  final double attack;
  final double defense;
  final double speed;
  final double hp;
  final double crit;
}
