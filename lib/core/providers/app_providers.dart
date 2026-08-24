import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/activities/data/activity_repository.dart';
import '../../features/activities/domain/activity.dart';
import '../../features/auth/data/player_repository.dart';
import '../../features/guild/data/guild_repository.dart';
import '../../features/inventory/data/inventory_repository.dart';
import '../../features/leaderboard/data/leaderboard_repository.dart';
import '../audio/audio_service.dart';
import '../auth/guest_session.dart';
import '../di/service_locator.dart';
import '../domain/combat_engine.dart';
import '../domain/item.dart';
import '../domain/player.dart';
import '../realtime/socket_service.dart';

// --- Service edges ---------------------------------------------------------
// Thin wrappers over get_it so widgets and notifiers depend on Riverpod only.

final supabaseProvider = Provider<SupabaseClient>((ref) => sl<SupabaseClient>());
final playerRepositoryProvider = Provider<PlayerRepository>((ref) => sl<PlayerRepository>());
final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) => sl<InventoryRepository>());
final activityRepositoryProvider = Provider<ActivityRepository>((ref) => sl<ActivityRepository>());
final guildRepositoryProvider = Provider<GuildRepository>((ref) => sl<GuildRepository>());
final leaderboardRepositoryProvider = Provider<LeaderboardRepository>((ref) => sl<LeaderboardRepository>());
final audioServiceProvider = Provider<AudioService>((ref) => sl<AudioService>());
final socketServiceProvider = Provider<SocketService>((ref) => sl<SocketService>());

// --- Auth ------------------------------------------------------------------

/// Current Supabase session, refreshed on every auth state change.
final authStateProvider = StreamProvider<AuthState?>((ref) {
  return ref.watch(supabaseProvider).auth.onAuthStateChange;
});

final currentUserProvider = Provider<User?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(supabaseProvider).auth.currentUser;
});

/// Tracks local-only play, which stands in for a Supabase session when no
/// backend is reachable.
final guestModeProvider = StreamProvider<bool>((ref) {
  final controller = StreamController<bool>();
  void listener() => controller.add(GuestSession.isActive.value);

  GuestSession.isActive.addListener(listener);
  controller.add(GuestSession.isActive.value);
  ref.onDispose(() {
    GuestSession.isActive.removeListener(listener);
    controller.close();
  });

  return controller.stream;
});

final currentPlayerIdProvider = Provider<String?>((ref) {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId != null) return userId;

  final isGuest = ref.watch(guestModeProvider).value ?? GuestSession.isActive.value;
  return isGuest ? GuestSession.playerId : null;
});

// --- Player ----------------------------------------------------------------

/// The signed-in player, streamed from the local cache so the UI stays
/// correct no matter which layer performed the last write.
final playerProvider = StreamProvider<Player?>((ref) {
  final playerId = ref.watch(currentPlayerIdProvider);
  if (playerId == null) return Stream.value(null);
  return ref.watch(playerRepositoryProvider).watch(playerId);
});

/// Loads (or creates) the player row once a session exists.
final playerLoaderProvider = FutureProvider<Player?>((ref) async {
  final repo = ref.watch(playerRepositoryProvider);
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    // Guest play: skip the network entirely and keep the character local.
    final playerId = ref.watch(currentPlayerIdProvider);
    if (playerId == null) return null;
    return repo.loadLocal(playerId: playerId, username: 'Wanderer');
  }

  final username = user.userMetadata?['username'] as String? ??
      user.email?.split('@').first ??
      'Adventurer';

  return repo.load(playerId: user.id, username: username);
});

/// Mutations to the player. Kept as a Notifier so every write funnels through
/// one place that also persists and queues for sync.
class PlayerController extends Notifier<void> {
  @override
  void build() {}

  PlayerRepository get _repo => ref.read(playerRepositoryProvider);

  Future<void> save(Player player) => _repo.save(player);

