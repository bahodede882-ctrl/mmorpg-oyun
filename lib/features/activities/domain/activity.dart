import '../../../core/domain/item.dart';
import '../../profession/domain/catch_roll.dart';
import '../../profession/domain/profession.dart';

enum ActivityType { fishing, farming, hunting }

extension ActivityTypeX on ActivityType {
  String get label => switch (this) {
        ActivityType.fishing => 'Fishing',
        ActivityType.farming => 'Farming',
        ActivityType.hunting => 'Hunting',
      };

  String get flavour => switch (this) {
        ActivityType.fishing => 'Cast a line in the misted shallows.',
        ActivityType.farming => 'Tend the terraces and wait for the harvest.',
        ActivityType.hunting => 'Track game through the pinewood.',
      };

  /// Energy spent to start a session.
  int get energyCost => switch (this) {
        ActivityType.fishing => 5,
        ActivityType.farming => 3,
        ActivityType.hunting => 8,
      };

  Duration get duration => switch (this) {
        ActivityType.fishing => const Duration(minutes: 10),
        ActivityType.farming => const Duration(minutes: 30),
        ActivityType.hunting => const Duration(minutes: 20),
      };

  int get xpReward => switch (this) {
        ActivityType.fishing => 25,
        ActivityType.farming => 40,
        ActivityType.hunting => 60,
      };

  /// The gathering skill this trains, and whose catch table it rolls on.
  ProfessionKind get profession => switch (this) {
        ActivityType.fishing => ProfessionKind.fishing,
        ActivityType.farming => ProfessionKind.farming,
        ActivityType.hunting => ProfessionKind.hunting,
      };

  /// Independent rolls per session. More casts is a flatter, more reliable
  /// haul; fewer is swingier. Longer sessions get more.
  int get casts => switch (this) {
        ActivityType.fishing => 4,
        ActivityType.farming => 5,
        ActivityType.hunting => 3,
      };
}

/// A gathering session in flight. Progress is derived from wall-clock time
/// against [startedAt], so it keeps running while the app is closed.
class ActivitySession {
  const ActivitySession({
    required this.id,
    required this.type,
    required this.startedAt,
    required this.endsAt,
    this.claimed = false,
  });

  final String id;
  final ActivityType type;
  final DateTime startedAt;
  final DateTime endsAt;
  final bool claimed;

  bool isReady(DateTime now) => !now.isBefore(endsAt);

  Duration remaining(DateTime now) {
    final left = endsAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  double progress(DateTime now) {
    final total = endsAt.difference(startedAt).inSeconds;
    if (total <= 0) return 1;
    final elapsed = now.difference(startedAt).inSeconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }
}

class ActivityReward {
  const ActivityReward({
    required this.xp,
    required this.gold,
    required this.items,
    this.catches = const [],
  });

  final int xp;
  final int gold;
  final List<Item> items;

  /// The individual rolls behind [items], so the summary can show what was
  /// landed and how good it was rather than a flat pile.
  final List<Catch> catches;

  /// The best grade this trip turned up, or 0 for an empty haul.
  int get bestGrade =>
      catches.fold(0, (best, c) => c.grade > best ? c.grade : best);
}
