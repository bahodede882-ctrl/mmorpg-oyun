import '../../../core/domain/dice.dart';
import 'zone.dart';

/// The d20 table that decides what one roll of travel turns up.
///
/// A single ladder replaces the old per-zone weight maps. Every outcome sits
/// at a fixed place on the die, ordered worst to best, so the player can learn
/// the table and read a result at a glance — the whole point of rolling in the
/// open rather than hiding a weighted pick.
///
/// ```
///  nat 1   Ambushed off-guard   enemy, and you lose ground
///  2-4     Ambush               enemy
///  5-6     Hazard               you lose ground
///  7-10    Nothing              scenery
/// 11-13    Resource node
/// 14-15    Traveller
/// 16-17    A find               an item
/// 18-19    Shrine               you regain ground
///  nat 20  Treasure             jackpot: doubled purse
/// ```
///
/// Zones shift the roll with [Zone.travelModifier] — the deeper the zone, the
/// worse the odds and the better the loot tier when they land. The two natural
/// results bypass the modifier entirely (see [DiceRoll.isCritical]), so a
/// dangerous road can never remove the jackpot and a safe one can never
/// remove the risk.
enum TravelOutcome {
  ambushSurprised,
  ambush,
  hazard,
  nothing,
  resource,
  traveller,
  find,
  shrine,
  treasure;

  /// Reads [roll] off the table.
  static TravelOutcome forRoll(DiceRoll roll) {
    if (roll.isFumble) return TravelOutcome.ambushSurprised;
    if (roll.isCritical) return TravelOutcome.treasure;

    return switch (roll.total) {
      <= 4 => TravelOutcome.ambush,
      <= 6 => TravelOutcome.hazard,
      <= 10 => TravelOutcome.nothing,
      <= 13 => TravelOutcome.resource,
      <= 15 => TravelOutcome.traveller,
      <= 17 => TravelOutcome.find,
      <= 19 => TravelOutcome.shrine,
      _ => TravelOutcome.treasure,
    };
  }

  /// Shown next to the die so the result reads as a consequence of the roll.
  String get label => switch (this) {
        TravelOutcome.ambushSurprised => 'Caught off guard',
        TravelOutcome.ambush => 'Ambush',
        TravelOutcome.hazard => 'Hazard',
        TravelOutcome.nothing => 'Nothing',
        TravelOutcome.resource => 'Resource',
        TravelOutcome.traveller => 'Traveller',
        TravelOutcome.find => 'A find',
        TravelOutcome.shrine => 'Shrine',
        TravelOutcome.treasure => 'Treasure',
      };

  /// Whether this result is worth celebrating, worth wincing at, or neither.
  /// Used for colour only.
  int get tone => switch (this) {
        TravelOutcome.ambushSurprised || TravelOutcome.ambush => -2,
        TravelOutcome.hazard => -1,
        TravelOutcome.nothing => 0,
        TravelOutcome.resource || TravelOutcome.traveller => 1,
        TravelOutcome.find || TravelOutcome.shrine => 2,
        TravelOutcome.treasure => 3,
      };
}
