/// A region of the world map. Each zone has its own encounter mix, enemy
/// pool, and loot tier, so walking in the swamp genuinely differs from
/// walking the trade road.
class Zone {
  const Zone({
    required this.id,
    required this.name,
    required this.description,
    required this.minLevel,
    required this.lootTier,
    required this.enemyIds,
    required this.travelModifier,
    required this.ambience,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final int minLevel;
  final int lootTier;
  final List<String> enemyIds;

  /// Added to every d20 rolled here. Negative in the deeper zones: worse
  /// odds on the travel table, paid for by a higher [lootTier] when a roll
  /// does land. Natural 1s and 20s ignore it, so danger can never remove the
  /// jackpot and safety can never remove the risk.
  final int travelModifier;

  /// Flavour lines used for ambient rolls. These are always *labelled* as
  /// scenery in the UI — SimpleMMO players complain that "you found treasure"
  /// messages there often pay out nothing, so ours never pretend to.
  final List<String> ambience;

  final String? imageUrl;

  bool isUnlockedFor(int playerLevel) => playerLevel >= minLevel;
}

/// What a single roll turned up.
enum EncounterKind {
  /// A hostile appears. The player chooses to fight or flee.
  enemy,

  /// Free gold.
  treasure,

  /// A dropped item.
  item,

  /// A gathering node — needs the matching profession level.
  resource,

  /// A traveller with something to say and usually something to give.
  npc,

  /// Costs HP. Steps should not be risk-free.
  hazard,

  /// Restores HP or grants a short-lived boon.
  shrine,

  /// Scenery. Explicitly shown as flavour, never dressed up as a reward.
  ambience,
}

extension EncounterKindX on EncounterKind {
  String get label => switch (this) {
        EncounterKind.enemy => 'Ambush',
        EncounterKind.treasure => 'Treasure',
        EncounterKind.item => 'Find',
        EncounterKind.resource => 'Resource',
        EncounterKind.npc => 'Traveller',
        EncounterKind.hazard => 'Hazard',
        EncounterKind.shrine => 'Shrine',
        EncounterKind.ambience => 'Scenery',
      };

  /// True when this encounter needs the player to make a decision, rather
  /// than just acknowledging a result.
  bool get isInteractive =>
      this == EncounterKind.enemy || this == EncounterKind.resource;
}
