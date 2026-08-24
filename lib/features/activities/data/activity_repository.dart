import 'dart:math';

import '../../../core/data/game_content.dart';
import '../../../core/domain/item.dart';
import '../../../core/domain/loot_roller.dart';
import '../../../core/local/cached_models.dart';
import '../../../core/local/isar_service.dart';
import '../../profession/domain/catch_roll.dart';
import '../domain/activity.dart';

/// Gathering sessions. Timers are wall-clock based off [ActivitySession.endsAt]
/// so progress continues while the app is closed or the device is asleep.
class ActivityRepository {
  ActivityRepository(
    this._isar, {
    this.looter = const LootRoller(),
    this.catcher = const CatchRoller(),
  });

  final IsarService _isar;
  final LootRoller looter;
  final CatchRoller catcher;

  Stream<List<ActivitySession>> watch(String ownerId) {
    return _isar.watchSessions(ownerId).map(
          (rows) => rows.map(_toEntity).toList()
            ..sort((a, b) => a.endsAt.compareTo(b.endsAt)),
        );
  }

  Future<List<ActivitySession>> read(String ownerId) async {
    final rows = await _isar.readSessions(ownerId);
    return rows.map(_toEntity).toList();
  }

  Future<ActivitySession> start({
    required String ownerId,
    required ActivityType type,
    DateTime? now,
  }) async {
    final startedAt = (now ?? DateTime.now()).toUtc();
    final endsAt = startedAt.add(type.duration);
    final id = '${ownerId}_${type.name}_${startedAt.millisecondsSinceEpoch}';

    await _isar.writeSession(
      CachedActivitySession()
        ..sessionId = id
        ..ownerId = ownerId
        ..type = _toStore(type)
        ..startedAt = startedAt
        ..endsAt = endsAt
        ..claimed = false,
    );

    return ActivitySession(id: id, type: type, startedAt: startedAt, endsAt: endsAt);
  }

  /// Claims a finished session. Returns null when it is not ready yet, so the
  /// caller cannot short-circuit the timer by spamming the button.
  /// Claims a finished session.
  ///
  /// [professionLevel] tilts the catch: skill widens the odds of a good grade
  /// rather than unlocking a separate table, so the ladder a novice learns is
  /// the same one a master fishes.
  Future<ActivityReward?> claim(
    ActivitySession session, {
    DateTime? now,
    Random? random,
    int professionLevel = 1,
  }) async {
    final at = (now ?? DateTime.now()).toUtc();
    if (!session.isReady(at)) return null;

    await _isar.markSessionClaimed(session.id);

    final rng = random ?? Random();
    final catches = catcher.rollSession(
      session.type.profession,
      rng,
      professionLevel: professionLevel,
      casts: session.type.casts,
    );

    final items = <Item>[];
    for (final result in catches) {
      final item = GameContent.itemById(result.itemId);
      if (item == null) continue;
      for (var i = 0; i < result.quantity; i++) {
        items.add(item);
      }
    }

    final gold = items.fold<int>(0, (sum, item) => sum + item.sellValue);

    return ActivityReward(
      xp: session.type.xpReward,
      gold: gold,
      items: items,
      catches: catches,
    );
  }

  ActivitySession _toEntity(CachedActivitySession row) => ActivitySession(
        id: row.sessionId,
        type: _fromStore(row.type),
        startedAt: row.startedAt,
        endsAt: row.endsAt,
        claimed: row.claimed,
      );

  static ActivityTypeStore _toStore(ActivityType type) => switch (type) {
        ActivityType.fishing => ActivityTypeStore.fishing,
        ActivityType.farming => ActivityTypeStore.farming,
        ActivityType.hunting => ActivityTypeStore.hunting,
      };

  static ActivityType _fromStore(ActivityTypeStore type) => switch (type) {
        ActivityTypeStore.fishing => ActivityType.fishing,
        ActivityTypeStore.farming => ActivityType.farming,
        ActivityTypeStore.hunting => ActivityType.hunting,
      };
}
