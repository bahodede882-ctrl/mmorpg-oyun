import '../../../core/domain/dice.dart';
import '../../../core/domain/item.dart';
import '../../dungeon/domain/dungeon.dart';
import 'travel_table.dart';
import 'zone.dart';

/// The result of one roll of the travel dice.
///
/// Every encounter carries its *actual* outcome. Nothing here can claim a
/// reward it does not deliver — a common complaint about the genre — because
/// the payload and the message are produced together.
class Encounter {
  const Encounter({
    required this.kind,
    required this.title,
    required this.message,
    required this.roll,
    required this.outcome,
    this.enemy,
    this.gold = 0,
    this.xp = 0,
    this.rollDelta = 0,
    this.items = const [],
    this.resourceItemId,
    this.resourceLevelRequired = 1,
  });

  final EncounterKind kind;
  final String title;
  final String message;

  /// The d20 that produced this. Carried so the feed can show the player the
  /// number their result came from rather than asserting an outcome.
  final DiceRoll roll;

  /// Which band of the travel table [roll] landed in.
  final TravelOutcome outcome;

  /// Present only for [EncounterKind.enemy].
  final Enemy? enemy;

  final int gold;
  final int xp;

  /// Extra rolls lost (hazards force you to backtrack) or regained (a shrine
  /// lets you rest). Chosen over an HP delta deliberately: the game has no
  /// persistent current-HP yet, so an HP change would be a number the player
  /// sees but never actually feels.
  final int rollDelta;

  final List<Item> items;

  /// Present only for [EncounterKind.resource].
  final String? resourceItemId;
  final int resourceLevelRequired;

  bool get hasReward =>
      gold > 0 || xp > 0 || items.isNotEmpty || rollDelta != 0;

  /// A one-line summary of what actually changed, or null when nothing did.
  /// Built from the payload rather than written by hand, so the text and the
  /// effect cannot drift apart.
  String? get rewardSummary {
    final parts = <String>[
      if (xp > 0) '+$xp XP',
      if (gold > 0) '+$gold gold',
      if (rollDelta > 0) '+$rollDelta rolls',
      if (rollDelta < 0) '$rollDelta rolls',
      for (final item in items) item.name,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
