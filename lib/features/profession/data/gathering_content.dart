import '../domain/profession.dart';

/// One thing a gathering profession can bring back.
///
/// Grade is the whole point. A grade-1 catch is vendor fodder and always will
/// be; a grade-5 catch is the gate on the best recipes in its line. Without
/// grades, gathering pays out a single material and every session is the same
/// session.
class GatheredMaterial {
  const GatheredMaterial({
    required this.itemId,
    required this.grade,
    required this.maxQuantity,
  });

  final String itemId;

  /// 1 (common, sell it) to 5 (the rarest thing in the line).
  final int grade;

  /// Upper bound on a single haul. Commons come in handfuls; a grade-5 catch
  /// is always a single item, because two would make it ordinary.
  final int maxQuantity;

  static const maxGrade = 5;
}

/// What each gathering profession can turn up, and which processing
/// profession its catch feeds.
class GatheringContent {
  const GatheringContent._();

  /// Every gathering line, ordered by grade.
  static const tables = <ProfessionKind, List<GatheredMaterial>>{
    ProfessionKind.fishing: [
      GatheredMaterial(itemId: 'river_trout', grade: 1, maxQuantity: 4),
      GatheredMaterial(itemId: 'silt_perch', grade: 2, maxQuantity: 3),
      GatheredMaterial(itemId: 'silver_pike', grade: 3, maxQuantity: 2),
      GatheredMaterial(itemId: 'glass_eel', grade: 4, maxQuantity: 1),
      GatheredMaterial(itemId: 'abyssal_ray', grade: 5, maxQuantity: 1),
    ],
    ProfessionKind.hunting: [
      GatheredMaterial(itemId: 'boar_hide', grade: 1, maxQuantity: 4),
      GatheredMaterial(itemId: 'stag_antler', grade: 2, maxQuantity: 3),
      GatheredMaterial(itemId: 'direwolf_pelt', grade: 3, maxQuantity: 2),
      GatheredMaterial(itemId: 'gryphon_feather', grade: 4, maxQuantity: 1),
      GatheredMaterial(itemId: 'wyrm_scale', grade: 5, maxQuantity: 1),
    ],
    ProfessionKind.farming: [
      GatheredMaterial(itemId: 'wheat_sheaf', grade: 1, maxQuantity: 4),
      GatheredMaterial(itemId: 'flax_bundle', grade: 2, maxQuantity: 3),
      GatheredMaterial(itemId: 'silkroot', grade: 3, maxQuantity: 2),
      GatheredMaterial(itemId: 'moonpetal', grade: 4, maxQuantity: 1),
      GatheredMaterial(itemId: 'sunbloom', grade: 5, maxQuantity: 1),
    ],
    ProfessionKind.mining: [
      GatheredMaterial(itemId: 'iron_ore', grade: 1, maxQuantity: 4),
      GatheredMaterial(itemId: 'silverseam_ore', grade: 2, maxQuantity: 3),
      GatheredMaterial(itemId: 'coldiron_ore', grade: 3, maxQuantity: 2),
      GatheredMaterial(itemId: 'starfall_iron', grade: 4, maxQuantity: 1),
      GatheredMaterial(itemId: 'adamant_shard', grade: 5, maxQuantity: 1),
    ],
    ProfessionKind.woodcutting: [
      GatheredMaterial(itemId: 'oak_log', grade: 1, maxQuantity: 4),
      GatheredMaterial(itemId: 'ironbark_log', grade: 2, maxQuantity: 3),
      GatheredMaterial(itemId: 'heartwood_bough', grade: 3, maxQuantity: 2),
      GatheredMaterial(itemId: 'shadeoak_limb', grade: 4, maxQuantity: 1),
      GatheredMaterial(itemId: 'worldroot_stave', grade: 5, maxQuantity: 1),
    ],
  };

  /// Which gathering line supplies each processing profession.
  ///
  /// Fishing feeds tanning as well as alchemy: fish leather and isinglass are
  /// what make a rare catch worth crafting with rather than selling, which is
  /// the whole reason the grades exist.
  static const feeds = <ProfessionKind, ProfessionKind>{
    ProfessionKind.smithing: ProfessionKind.mining,
    ProfessionKind.tanning: ProfessionKind.hunting,
    ProfessionKind.weaving: ProfessionKind.farming,
    ProfessionKind.alchemy: ProfessionKind.fishing,
  };

  /// The rarer half of a processing profession's supply.
  ///
  /// Splitting bulk from catalyst is what stops a high-tier craft being "the
  /// same shopping list, but longer": the bulk comes from the paired line, the
  /// catalyst from somewhere you have to go and work for.
  static const catalystLine = <ProfessionKind, ProfessionKind>{
    ProfessionKind.smithing: ProfessionKind.mining,
    ProfessionKind.tanning: ProfessionKind.fishing,
    ProfessionKind.weaving: ProfessionKind.farming,
    ProfessionKind.alchemy: ProfessionKind.fishing,
  };

  /// Woodcutting has no processing profession of its own, so it is the shared
  /// secondary: hafts, frames, looms and stoppers. Every recipe from tier 3
  /// needs some.
  static const secondaryLine = ProfessionKind.woodcutting;

  static List<GatheredMaterial> tableFor(ProfessionKind kind) =>
      tables[kind] ?? const [];

  /// The material a line yields at [grade], or the closest below it.
  ///
  /// Clamping down rather than returning null matters: a recipe asking for a
  /// grade its line does not stock would otherwise be uncraftable forever.
  static GatheredMaterial? at(ProfessionKind kind, int grade) {
    final table = tableFor(kind);
    if (table.isEmpty) return null;

    GatheredMaterial? best;
    for (final material in table) {
      if (material.grade <= grade &&
          (best == null || material.grade > best.grade)) {
        best = material;
      }
    }
    return best ?? table.first;
  }

  /// Which line, if any, a material id belongs to.
  static ProfessionKind? lineOf(String itemId) {
    for (final entry in tables.entries) {
      for (final material in entry.value) {
        if (material.itemId == itemId) return entry.key;
      }
    }
    return null;
  }

  static GatheredMaterial? materialById(String itemId) {
    for (final table in tables.values) {
      for (final material in table) {
        if (material.itemId == itemId) return material;
      }
    }
    return null;
  }

  /// Every gathered material id, across all lines.
  static Iterable<String> get allItemIds =>
      tables.values.expand((table) => table).map((m) => m.itemId);
}
