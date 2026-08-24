/// What a player has to do. Tasks and quests share this shape — the
/// difference is cadence and permanence, not structure.
enum ObjectiveKind { travelRolls, winFights, clearDungeon, gatherItems, craftItems, reachItemLevel }

enum ObjectiveCadence {
  /// Repeats every day; the bread-and-butter loop.
  daily,

  /// Repeats every week, worth more.
  weekly,

  /// One-off story progression.
  story,
}

class ObjectiveReward {
  const ObjectiveReward({this.xp = 0, this.gold = 0, this.itemId, this.itemCount = 1});

  final int xp;
  final int gold;
  final String? itemId;
  final int itemCount;

  String get summary => [
        if (xp > 0) '$xp XP',
        if (gold > 0) '$gold gold',
        if (itemId != null) '$itemCount× item',
      ].join(' · ');
}

/// A definition — the template, not a player's progress against it.
class Objective {
  const Objective({
    required this.id,
    required this.title,
    required this.description,
    required this.kind,
    required this.cadence,
    required this.target,
    required this.reward,
    this.requiresItemLevel = 0,
    this.nextId,
  });

  final String id;
  final String title;
  final String description;
  final ObjectiveKind kind;
  final ObjectiveCadence cadence;
  final int target;
  final ObjectiveReward reward;

  /// Story quests gate on item level rather than character level, matching the
  /// progression model.
  final int requiresItemLevel;

  /// Story chains: the quest unlocked by finishing this one.
  final String? nextId;

  bool get isQuest => cadence == ObjectiveCadence.story;
}

/// A player's progress against an [Objective].
class ObjectiveProgress {
  const ObjectiveProgress({
    required this.objectiveId,
    required this.progress,
    required this.claimed,
    this.periodStart,
  });

  final String objectiveId;
  final int progress;
  final bool claimed;

  /// For repeatable objectives, the period this progress belongs to. Lets a
  /// daily reset without deleting rows.
  final DateTime? periodStart;

  bool isComplete(Objective objective) => progress >= objective.target;

  double fraction(Objective objective) =>
      objective.target == 0 ? 1 : (progress / objective.target).clamp(0.0, 1.0);

  /// True when this row belongs to an earlier day/week and should be reset.
  bool isStale(Objective objective, DateTime now) {
    final start = periodStart;
    if (start == null || objective.cadence == ObjectiveCadence.story) {
      return false;
    }

    return switch (objective.cadence) {
      ObjectiveCadence.daily => now.difference(start).inDays >= 1,
      ObjectiveCadence.weekly => now.difference(start).inDays >= 7,
      ObjectiveCadence.story => false,
    };
  }

  ObjectiveProgress copyWith({int? progress, bool? claimed, DateTime? periodStart}) =>
      ObjectiveProgress(
        objectiveId: objectiveId,
        progress: progress ?? this.progress,
        claimed: claimed ?? this.claimed,
        periodStart: periodStart ?? this.periodStart,
      );
}
