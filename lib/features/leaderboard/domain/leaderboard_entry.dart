enum LeaderboardKind { power, level, pvpRating, guild }

extension LeaderboardKindX on LeaderboardKind {
  String get label => switch (this) {
        LeaderboardKind.power => 'Power',
        LeaderboardKind.level => 'Level',
        LeaderboardKind.pvpRating => 'Arena',
        LeaderboardKind.guild => 'Guilds',
      };
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.id,
    required this.name,
    required this.score,
    this.subtitle,
    this.avatarUrl,
    this.isCurrentPlayer = false,
  });

  final int rank;
  final String id;
  final String name;
  final int score;
  final String? subtitle;
  final String? avatarUrl;
  final bool isCurrentPlayer;
}
