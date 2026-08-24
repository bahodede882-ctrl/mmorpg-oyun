import 'dart:math';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/player.dart';
import 'cached_models.dart';

/// Owns the Isar instance and all local-cache reads/writes.
///
/// Isar is the cache and the offline buffer — never the source of truth.
/// Supabase remains the system of record; this exists so the app opens
/// instantly and so actions taken offline are not lost.
///
/// The database is opened lazily: the constructor takes a Future and every
/// method awaits it. That keeps app startup off the disk, and means code
/// paths that never touch local state (the login screen, for instance) do not
/// require a native Isar binary at all.
class IsarService {
  IsarService(this._isarFuture);

  final Future<Isar> _isarFuture;

  /// Single source of truth for the schema set.
  ///
  /// Tests open their own Isar instance; keeping the list here stops the two
  /// drifting apart, which otherwise surfaces as a confusing
  /// "Missing TypeSchema in Isar.open" the first time a new collection is used.
  static const schemas = [
    CachedPlayerSchema,
    CachedInventoryEntrySchema,
    PendingActionSchema,
    CachedActivitySessionSchema,
    CachedItemDefinitionSchema,
    CachedProfessionSchema,
    CachedObjectiveSchema,
  ];

  static Future<Isar> open() async {
    final dir = await getApplicationDocumentsDirectory();
    return Isar.open(schemas, directory: dir.path);
  }

  // --- Professions --------------------------------------------------------

  Stream<List<CachedProfession>> watchProfessions(String ownerId) async* {
    final isar = await _isarFuture;
    yield* isar.cachedProfessions
        .filter()
        .ownerIdEqualTo(ownerId)
        .watch(fireImmediately: true);
  }

  Future<void> addProfessionXp(String ownerId, String kind, int xp) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      final key = CachedProfession.buildKey(ownerId, kind);
      final row =
          await isar.cachedProfessions.filter().keyEqualTo(key).findFirst();

      if (row == null) {
        await isar.cachedProfessions.put(CachedProfession()
          ..key = key
          ..ownerId = ownerId
          ..kind = kind
          ..xp = xp);
        return;
      }

