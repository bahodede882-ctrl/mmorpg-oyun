import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/leaderboard_entry.dart';

class LeaderboardRepository {
  LeaderboardRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<List<LeaderboardEntry>> fetch({
    required LeaderboardKind kind,
    required String? currentPlayerId,
    int limit = 100,
  }) async {
    if (kind == LeaderboardKind.guild) {
      return _fetchGuilds(limit: limit);
    }

    final column = switch (kind) {
      LeaderboardKind.power => 'power',
      LeaderboardKind.level => 'level',
      LeaderboardKind.pvpRating => 'pvp_rating',
      LeaderboardKind.guild => 'power',
    };

    final rows = await _supabase
        .from('players')
        .select('id, username, level, power, pvp_rating, avatar_url')
        .order(column, ascending: false)
        .limit(limit);

    return [
      for (final (index, row) in rows.indexed)
        LeaderboardEntry(
          rank: index + 1,
          id: row['id'] as String,
          name: row['username'] as String? ?? 'Adventurer',
          score: (row[column] as num?)?.toInt() ?? 0,
          subtitle: 'Level ${(row['level'] as num?)?.toInt() ?? 1}',
          avatarUrl: row['avatar_url'] as String?,
          isCurrentPlayer: row['id'] == currentPlayerId,
        ),
    ];
  }

  Future<List<LeaderboardEntry>> _fetchGuilds({required int limit}) async {
    final rows = await _supabase
        .from('guilds')
        .select('id, name, tag, level, member_count, banner_url')
        .order('level', ascending: false)
        .limit(limit);

    return [
      for (final (index, row) in rows.indexed)
        LeaderboardEntry(
          rank: index + 1,
          id: row['id'] as String,
          name: row['name'] as String? ?? 'Unnamed',
          score: (row['level'] as num?)?.toInt() ?? 1,
          subtitle: '[${row['tag']}] · ${row['member_count'] ?? 0} members',
          avatarUrl: row['banner_url'] as String?,
        ),
    ];
  }
}
