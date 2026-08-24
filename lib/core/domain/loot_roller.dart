import 'dart:math';

import '../data/game_content.dart';
import 'dice.dart';
import 'item.dart';

/// One row of a resolved drop table, kept so the UI can show *why* something
/// did or did not drop.
class DropResult {
  const DropResult({
    required this.drop,
    required this.roll,
    required this.item,
    required this.quantity,
  });

  final LootDrop drop;

  /// The d100 rolled against [LootDrop.chance].
  final DiceRoll roll;

  /// Null when the roll failed, or when the id has no item definition.
  final Item? item;
  final int quantity;

  bool get succeeded => item != null && quantity > 0;

  /// The number the roll had to beat, as it reads on a d100.
  int get target => (drop.chance * 100).round();
}

/// Rolls drop tables. Separated from combat so dungeons and gathering
/// activities share one definition of "what did I get".
///
/// Each row is a d100 against its chance, rather than a bare `nextDouble()`
/// comparison. The result is identical in distribution and legible on the way
/// out: a gathering trip can tell the player it rolled 87 against 85.
class LootRoller {
  const LootRoller({this.dice = const Dice()});

  final Dice dice;

  List<Item> roll(List<LootDrop> table, Random random) => [
        for (final result in rollDetailed(table, random))
          if (result.succeeded)
            for (var i = 0; i < result.quantity; i++) result.item!,
      ];

  /// Same rolls as [roll], but every row is reported — including the misses.
  List<DropResult> rollDetailed(List<LootDrop> table, Random random) {
    final results = <DropResult>[];

    for (final drop in table) {
      final die = dice.d100(random);
      final item = GameContent.itemById(drop.itemId);

      // Roll at or under the target succeeds, so a chance of 0.85 hits on
      // 1-85 out of 100 — exactly the 85% it claims.
      final hit = die.face <= (drop.chance * 100).round();

      results.add(DropResult(
        drop: drop,
        roll: die,
        item: (hit && item != null) ? item : null,
        quantity: (hit && item != null) ? _quantity(drop, random) : 0,
      ));
    }

    return results;
  }

  /// Quantity is its own die, so a good haul and a lucky haul are separate
  /// events: landing the drop does not also decide how much of it you get.
  int _quantity(LootDrop drop, Random random) =>
      drop.maxQuantity <= 1 ? 1 : dice.roll(drop.maxQuantity, random).face;
}
