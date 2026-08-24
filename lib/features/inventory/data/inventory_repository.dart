import '../../../core/data/game_content.dart';
import '../../../core/domain/item.dart';
import '../../../core/local/isar_service.dart';

/// Inventory lives in Isar as the working copy. Item *definitions* come from
/// [GameContent]; this repository only tracks quantities and equipped state.
class InventoryRepository {
  InventoryRepository(this._isar);

  final IsarService _isar;

  Stream<List<InventoryEntry>> watch(String ownerId) {
    return _isar.watchInventory(ownerId).map((rows) {
      final entries = <InventoryEntry>[];
      for (final row in rows) {
        final item = GameContent.itemById(row.itemId);
        if (item == null) continue;
        entries.add(
          InventoryEntry(
            item: item,
            quantity: row.quantity,
            isEquipped: row.isEquipped,
          ),
        );
      }

      entries.sort((a, b) {
        final byRarity = b.item.rarity.index.compareTo(a.item.rarity.index);
        return byRarity != 0 ? byRarity : a.item.name.compareTo(b.item.name);
      });

      return entries;
    });
  }

  Future<List<InventoryEntry>> read(String ownerId) async {
    final rows = await _isar.readInventory(ownerId);
    final entries = <InventoryEntry>[];
    for (final row in rows) {
      final item = GameContent.itemById(row.itemId);
      if (item == null) continue;
      entries.add(
        InventoryEntry(
          item: item,
          quantity: row.quantity,
          isEquipped: row.isEquipped,
        ),
      );
    }
    return entries;
  }

  Future<void> addAll(String ownerId, List<Item> items) async {
    // Collapse duplicates so a 3x drop is one write, not three.
    final counts = <String, int>{};
    for (final item in items) {
      counts.update(item.id, (n) => n + 1, ifAbsent: () => 1);
    }
    for (final entry in counts.entries) {
      await _isar.addItem(ownerId, entry.key, entry.value);
    }
  }

  Future<bool> consume(String ownerId, String itemId, {int quantity = 1}) {
    return _isar.removeItem(ownerId, itemId, quantity);
  }

  /// Equips [item], displacing whatever it conflicts with.
  ///
  /// Conflicts are computed from what the player currently has equipped — not
  /// by scanning the whole catalog — so this stays O(equipped) even with a
  /// thousand item definitions.
  Future<void> equip(String ownerId, Item item) async {
    final held = await read(ownerId);
    final displaced = <String>{
      for (final entry in held)
        if (entry.isEquipped && item.displaces(entry.item)) entry.item.id,
    };

    await _isar.setEquipped(ownerId, item.id, true, displacedItemIds: displaced);
  }

  Future<void> unequip(String ownerId, Item item) async {
    await _isar.setEquipped(ownerId, item.id, false);
  }

  /// Sells a stack and returns the gold earned, or null if the player did not
  /// hold enough of it.
  Future<int?> sell(String ownerId, Item item, int quantity) async {
    final removed = await _isar.removeItem(ownerId, item.id, quantity);
    if (!removed) return null;
    return item.sellValue * quantity;
  }
}

/// Aggregated stat bonuses from everything currently equipped, plus the
/// derived item level that drives progression.
class EquippedStats {
  const EquippedStats({
    required this.attack,
    required this.defense,
    required this.speed,
    required this.hp,
    required this.critRating,
    required this.itemLevel,
  });

  final int attack;
  final int defense;
  final int speed;
  final int hp;
  final int critRating;

  /// Average item level across gear slots. Empty slots count as zero, so
  /// showing up half-geared is a real power loss rather than a free pass.
  final int itemLevel;

  static const zero = EquippedStats(
    attack: 0,
    defense: 0,
    speed: 0,
    hp: 0,
    critRating: 0,
    itemLevel: 0,
  );

  /// Gear slots that count toward item level. A two-hander fills the weapon
  /// and off-hand slots at once, so it is weighted double rather than
  /// penalising the player for not carrying a shield.
  static const _slotWeight = <ItemSlot, int>{
    ItemSlot.mainHand: 1,
    ItemSlot.offHand: 1,
    ItemSlot.twoHand: 2,
    ItemSlot.armor: 1,
    ItemSlot.trinket: 1,
  };

  static const totalSlotWeight = 4;

  static EquippedStats from(Iterable<InventoryEntry> entries) {
    var attack = 0, defense = 0, speed = 0, hp = 0, crit = 0;
    var weightedItemLevel = 0;

    for (final entry in entries) {
      if (!entry.isEquipped) continue;

      final item = entry.item;
      attack += item.attackBonus;
      defense += item.defenseBonus;
      speed += item.speedBonus;
      hp += item.hpBonus;
      crit += item.critRating;

      weightedItemLevel += item.itemLevel * (_slotWeight[item.slot] ?? 0);
    }

    return EquippedStats(
      attack: attack,
      defense: defense,
      speed: speed,
      hp: hp,
      critRating: crit,
      itemLevel: weightedItemLevel ~/ totalSlotWeight,
    );
  }
}
