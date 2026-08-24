import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/objectives/data/objective_content.dart';
import '../../features/objectives/domain/objective.dart';
import '../../features/profession/domain/profession.dart';
import '../di/service_locator.dart';
import '../local/cached_models.dart';
import '../local/isar_service.dart';
import 'app_providers.dart';

final isarServiceProvider = Provider<IsarService>((ref) => sl<IsarService>());

// --- Professions -----------------------------------------------------------

/// Every profession, including ones the player has not touched (level 1),
/// so the screen shows the full skill list rather than only what exists.
final professionsProvider =
    StreamProvider<Map<ProfessionKind, ProfessionProgress>>((ref) {
  final playerId = ref.watch(currentPlayerIdProvider);
  if (playerId == null) {
    return Stream.value({
      for (final kind in ProfessionKind.values)
        kind: ProfessionProgress(kind: kind, xp: 0),
    });
  }

  return ref.watch(isarServiceProvider).watchProfessions(playerId).map((rows) {
    final byKind = {for (final row in rows) row.kind: row.xp};
    return {
      for (final kind in ProfessionKind.values)
        kind: ProfessionProgress(kind: kind, xp: byKind[kind.name] ?? 0),
    };
  });
});

class ProfessionController {
  const ProfessionController(this._isar, this._playerId);

  final IsarService _isar;
  final String? _playerId;

  Future<void> grantXp(ProfessionKind kind, int xp) async {
    final id = _playerId;
    if (id == null || xp <= 0) return;
    await _isar.addProfessionXp(id, kind.name, xp);
  }
}

final professionControllerProvider = Provider<ProfessionController>((ref) {
  return ProfessionController(
    ref.watch(isarServiceProvider),
    ref.watch(currentPlayerIdProvider),
  );
});

// --- Objectives ------------------------------------------------------------

/// Start of the current period for a cadence, used to reset dailies/weeklies
/// by comparison rather than by a scheduled job.
DateTime periodStartFor(ObjectiveCadence cadence, DateTime now) {
  final day = DateTime.utc(now.year, now.month, now.day);
  return switch (cadence) {
    ObjectiveCadence.daily => day,
    ObjectiveCadence.weekly => day.subtract(Duration(days: day.weekday - 1)),
    ObjectiveCadence.story => DateTime.utc(2000),
  };
}

/// Objective definitions paired with the player's progress.
class ObjectiveState {
  const ObjectiveState({required this.objective, required this.progress});

  final Objective objective;
  final ObjectiveProgress progress;

  bool get isComplete => progress.isComplete(objective);
  bool get isClaimable => isComplete && !progress.claimed;
  double get fraction => progress.fraction(objective);
}

final objectivesProvider = StreamProvider<List<ObjectiveState>>((ref) {
  final playerId = ref.watch(currentPlayerIdProvider);

  ObjectiveState pair(Objective objective, Map<String, CachedObjective> rows) {
    final row = rows[objective.id];
    final now = DateTime.now().toUtc();
    final periodStart = periodStartFor(objective.cadence, now);

    // A row from a previous period reads as zero rather than being mutated
    // here — the write happens when progress is next made.
    final stale = row?.periodStart != null &&
        row!.periodStart!.isBefore(periodStart) &&
        objective.cadence != ObjectiveCadence.story;

    return ObjectiveState(
      objective: objective,
      progress: ObjectiveProgress(
        objectiveId: objective.id,
        progress: (stale || row == null) ? 0 : row.progress,
        claimed: (stale || row == null) ? false : row.claimed,
        periodStart: row?.periodStart,
      ),
    );
  }

  if (playerId == null) {
    return Stream.value(
      [for (final o in ObjectiveContent.all) pair(o, const {})],
    );
  }

  return ref.watch(isarServiceProvider).watchObjectives(playerId).map((rows) {
    final byId = {for (final row in rows) row.objectiveId: row};
    return [for (final o in ObjectiveContent.all) pair(o, byId)];
  });
});

final tasksProvider = Provider<List<ObjectiveState>>((ref) {
  final all = ref.watch(objectivesProvider).value ?? const [];
  return all.where((s) => !s.objective.isQuest).toList();
});

final questsProvider = Provider<List<ObjectiveState>>((ref) {
  final all = ref.watch(objectivesProvider).value ?? const [];
  return all.where((s) => s.objective.isQuest).toList();
});

/// Advances every objective that tracks [kind].
///
/// Call sites report *what happened* (a fight was won, 3 items gathered) and
/// this decides which tasks and quests care — so adding an objective never
/// means touching gameplay code.
class ObjectiveController {
  const ObjectiveController(this._isar, this._playerId);

  final IsarService _isar;
  final String? _playerId;

  Future<void> record(
    ObjectiveKind kind,
    int amount, {
    bool absolute = false,
    int playerItemLevel = 0,
  }) async {
    final id = _playerId;
    if (id == null || amount <= 0) return;

    final now = DateTime.now().toUtc();
    for (final objective in ObjectiveContent.all) {
      if (objective.kind != kind) continue;

      // A quest still behind its gate does not bank progress. Without this a
      // player who clears dungeons at item level 50 finds the item-level-250
      // quest already complete the moment it unlocks, and the story chain
      // collapses into a single item-level check.
      if (objective.requiresItemLevel > playerItemLevel) continue;
      await _isar.advanceObjective(
        id,
        objective.id,
        amount,
        periodStart: periodStartFor(objective.cadence, now),
        absolute: absolute,
      );
    }
  }

  Future<void> claim(String objectiveId) async {
    final id = _playerId;
    if (id == null) return;
    await _isar.claimObjective(id, objectiveId);
  }
}

final objectiveControllerProvider = Provider<ObjectiveController>((ref) {
  return ObjectiveController(
    ref.watch(isarServiceProvider),
    ref.watch(currentPlayerIdProvider),
  );
});
