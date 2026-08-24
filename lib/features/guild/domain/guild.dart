enum GuildRole { member, officer, leader }

extension GuildRoleX on GuildRole {
  String get label => switch (this) {
        GuildRole.member => 'Member',
        GuildRole.officer => 'Officer',
        GuildRole.leader => 'Leader',
      };

  bool get canInvite => this != GuildRole.member;
  bool get canKick => this != GuildRole.member;
  bool get canDisband => this == GuildRole.leader;
}

class GuildMember {
  const GuildMember({
    required this.playerId,
    required this.username,
    required this.level,
    required this.power,
    required this.role,
    required this.contribution,
    this.avatarUrl,
  });

  final String playerId;
  final String username;
  final int level;
  final int power;
  final GuildRole role;
  final int contribution;
  final String? avatarUrl;
}

class Guild {
  const Guild({
    required this.id,
    required this.name,
    required this.tag,
    required this.description,
    required this.level,
    required this.xp,
    required this.memberCount,
    required this.leaderId,
    this.bannerUrl,
  });

  final String id;
  final String name;
  final String tag;
  final String description;
  final int level;
  final int xp;
  final int memberCount;
  final String leaderId;
  final String? bannerUrl;

  int get maxMembers => 10 + (level * 5);
  bool get isFull => memberCount >= maxMembers;

  static int xpForLevel(int level) => 500 * level * level;
  double get xpProgress => xp / xpForLevel(level);
}
