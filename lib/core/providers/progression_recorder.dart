import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/objectives/domain/objective.dart';
import '../../features/profession/data/gathering_content.dart';
import '../../features/profession/domain/profession.dart';
import '../domain/item.dart';
import 'app_providers.dart';
import 'progression_providers.dart';

/// Translates gameplay events into progression writes.
///
/// Screens report *what the player did* — walked, won a fight, gathered a
/// stack of ore — and this decides which objectives advance and which
/// profession earns the XP. Keeping that mapping in one place means adding a
/// task or retuning profession XP never means editing a screen, and it stops
/// call sites from remembering to make two writes instead of one.
class ProgressionRecorder {
  const ProgressionRecorder(
    this._objectives,
    this._professions, {
    this.playerItemLevel = 0,
  });

  final ObjectiveController _objectives;
  final ProfessionController _professions;

  /// The loadout's item level, used to decide which story quests are unlocked
  /// and therefore allowed to bank progress.
  final int playerItemLevel;

  Future<void> _record(ObjectiveKind kind, int amount, {bool absolute = false}) =>
      _objectives.record(
        kind,
        amount,
        absolute: absolute,
        playerItemLevel: playerItemLevel,
      );

  /// Which gathering skill a material trains.
  ///
  /// Derived from the gathering tables rather than repeated here: a new
  /// material added to a line is automatically trainable, and the two can
  /// never disagree about which skill owns it. Equipment found on the ground
  /// maps to nothing and trains nothing.
  static ProfessionKind? skillFor(String itemId) =>
      GatheringContent.lineOf(itemId);

  /// Kept as a map for the callers and tests that want to enumerate it.
  static final gatheringSkills = <String, ProfessionKind>{
    for (final entry in GatheringContent.tables.entries)
      for (final material in entry.value) material.itemId: entry.key,
  };

  /// Gathering XP per unit, scaled from what the material is worth.
  ///
  /// Square-rooted deliberately: wyrm scale sells for 100× a wheat sheaf, and
  /// paying XP linearly would make every low tier node worthless the moment a
  /// high one unlocks. The curve keeps rare nodes clearly better (85 vs 13)
  /// without collapsing the rest of the world into filler.
  static int gatherXpFor(Item item) => 5 + (sqrt(item.sellValue) * 4).round();

  // --- Travel --------------------------------------------------------------

  Future<void> walked({int rolls = 1}) =>
      _record(ObjectiveKind.travelRolls, rolls);

  Future<void> wonFight({int count = 1}) =>
      _record(ObjectiveKind.winFights, count);

  Future<void> clearedDungeon({int count = 1}) =>
      _record(ObjectiveKind.clearDungeon, count);

  // --- Gathering -----------------------------------------------------------

  /// One harvest. Advances the gathering task and trains the matching skill.
  ///
  /// Only materials count. A sword pulled out of a chest is loot, not a
  /// harvest, and training a skill for it would let players level gathering
  /// without ever gathering.
  Future<void> gathered(Item item, int quantity) async {
    if (quantity <= 0 || item.archetype != ItemArchetype.material) return;

    await _record(ObjectiveKind.gatherItems, quantity);

    final skill = gatheringSkills[item.id];
    if (skill == null) return;
    await _professions.grantXp(skill, gatherXpFor(item) * quantity);
  }

  /// A whole haul at once — an activity session's yield, for example. Grouping
  /// first keeps this to one write per distinct material rather than one per
  /// unit.
  Future<void> gatheredAll(Iterable<Item> items) async {
    final counts = <Item, int>{};
    for (final item in items) {
      counts.update(item, (n) => n + 1, ifAbsent: () => 1);
    }
    for (final entry in counts.entries) {
      await gathered(entry.key, entry.value);
    }
  }

  // --- Crafting ------------------------------------------------------------

  Future<void> crafted(ProfessionKind profession, int xp, {int count = 1}) async {
    await _record(ObjectiveKind.craftItems, count);
    await _professions.grantXp(profession, xp);
  }

  Future<void> enchanted(int xp) => _professions.grantXp(ProfessionKind.alchemy, xp);

  // --- Gear ----------------------------------------------------------------

  /// Item level is a *state*, not an accumulation, so it is recorded
  /// absolutely — the store keeps the high-water mark. Summing it would let a
  /// player finish "reach item level 600" by re-equipping a 200 piece three
  /// times.
  Future<void> reachedItemLevel(int itemLevel) => _objectives.record(
        ObjectiveKind.reachItemLevel,
        itemLevel,
        absolute: true,
        // Gated on the level being reported, not the one this recorder was
        // built with: equipping is what fires this, and the two can differ by
        // exactly the step that unlocks the quest.
        playerItemLevel: itemLevel,
      );
}

final progressionRecorderProvider = Provider<ProgressionRecorder>((ref) {
  return ProgressionRecorder(
    ref.watch(objectiveControllerProvider),
    ref.watch(professionControllerProvider),
    playerItemLevel: ref.watch(effectiveStatsProvider)?.itemLevel ?? 0,
  );
});
