import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/player.dart';
import '../../../core/local/isar_service.dart';

/// Cache-first player repository.
///
/// Reads resolve from Isar immediately so the UI never blocks on the network.
/// Writes go to Isar first (optimistic), then attempt Supabase; a failed sync
/// is queued rather than lost, and replayed by [syncPending].
class PlayerRepository {
  PlayerRepository(this._supabase, this._isar);

  final SupabaseClient _supabase;
  final IsarService _isar;

  static const _table = 'players';

  Stream<Player?> watch(String playerId) => _isar.watchPlayer(playerId);

  Future<Player?> read(String playerId) => _isar.readPlayer(playerId);

  /// Loads the player, preferring the server copy but falling back to cache
  /// when offline. Creates a fresh character on first sign-in.
  Future<Player> load({required String playerId, required String username}) async {
    final cached = await _isar.readPlayer(playerId);

    try {
      final row = await _supabase
          .from(_table)
          .select()
          .eq('id', playerId)
          .maybeSingle();

      if (row != null) {
        final player = _fromRow(row);
        await _isar.writePlayer(player);
        return player;
      }

      // No server row yet — this is a brand new character.
      final fresh = Player.newCharacter(id: playerId, username: username);
      await _isar.writePlayer(fresh);
      await _pushOrQueue(fresh);
      return fresh;
    } catch (e) {
      if (kDebugMode) debugPrint('PlayerRepository.load falling back to cache: $e');
      return cached ?? Player.newCharacter(id: playerId, username: username);
    }
  }

  /// Loads a purely local character, creating one on first run. Used for
  /// guest play, where there is no server row to reconcile against.
  Future<Player> loadLocal({
    required String playerId,
    required String username,
  }) async {
    final cached = await _isar.readPlayer(playerId);
    if (cached != null) return cached;

    final fresh = Player.newCharacter(id: playerId, username: username);
    await _isar.writePlayer(fresh);
    return fresh;
  }

  /// Optimistic save: local first, server best-effort.
  ///
  /// Guest characters never leave the device, so they skip the server hop
  /// entirely rather than filling the offline queue with unsendable writes.
  Future<void> save(Player player) async {
    await _isar.writePlayer(player);
    if (player.id == _guestPlayerId) return;
    await _pushOrQueue(player);
  }

  static const _guestPlayerId = 'guest-local';

  Future<void> _pushOrQueue(Player player) async {
    final payload = _toRow(player);
    try {
      await _supabase.from(_table).upsert(payload);
    } catch (e) {
      if (kDebugMode) debugPrint('PlayerRepository: queueing offline save ($e)');
      await _isar.queueAction('player.upsert', jsonEncode(payload));
    }
  }

  /// Replays queued writes. Called on reconnect and from the background task.
  Future<int> syncPending() async {
    final queued = await _isar.pendingActions();
    var flushed = 0;

    for (final action in queued) {
      // Give up after repeated failures so one poisoned row cannot block
      // the whole queue forever.
      if (action.attempts >= 5) {
        await _isar.clearAction(action.isarId);
        continue;
      }

      try {
        final payload = jsonDecode(action.payload) as Map<String, dynamic>;
        switch (action.actionType) {
          case 'player.upsert':
            await _supabase.from(_table).upsert(payload);
          case 'inventory.upsert':
            await _supabase.from('player_items').upsert(payload);
          case 'activity.start':
            await _supabase.from('activity_sessions').upsert(payload);
          default:
            // Unknown action type from an older build — drop it.
            await _isar.clearAction(action.isarId);
            continue;
        }

        await _isar.clearAction(action.isarId);
        flushed++;
      } catch (e) {
        await _isar.recordAttempt(action);
        if (kDebugMode) debugPrint('PlayerRepository.syncPending failed: $e');
        // Stop on first failure — likely still offline.
        break;
      }
    }

    return flushed;
  }

  Player _fromRow(Map<String, dynamic> row) => Player(
        id: row['id'] as String,
        username: row['username'] as String? ?? 'Adventurer',
        level: (row['level'] as num?)?.toInt() ?? 1,
        xp: (row['xp'] as num?)?.toInt() ?? 0,
        gold: (row['gold'] as num?)?.toInt() ?? 0,
        gems: (row['gems'] as num?)?.toInt() ?? 0,
        energy: (row['energy'] as num?)?.toInt() ?? Player.maxEnergy,
        hp: (row['hp'] as num?)?.toInt() ?? 100,
        attack: (row['attack'] as num?)?.toInt() ?? 10,
        defense: (row['defense'] as num?)?.toInt() ?? 5,
        speed: (row['speed'] as num?)?.toInt() ?? 5,
        pvpRating: (row['pvp_rating'] as num?)?.toInt() ?? 1000,
        energyUpdatedAt: DateTime.tryParse(row['energy_updated_at'] as String? ?? '')
                ?.toUtc() ??
            DateTime.now().toUtc(),
        rolls: (row['rolls'] as num?)?.toInt() ?? Player.maxRolls,
        rollsUpdatedAt:
            DateTime.tryParse(row['rolls_updated_at'] as String? ?? '')?.toUtc() ??
                DateTime.now().toUtc(),
        totalRolls: (row['total_rolls'] as num?)?.toInt() ?? 0,
        guildId: row['guild_id'] as String?,
        avatarUrl: row['avatar_url'] as String?,
      );

  Map<String, dynamic> _toRow(Player p) => {
        'id': p.id,
        'username': p.username,
        'level': p.level,
        'xp': p.xp,
        'gold': p.gold,
        'gems': p.gems,
        'energy': p.energy,
        'hp': p.hp,
        'attack': p.attack,
        'defense': p.defense,
        'speed': p.speed,
        'pvp_rating': p.pvpRating,
        'power': p.power,
        'energy_updated_at': p.energyUpdatedAt.toIso8601String(),
        'rolls': p.rolls,
        'rolls_updated_at': p.rollsUpdatedAt.toIso8601String(),
        'total_rolls': p.totalRolls,
        'guild_id': p.guildId,
        'avatar_url': p.avatarUrl,
      };
}
