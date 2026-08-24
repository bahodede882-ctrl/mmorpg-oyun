/// Core player entity. Pure Dart — no Flutter or package imports, so the
/// domain layer stays swappable independent of Supabase/Isar.
class Player {
  const Player({
    required this.id,
    required this.username,
    required this.level,
    required this.xp,
    required this.gold,
    required this.gems,
    required this.energy,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.speed,
    required this.pvpRating,
    required this.energyUpdatedAt,
    required this.rolls,
    required this.rollsUpdatedAt,
    this.totalRolls = 0,
    this.guildId,
    this.avatarUrl,
  });

  final String id;
  final String username;
  final int level;
  final int xp;
  final int gold;
  final int gems;
  final int energy;
  final int hp;
  final int attack;
  final int defense;
  final int speed;
  final int pvpRating;

  /// Server timestamp of the last energy mutation; energy regen is derived
  /// from this rather than from a client-side ticker.
  final DateTime energyUpdatedAt;

  /// Rolls are the exploration resource. Each one spends a d20 against the
  /// travel table, so the number on screen is literally how many dice the
  /// player has left. Kept separate from energy so the moment-to-moment loop
  /// (travelling) and the committed loop (dungeons) refill independently.
  final int rolls;
  final DateTime rollsUpdatedAt;

  /// Lifetime rolls taken — a progression stat in its own right.
  final int totalRolls;

  final String? guildId;
  final String? avatarUrl;

  static const maxEnergy = 100;
  static const energyRegenPerMinute = 1;

  /// A small handful of dice, not a step counter. Ten is few enough that each
  /// roll is worth reading and a bad one actually costs something.
  static const maxRolls = 10;

  /// The designed cadence: an empty pouch refills in two hours, 7200s / 10.
  /// Balance and pacing are stated against this, never against the override
  /// below, so a local build flag can never quietly redefine the game's rules.
  static const designedSecondsPerRoll = 720;

  /// Seconds per roll actually in force.
  ///
  /// Overridable at build time so the travel and fight loops can be exercised
  /// without waiting two hours:
  ///
  /// ```
  /// flutter run --dart-define=ROLL_SECONDS=5
  /// ```
  ///
  /// A build-time constant rather than a mutable switch: nothing at runtime
  /// can change the refill rate, and `flutter test` sees the designed value
  /// because no define is set there.
  static const secondsPerRoll =
      int.fromEnvironment('ROLL_SECONDS', defaultValue: designedSecondsPerRoll);

  static const rollRefill = Duration(seconds: maxRolls * secondsPerRoll);

  /// XP required to advance from [level] to the next one.
  static int xpForLevel(int level) => 100 * level * level;

  int get xpToNextLevel => xpForLevel(level);
  double get xpProgress => xp / xpForLevel(level);

  int get maxHp => 80 + (level * 20);

  /// Single scalar used for leaderboard ranking and matchmaking bands.
  int get power => (attack * 3) + (defense * 2) + speed + (level * 10);

  /// Energy regenerates over real time; the stored value is a snapshot taken
  /// at [energyUpdatedAt]. Callers should use this, never the raw field.
  int currentEnergy(DateTime now) {
    final minutes = now.difference(energyUpdatedAt).inMinutes;
    final regenerated = energy + (minutes * energyRegenPerMinute);
    return regenerated.clamp(0, maxEnergy);
  }

  Duration timeToFullEnergy(DateTime now) {
    final missing = maxEnergy - currentEnergy(now);
    if (missing <= 0) return Duration.zero;
    return Duration(minutes: missing ~/ energyRegenPerMinute);
  }

  /// Rolls regenerate on the same snapshot-plus-elapsed model as energy, so
  /// the pouch keeps filling while the app is closed.
  int currentRolls(DateTime now) {
    final elapsed = now.difference(rollsUpdatedAt).inSeconds;
    final regenerated = rolls + (elapsed ~/ secondsPerRoll);
    return regenerated.clamp(0, maxRolls);
  }

  Duration timeToNextRoll(DateTime now) {
    if (currentRolls(now) >= maxRolls) return Duration.zero;
    final elapsed = now.difference(rollsUpdatedAt).inSeconds;
    return Duration(seconds: secondsPerRoll - (elapsed % secondsPerRoll));
  }

  /// Time until the pouch is full again. Built from [timeToNextRoll] so the
  /// two never disagree about where in the current tick we are.
  Duration timeToFullRolls(DateTime now) {
    final missing = maxRolls - currentRolls(now);
    if (missing <= 0) return Duration.zero;
    return timeToNextRoll(now) +
        Duration(seconds: (missing - 1) * secondsPerRoll);
  }

  bool get isInGuild => guildId != null;

  Player copyWith({
    String? username,
    int? level,
    int? xp,
    int? gold,
    int? gems,
    int? energy,
    int? hp,
    int? attack,
    int? defense,
    int? speed,
    int? pvpRating,
    DateTime? energyUpdatedAt,
    int? rolls,
    DateTime? rollsUpdatedAt,
    int? totalRolls,
    String? guildId,
    bool clearGuild = false,
    String? avatarUrl,
  }) {
    return Player(
      id: id,
      username: username ?? this.username,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      gold: gold ?? this.gold,
      gems: gems ?? this.gems,
      energy: energy ?? this.energy,
      hp: hp ?? this.hp,
      attack: attack ?? this.attack,
      defense: defense ?? this.defense,
      speed: speed ?? this.speed,
      pvpRating: pvpRating ?? this.pvpRating,
      energyUpdatedAt: energyUpdatedAt ?? this.energyUpdatedAt,
      rolls: rolls ?? this.rolls,
      rollsUpdatedAt: rollsUpdatedAt ?? this.rollsUpdatedAt,
      totalRolls: totalRolls ?? this.totalRolls,
      guildId: clearGuild ? null : (guildId ?? this.guildId),
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  /// Applies XP and rolls level-ups, returning the new player plus how many
  /// levels were gained (so the UI can play the right celebration).
  (Player, int) grantXp(int amount) {
    var newXp = xp + amount;
    var newLevel = level;
    var gained = 0;

    while (newXp >= xpForLevel(newLevel)) {
      newXp -= xpForLevel(newLevel);
      newLevel++;
      gained++;
    }

    if (gained == 0) return (copyWith(xp: newXp), 0);

    return (
      copyWith(
        xp: newXp,
        level: newLevel,
        attack: attack + (gained * 2),
        defense: defense + (gained * 2),
        speed: speed + gained,
      ),
      gained,
    );
  }

  static Player newCharacter({required String id, required String username}) {
    return Player(
      id: id,
      username: username,
      level: 1,
      xp: 0,
      gold: 50,
      gems: 0,
      energy: maxEnergy,
      hp: 100,
      attack: 14,
      defense: 6,
      speed: 5,
      pvpRating: 1000,
      energyUpdatedAt: DateTime.now().toUtc(),
      rolls: maxRolls,
      rollsUpdatedAt: DateTime.now().toUtc(),
    );
  }
}
