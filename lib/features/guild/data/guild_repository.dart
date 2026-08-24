import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/guild.dart';

/// Guilds are inherently shared state, so unlike player/inventory there is no
/// meaningful offline mode — these calls surface errors to the UI instead of
/// silently falling back to a stale local copy.
class GuildRepository {
  GuildRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Guild?> fetchGuild(String guildId) async {
    final row =
        await _supabase.from('guilds').select().eq('id', guildId).maybeSingle();
    return row == null ? null : _guildFromRow(row);
  }

  Future<List<Guild>> searchGuilds({String query = '', int limit = 25}) async {
    var request = _supabase.from('guilds').select();
    if (query.isNotEmpty) {
      request = request.ilike('name', '%$query%');
    }
    final rows = await request.order('level', ascending: false).limit(limit);
    return rows.map(_guildFromRow).toList();
  }

  Future<List<GuildMember>> fetchMembers(String guildId) async {
    final rows = await _supabase
        .from('guild_members')
        .select('role, contribution, players(id, username, level, power, avatar_url)')
        .eq('guild_id', guildId);

    final members = <GuildMember>[];
    for (final row in rows) {
      final player = row['players'];
      if (player is! Map) continue;

      members.add(
        GuildMember(
          playerId: player['id'] as String,
          username: player['username'] as String? ?? 'Adventurer',
          level: (player['level'] as num?)?.toInt() ?? 1,
          power: (player['power'] as num?)?.toInt() ?? 0,
          role: _roleFrom(row['role'] as String?),
          contribution: (row['contribution'] as num?)?.toInt() ?? 0,
          avatarUrl: player['avatar_url'] as String?,
        ),
      );
    }

    members.sort((a, b) {
      final byRole = b.role.index.compareTo(a.role.index);
      return byRole != 0 ? byRole : b.contribution.compareTo(a.contribution);
    });

    return members;
  }

  /// Creating a guild and joining it must not half-apply, so this goes through
  /// a Postgres function rather than two client-side writes.
  Future<String> createGuild({
    required String name,
    required String tag,
    required String description,
  }) async {
    final id = await _supabase.rpc<String>(
      'create_guild',
      params: {'p_name': name, 'p_tag': tag, 'p_description': description},
    );
    return id;
  }

  Future<void> joinGuild(String guildId) =>
      _supabase.rpc<void>('join_guild', params: {'p_guild_id': guildId});

  Future<void> leaveGuild() => _supabase.rpc<void>('leave_guild');

  Guild _guildFromRow(Map<String, dynamic> row) => Guild(
        id: row['id'] as String,
        name: row['name'] as String? ?? 'Unnamed',
        tag: row['tag'] as String? ?? '???',
        description: row['description'] as String? ?? '',
        level: (row['level'] as num?)?.toInt() ?? 1,
        xp: (row['xp'] as num?)?.toInt() ?? 0,
        memberCount: (row['member_count'] as num?)?.toInt() ?? 0,
        leaderId: row['leader_id'] as String? ?? '',
        bannerUrl: row['banner_url'] as String?,
      );

  GuildRole _roleFrom(String? raw) => switch (raw) {
        'leader' => GuildRole.leader,
        'officer' => GuildRole.officer,
        _ => GuildRole.member,
      };
}