  /// Spends energy, returning false when the player cannot afford it.
  /// Energy is recomputed from the regen timestamp, never read raw.
  Future<bool> spendEnergy(Player player, int cost) async {
    final now = DateTime.now().toUtc();
    final available = player.currentEnergy(now);
    if (available < cost) return false;

    await _repo.save(
      player.copyWith(energy: available - cost, energyUpdatedAt: now),
    );
    return true;
  }

  /// Applies battle/activity rewards in one write, rolling level-ups.
  /// Returns how many levels were gained so the UI can celebrate.
  Future<int> grantRewards(Player player, {int xp = 0, int gold = 0}) async {
    final (levelled, gained) = player.grantXp(xp);
    await _repo.save(levelled.copyWith(gold: levelled.gold + gold));
    return gained;
  }

  /// Spends one step and banks whatever the encounter produced, in a single
  /// write so a step can never be charged without its reward applying.
  Future<int> takeRoll(
    Player player, {
    int xp = 0,
    int gold = 0,
    int rollDelta = 0,
  }) async {
    final now = DateTime.now().toUtc();
    final available = player.currentRolls(now);
    if (available <= 0) return -1;

    final (levelled, gained) = player.grantXp(xp);
    final remaining =
        (available - 1 + rollDelta).clamp(0, Player.maxRolls);

    await _repo.save(
      levelled.copyWith(
        gold: levelled.gold + gold,
        rolls: remaining,
        rollsUpdatedAt: now,
        totalRolls: player.totalRolls + 1,
      ),
    );
    return gained;
  }
}

final playerControllerProvider =
    NotifierProvider<PlayerController, void>(PlayerController.new);

// --- Inventory -------------------------------------------------------------

final inventoryProvider = StreamProvider<List<InventoryEntry>>((ref) {
  final playerId = ref.watch(currentPlayerIdProvider);
  if (playerId == null) return Stream.value(const []);
  return ref.watch(inventoryRepositoryProvider).watch(playerId);
});

/// Stat bonuses from equipped gear, derived from the inventory stream so it
/// can never drift out of sync with what the player is actually wearing.
final equippedStatsProvider = Provider<EquippedStats>((ref) {
  final inventory = ref.watch(inventoryProvider).value;
  if (inventory == null) return EquippedStats.zero;
  return EquippedStats.from(inventory);
});

/// The player's stats with gear folded in — what combat actually uses.
final effectiveStatsProvider = Provider<EffectiveStats?>((ref) {
  final player = ref.watch(playerProvider).value;
  if (player == null) return null;

  final gear = ref.watch(equippedStatsProvider);
  return EffectiveStats(
    attack: player.attack + gear.attack,
    defense: player.defense + gear.defense,
    speed: player.speed + gear.speed,
    maxHp: player.maxHp + gear.hp,
    critRating: gear.critRating,
    itemLevel: gear.itemLevel,
  );
});

/// Character stats with gear folded in — what combat actually consumes.
class EffectiveStats {
  const EffectiveStats({
    required this.attack,
    required this.defense,
    required this.speed,
    required this.maxHp,
    this.critRating = 0,
    this.itemLevel = 0,
  });

  final int attack;
  final int defense;
  final int speed;
  final int maxHp;
  final int critRating;

  /// The progression metric. Character level is a soft gate; this is the
  /// number that actually decides what content is survivable.
  final int itemLevel;

  double get critChance => CombatEngine.critChanceFor(critRating);

  /// A single scalar for leaderboards and matchmaking bands. Weighted so no
  /// one stat can be stacked to dominate the ranking.
  int get power =>
      (attack * 3) + (defense * 2) + speed + (critRating ~/ 2) + (maxHp ~/ 8);
}

// --- Activities ------------------------------------------------------------

final activitySessionsProvider = StreamProvider<List<ActivitySession>>((ref) {
  final playerId = ref.watch(currentPlayerIdProvider);
  if (playerId == null) return Stream.value(const []);
  return ref.watch(activityRepositoryProvider).watch(playerId);
});

/// Ticks once a second so countdowns re-render without each widget owning
/// its own timer.
final clockProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now().toUtc());
});