      row.xp += xp;
      await isar.cachedProfessions.put(row);
    });
  }

  // --- Objectives ---------------------------------------------------------

  Stream<List<CachedObjective>> watchObjectives(String ownerId) async* {
    final isar = await _isarFuture;
    yield* isar.cachedObjectives
        .filter()
        .ownerIdEqualTo(ownerId)
        .watch(fireImmediately: true);
  }

  Future<void> writeObjective(CachedObjective objective) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      await isar.cachedObjectives.put(objective);
    });
  }

  /// Advances an objective, creating the row on first progress and resetting
  /// it when the period has rolled over.
  Future<void> advanceObjective(
    String ownerId,
    String objectiveId,
    int amount, {
    required DateTime periodStart,
    bool absolute = false,
  }) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      final key = CachedObjective.buildKey(ownerId, objectiveId);
      final row =
          await isar.cachedObjectives.filter().keyEqualTo(key).findFirst();

      if (row == null) {
        await isar.cachedObjectives.put(CachedObjective()
          ..key = key
          ..ownerId = ownerId
          ..objectiveId = objectiveId
          ..progress = amount
          ..claimed = false
          ..periodStart = periodStart);
        return;
      }

      // A new period wipes the slate, including the claim.
      if (row.periodStart == null || row.periodStart!.isBefore(periodStart)) {
        row.progress = amount;
        row.claimed = false;
        row.periodStart = periodStart;
      } else {
        // `absolute` is for metrics that are a level rather than a tally, like
        // item level, where the highest value seen is what counts. Taking the
        // max rather than overwriting matters: swapping to a lower-level piece
        // must not un-complete a story quest the player has already claimed.
        row.progress =
            absolute ? max(row.progress, amount) : row.progress + amount;
      }

      await isar.cachedObjectives.put(row);
    });
  }

  Future<void> claimObjective(String ownerId, String objectiveId) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      final key = CachedObjective.buildKey(ownerId, objectiveId);
      final row =
          await isar.cachedObjectives.filter().keyEqualTo(key).findFirst();
      if (row == null) return;
      row.claimed = true;
      await isar.cachedObjectives.put(row);
    });
  }

  // --- Player cache -------------------------------------------------------

  Future<Player?> readPlayer(String playerId) async {
    final isar = await _isarFuture;
    final row =
        await isar.cachedPlayers.filter().playerIdEqualTo(playerId).findFirst();
    return row?.toEntity();
  }

  Future<void> writePlayer(Player player) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      await isar.cachedPlayers.put(CachedPlayer.fromEntity(player));
    });
  }

  /// Emits whenever the cached player row changes, so UI can bind to local
  /// state and stay correct regardless of which layer wrote it.
  ///
  /// `fireImmediately` is required, not cosmetic: opening Isar is async, so a
  /// concurrent first-run write can land before this subscribes. Without an
  /// immediate emission of current state that change event is missed and the
  /// stream would sit on a stale null forever.
  Stream<Player?> watchPlayer(String playerId) async* {
    final isar = await _isarFuture;
    yield* isar.cachedPlayers
        .filter()
        .playerIdEqualTo(playerId)
        .watch(fireImmediately: true)
        .map((rows) => rows.isEmpty ? null : rows.first.toEntity());
  }

  // --- Inventory ----------------------------------------------------------

  Future<List<CachedInventoryEntry>> readInventory(String ownerId) async {
    final isar = await _isarFuture;
    return isar.cachedInventoryEntrys.filter().ownerIdEqualTo(ownerId).findAll();
  }

  Stream<List<CachedInventoryEntry>> watchInventory(String ownerId) async* {
    final isar = await _isarFuture;
    yield* isar.cachedInventoryEntrys
        .filter()
        .ownerIdEqualTo(ownerId)
        .watch(fireImmediately: true);
  }

  /// Adds [quantity] of an item, merging into an existing stack if present.
  Future<void> addItem(String ownerId, String itemId, int quantity) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      final key = CachedInventoryEntry.buildKey(ownerId, itemId);
      final existing =
          await isar.cachedInventoryEntrys.filter().keyEqualTo(key).findFirst();

      if (existing != null) {
        existing.quantity += quantity;
        await isar.cachedInventoryEntrys.put(existing);
        return;
      }

      await isar.cachedInventoryEntrys.put(
        CachedInventoryEntry()
          ..key = key
          ..ownerId = ownerId
          ..itemId = itemId
          ..quantity = quantity
          ..isEquipped = false,
      );
    });
  }

  /// Removes [quantity], deleting the row when the stack empties.
  /// Returns false when the player did not have enough to remove.
  Future<bool> removeItem(String ownerId, String itemId, int quantity) async {
    final isar = await _isarFuture;
    return isar.writeTxn(() async {
      final key = CachedInventoryEntry.buildKey(ownerId, itemId);
      final existing =
          await isar.cachedInventoryEntrys.filter().keyEqualTo(key).findFirst();

      if (existing == null || existing.quantity < quantity) return false;

      if (existing.quantity == quantity) {
        await isar.cachedInventoryEntrys.delete(existing.isarId);
        return true;
      }

      existing.quantity -= quantity;
      await isar.cachedInventoryEntrys.put(existing);
      return true;
    });
  }

  /// Sets equipped state for one item, unequipping [displacedItemIds] in the
  /// same transaction.
  ///
  /// Which items conflict is a game rule (a two-hander claims both hands), so
  /// it is decided by the repository — this layer only applies the result
  /// atomically, so a crash mid-swap cannot leave two weapons equipped.
  Future<void> setEquipped(
    String ownerId,
    String itemId,
    bool equipped, {
    Set<String> displacedItemIds = const {},
  }) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      for (final displacedId in displacedItemIds) {
        if (displacedId == itemId) continue;
        final row = await isar.cachedInventoryEntrys
            .filter()
            .keyEqualTo(CachedInventoryEntry.buildKey(ownerId, displacedId))
            .findFirst();
        if (row == null || !row.isEquipped) continue;
        row.isEquipped = false;
        await isar.cachedInventoryEntrys.put(row);
      }

      final key = CachedInventoryEntry.buildKey(ownerId, itemId);
      final target =
          await isar.cachedInventoryEntrys.filter().keyEqualTo(key).findFirst();
      if (target == null) return;

      target.isEquipped = equipped;
      await isar.cachedInventoryEntrys.put(target);
    });
  }

  // --- Activity sessions --------------------------------------------------

  Future<List<CachedActivitySession>> readSessions(String ownerId) async {
    final isar = await _isarFuture;
    return isar.cachedActivitySessions
        .filter()
        .ownerIdEqualTo(ownerId)
        .and()
        .claimedEqualTo(false)
        .findAll();
  }

  Stream<List<CachedActivitySession>> watchSessions(String ownerId) async* {
    final isar = await _isarFuture;
    yield* isar.cachedActivitySessions
        .filter()
        .ownerIdEqualTo(ownerId)
        .and()
        .claimedEqualTo(false)
        .watch(fireImmediately: true);
  }

  Future<void> writeSession(CachedActivitySession session) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      await isar.cachedActivitySessions.put(session);
    });
  }

  Future<void> markSessionClaimed(String sessionId) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      final row = await isar.cachedActivitySessions
          .filter()
          .sessionIdEqualTo(sessionId)
          .findFirst();
      if (row == null) return;
      row.claimed = true;
      await isar.cachedActivitySessions.put(row);
    });
  }

  // --- Offline action queue ----------------------------------------------

  Future<void> queueAction(String actionType, String payload) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      await isar.pendingActions.put(
        PendingAction()
          ..actionType = actionType
          ..payload = payload
          ..queuedAt = DateTime.now().toUtc()
          ..attempts = 0,
      );
    });
  }

  Future<List<PendingAction>> pendingActions() async {
    final isar = await _isarFuture;
    return isar.pendingActions.where().sortByQueuedAt().findAll();
  }

  Future<void> clearAction(int isarId) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      await isar.pendingActions.delete(isarId);
    });
  }

  Future<void> recordAttempt(PendingAction action) async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      action.attempts += 1;
      await isar.pendingActions.put(action);
    });
  }

  /// Wipes all locally cached state. Called on sign-out so the next account
  /// on this device never sees the previous player's data.
  Future<void> clearAll() async {
    final isar = await _isarFuture;
    await isar.writeTxn(() async {
      await isar.cachedPlayers.clear();
      await isar.cachedInventoryEntrys.clear();
      await isar.cachedActivitySessions.clear();
      await isar.pendingActions.clear();
      await isar.cachedProfessions.clear();
      await isar.cachedObjectives.clear();
    });
  }
}
