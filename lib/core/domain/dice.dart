import 'dart:math';

/// One die result, kept as a value so it can be shown to the player.
///
/// The natural face is preserved alongside the modified total on purpose: the
/// player wants to see "you rolled a 20", and the two crit rules below depend
/// on the *unmodified* face.
class DiceRoll {
  const DiceRoll({
    required this.sides,
    required this.face,
    this.modifier = 0,
  });

  /// The die used, e.g. 20 for a d20.
  final int sides;

  /// What the die actually showed, 1..[sides]. Never adjusted.
  final int face;

  /// Situational adjustment — zone danger, boss bonus, and so on.
  final int modifier;

  /// What the roll counts as after modifiers.
  int get total => face + modifier;

  /// A natural maximum. Always the best possible outcome, whatever the
  /// modifier — so no amount of danger can take the jackpot off the table.
  bool get isCritical => face == sides;

  /// A natural 1. Always the worst outcome, whatever the modifier — so no
  /// amount of luck can make a step completely safe.
  bool get isFumble => face == 1;

  /// How the roll reads in the log: "d20 · 17" or "d20 · 17 (18)" when a
  /// modifier moved it.
  String get label =>
      modifier == 0 ? 'd$sides · $face' : 'd$sides · $face ($total)';

  @override
  String toString() => label;
}

/// Rolls dice. Injected rather than reaching for [Random] directly so every
/// system that produces an outcome can be replayed from a seed in tests.
class Dice {
  const Dice();

  DiceRoll roll(int sides, Random random, {int modifier = 0}) {
    assert(sides > 0, 'a die needs at least one face');
    return DiceRoll(
      sides: sides,
      face: 1 + random.nextInt(sides),
      modifier: modifier,
    );
  }

  DiceRoll d20(Random random, {int modifier = 0}) =>
      roll(20, random, modifier: modifier);

  DiceRoll d100(Random random, {int modifier = 0}) =>
      roll(100, random, modifier: modifier);

  /// Sum of [count] dice, used where a single die swings too hard. Three d6
  /// cluster around 10 instead of being flat like one d18.
  int sum(int count, int sides, Random random) {
    var total = 0;
    for (var i = 0; i < count; i++) {
      total += 1 + random.nextInt(sides);
    }
    return total;
  }
}
