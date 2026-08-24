/// Gathering and processing skills.
///
/// Professions level independently of the character, so a dedicated crafter is
/// a real build without ever touching a class system: what you can make is
/// decided by what you have practised, not what you picked at creation.
enum ProfessionKind {
  // Gathering
  fishing,
  farming,
  hunting,
  mining,
  woodcutting,
  // Processing
  smithing,
  tanning,
  weaving,
  alchemy,
}

extension ProfessionKindX on ProfessionKind {
  String get label => switch (this) {
        ProfessionKind.fishing => 'Fishing',
        ProfessionKind.farming => 'Farming',
        ProfessionKind.hunting => 'Hunting',
        ProfessionKind.mining => 'Mining',
        ProfessionKind.woodcutting => 'Woodcutting',
        ProfessionKind.smithing => 'Smithing',
        ProfessionKind.tanning => 'Tanning',
        ProfessionKind.weaving => 'Weaving',
        ProfessionKind.alchemy => 'Alchemy',
      };

  bool get isGathering => index <= ProfessionKind.woodcutting.index;

  String get group => isGathering ? 'Gathering' : 'Processing';

  String get flavour => switch (this) {
        ProfessionKind.fishing => 'Patience, and a willingness to get cold.',
        ProfessionKind.farming => 'Slow work that feeds everything else.',
        ProfessionKind.hunting => 'Hide, sinew, and the occasional antler.',
        ProfessionKind.mining => 'Ore does not come out willingly.',
        ProfessionKind.woodcutting => 'Straight grain is worth the walk.',
        ProfessionKind.smithing => 'Turns ore into something with an edge.',
        ProfessionKind.tanning => 'Hide into leather, smell into memory.',
        ProfessionKind.weaving => 'Fibre into cloth, cloth into protection.',
        ProfessionKind.alchemy => 'Where enchantment essence comes from.',
      };
}

/// One skill's progress.
class ProfessionProgress {
  const ProfessionProgress({
    required this.kind,
    required this.xp,
  });

  final ProfessionKind kind;
  final int xp;

  static const maxLevel = 50;

  /// Cumulative XP needed to *reach* a level. Quadratic, so early levels come
  /// quickly and mastery is a genuine commitment.
  static int xpForLevel(int level) => level <= 1 ? 0 : 40 * (level - 1) * level;

  int get level {
    for (var l = maxLevel; l >= 1; l--) {
      if (xp >= xpForLevel(l)) return l;
    }
    return 1;
  }

  int get xpIntoLevel => xp - xpForLevel(level);

  int get xpForNextLevel =>
      level >= maxLevel ? 0 : xpForLevel(level + 1) - xpForLevel(level);

  double get progress {
    if (level >= maxLevel) return 1;
    final needed = xpForNextLevel;
    return needed == 0 ? 1 : (xpIntoLevel / needed).clamp(0.0, 1.0);
  }

  bool get isMaxed => level >= maxLevel;

  /// The highest item tier this profession can work with. Ten tiers spread
  /// across fifty levels, so every five levels unlocks new material.
  int get tierUnlocked => ((level - 1) ~/ 5 + 1).clamp(1, 10);

  ProfessionProgress copyWith({int? xp}) =>
      ProfessionProgress(kind: kind, xp: xp ?? this.xp);
}
