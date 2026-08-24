import 'package:isar_community/isar.dart';

import '../domain/item.dart';
import '../domain/player.dart';

part 'cached_models.g.dart';

/// Local cache of the signed-in player, so the app renders last-known state
/// instantly on launch instead of waiting on a network round-trip.
@collection
class CachedPlayer {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String playerId;

  late String username;
  late int level;
  late int xp;
  late int gold;
  late int gems;
  late int energy;
  late int hp;
  late int attack;
  late int defense;
  late int speed;
  late int pvpRating;
  late DateTime energyUpdatedAt;
  late int rolls;
  late DateTime rollsUpdatedAt;
  late int totalRolls;
  String? guildId;
  String? avatarUrl;

  /// When this row was last written, for staleness checks.
  late DateTime cachedAt;

  Player toEntity() => Player(
        id: playerId,
        username: username,
        level: level,
        xp: xp,
        gold: gold,
        gems: gems,
        energy: energy,
        hp: hp,
        attack: attack,
        defense: defense,
        speed: speed,
        pvpRating: pvpRating,
        energyUpdatedAt: energyUpdatedAt,
        rolls: rolls,
        rollsUpdatedAt: rollsUpdatedAt,
        totalRolls: totalRolls,
        guildId: guildId,
        avatarUrl: avatarUrl,
      );

  static CachedPlayer fromEntity(Player p) => CachedPlayer()
    ..playerId = p.id
    ..username = p.username
    ..level = p.level
    ..xp = p.xp
    ..gold = p.gold
    ..gems = p.gems
    ..energy = p.energy
    ..hp = p.hp
    ..attack = p.attack
    ..defense = p.defense
    ..speed = p.speed
    ..pvpRating = p.pvpRating
    ..energyUpdatedAt = p.energyUpdatedAt
    ..rolls = p.rolls
    ..rollsUpdatedAt = p.rollsUpdatedAt
    ..totalRolls = p.totalRolls
    ..guildId = p.guildId
    ..avatarUrl = p.avatarUrl
    ..cachedAt = DateTime.now().toUtc();
}

/// One inventory row. Stackables collapse into a single row via [quantity].
@collection
class CachedInventoryEntry {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String key;

  late String ownerId;
  late String itemId;
  late int quantity;
  late bool isEquipped;

  /// Composite key so one player's copy of an item is a single upsert target.
  static String buildKey(String ownerId, String itemId) => '$ownerId::$itemId';
}

/// An action taken while offline, replayed against the server on reconnect.
/// This is what stops a dropped subway connection from eating a dungeon run.
@collection
class PendingAction {
  Id isarId = Isar.autoIncrement;

  late String actionType;

  /// JSON-encoded payload; shape depends on [actionType].
  late String payload;

  late DateTime queuedAt;
  late int attempts;
}

/// Local mirror of a gathering session so its timer survives app restarts
/// even before the server round-trip lands.
@collection
class CachedActivitySession {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String sessionId;

  late String ownerId;

  @enumerated
  late ActivityTypeStore type;

  late DateTime startedAt;
  late DateTime endsAt;
  late bool claimed;
}

/// Isar cannot persist an enum declared in the pure-domain layer without
/// pulling Isar into that layer, so the storable copy lives here.
enum ActivityTypeStore { fishing, farming, hunting }

/// Per-skill profession XP. Separate rows per skill so a new profession can
/// be added without migrating existing players.
@collection
class CachedProfession {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String key;

  late String ownerId;
  late String kind;
  late int xp;

  static String buildKey(String ownerId, String kind) => '$ownerId::$kind';
}

/// Progress against a task or quest.
@collection
class CachedObjective {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String key;

  late String ownerId;
  late String objectiveId;
  late int progress;
  late bool claimed;

  /// Start of the daily/weekly period this row belongs to, so a reset is a
  /// comparison rather than a scheduled job.
  DateTime? periodStart;

  static String buildKey(String ownerId, String objectiveId) =>
      '$ownerId::$objectiveId';
}

/// Local index of item definitions the server has sent us, so freshly added
/// content renders correctly without shipping a new build.
@collection
class CachedItemDefinition {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String itemId;

  late String name;
  late String description;

  @enumerated
  late ItemRarity rarity;

  @enumerated
  late ItemArchetype archetype;

  late int attackBonus;
  late int defenseBonus;
  late int speedBonus;
  late int hpBonus;
  late int sellValue;
  String? iconUrl;

  Item toEntity() => Item(
        id: itemId,
        name: name,
        description: description,
        rarity: rarity,
        archetype: archetype,
        attackBonus: attackBonus,
        defenseBonus: defenseBonus,
        speedBonus: speedBonus,
        hpBonus: hpBonus,
        sellValue: sellValue,
        iconUrl: iconUrl,
      );
}
