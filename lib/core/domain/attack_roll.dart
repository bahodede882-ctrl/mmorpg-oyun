import 'dice.dart';

/// How well a strike landed.
///
/// Five bands rather than three: a roll should be worth reading even when it
/// is not a crit, which is the whole point of putting the die on screen. The
/// two middle bands are new and are what [BattleAction.focus] buys.
enum AttackOutcome { miss, glancing, hit, strong, critical }

extension AttackOutcomeX on AttackOutcome {
  String get label => switch (this) {
        AttackOutcome.miss => 'Miss',
        AttackOutcome.glancing => 'Glancing',
        AttackOutcome.hit => 'Hit',
        AttackOutcome.strong => 'Strong',
        AttackOutcome.critical => 'Critical',
      };

  bool get lands => this != AttackOutcome.miss;
}

/// One attack, resolved on a d20.
///
/// Kept as a value so the log and the on-screen die show the same numbers the
/// engine actually used. Nothing about a strike is decided anywhere else.
class AttackRoll {
  const AttackRoll({
    required this.die,
    required this.damageDie,
    required this.critFrom,
    required this.outcome,
    required this.band,
  });

  /// Decides whether the blow lands, and whether it crits.
  final DiceRoll die;

  /// Decides how hard it lands.
  ///
  /// A second die rather than a band read off the first. Reading the band off
  /// the attack die tied it to the speed gap: a slow build *misses* on the
  /// low faces where a fast one merely glances, so the band's average silently
  /// differed per build and handed the slowest build in the game a matchup it
  /// could not lose. Measured at 0.65 before this was separated.
  final DiceRoll damageDie;

  /// Lowest *natural* face that crits. Derived from crit rating, so a heavy
  /// crit build widens the band rather than rolling a second hidden check.
  final int critFrom;

  /// What the player is shown. Crit wins over the band, because "critical"
  /// is the more interesting fact about the roll.
  final AttackOutcome outcome;

  /// What the damage uses. Never [AttackOutcome.critical].
  ///
  /// Band and crit are deliberately orthogonal. Folding crit into the band
  /// made a high crit rating *eat* the strong band, so a crit build's ordinary
  /// hits quietly got weaker as its rating rose -- measured, then fixed.
  final AttackOutcome band;

  /// A strike misses on a total of 1 or less. Speed and action are modifiers
  /// on the roll rather than moving targets, so the player reads one number
  /// and knows how it went.
  static const hitFrom = 2;

  /// Top of the glancing band, and bottom of the strong band.
  static const glancingUpTo = 5;
  static const strongFrom = 15;

  bool get isMiss => outcome == AttackOutcome.miss;
  bool get isCritical => outcome == AttackOutcome.critical;
  bool get isStrong => outcome == AttackOutcome.strong;

  /// How the roll reads: "14" at parity, "14 − 3 = 11" when speed moved it.
  String get label {
    if (die.modifier == 0) return '${die.face}';
    final sign = die.modifier > 0 ? '+' : '−';
    return '${die.face} $sign ${die.modifier.abs()} = ${die.total}';
  }

  /// What the roll needed, for the line under the die.
  String get requirement => switch (outcome) {
        AttackOutcome.critical => 'crit on $critFrom+',
        AttackOutcome.strong => 'strong on $strongFrom+',
        AttackOutcome.glancing => 'glancing under ${glancingUpTo + 1}',
        _ => 'hit on $hitFrom+',
      };
}
