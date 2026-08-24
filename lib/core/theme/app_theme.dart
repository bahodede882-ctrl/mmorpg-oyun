import 'package:flutter/material.dart';

import '../../features/combat_pvp/domain/battle.dart';
import '../domain/attack_roll.dart';
import '../domain/item.dart';

class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF6D4AFF);

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(surface: const Color(0xFF12111A));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0C0B12),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.3)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.22),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}

/// Rarity colours are game-facing information, not decoration — players read
/// them at a glance, so they live in one place.
extension ItemRarityStyle on ItemRarity {
  Color get color => switch (this) {
        ItemRarity.common => const Color(0xFF9E9E9E),
        ItemRarity.uncommon => const Color(0xFF4CAF50),
        ItemRarity.rare => const Color(0xFF2196F3),
        ItemRarity.epic => const Color(0xFFAB47BC),
        ItemRarity.legendary => const Color(0xFFFFA726),
      };

  String get label => switch (this) {
        ItemRarity.common => 'Common',
        ItemRarity.uncommon => 'Uncommon',
        ItemRarity.rare => 'Rare',
        ItemRarity.epic => 'Epic',
        ItemRarity.legendary => 'Legendary',
      };
}

extension ItemSlotLabel on ItemSlot {
  String get label => switch (this) {
        ItemSlot.mainHand => 'Main hand',
        ItemSlot.offHand => 'Off hand',
        ItemSlot.twoHand => 'Two-handed',
        ItemSlot.armor => 'Armor',
        ItemSlot.trinket => 'Trinket',
        ItemSlot.consumable => 'Consumable',
        ItemSlot.material => 'Material',
      };
}

/// Icons are chosen per archetype rather than per slot, so a bow, a staff and
/// a sword do not all render as the same generic "main hand" glyph.
extension ItemArchetypeIcon on ItemArchetype {
  IconData get icon => switch (this) {
        ItemArchetype.oneHandMelee => Icons.colorize,
        ItemArchetype.twoHandMelee => Icons.gavel,
        ItemArchetype.ranged => Icons.gps_fixed,
        ItemArchetype.wizard => Icons.auto_fix_high,
        ItemArchetype.linenArmor => Icons.checkroom,
        ItemArchetype.leatherArmor => Icons.shield_moon_outlined,
        ItemArchetype.heavyArmor => Icons.security,
        ItemArchetype.shield => Icons.shield_outlined,
        ItemArchetype.trinket => Icons.auto_awesome,
        ItemArchetype.consumable => Icons.local_drink_outlined,
        ItemArchetype.material => Icons.inventory_2_outlined,
      };
}

/// Colours for a combat log line.
///
/// Two independent things need reading at a glance, so they use two channels
/// that do not fight each other:
///
/// * **Hue says who dealt it.** Green is damage you dealt, red is damage you
///   took. Scanning a fight you should never have to read a name to know which
///   way a blow went.
/// * **Intensity says what the die did.** A crit is a vivid version of the same
///   hue; a miss is the same hue faded back. Crits used to be amber for both
///   sides, which meant the one line you most want to identify was the one line
///   that hid whose it was.
class CombatPalette {
  const CombatPalette._();

  static const playerHit = Color(0xFF66BB6A);
  static const playerCrit = Color(0xFF69F0AE);
  static const enemyHit = Color(0xFFEF5350);
  static const enemyCrit = Color(0xFFFF6E40);

  /// A miss still belongs to a side, so it keeps the hue and loses the weight
  /// rather than turning grey and becoming unattributable.
  static const missAlpha = 0.45;

  static Color hit(BattleSide side) =>
      side == BattleSide.player ? playerHit : enemyHit;

  static Color critical(BattleSide side) =>
      side == BattleSide.player ? playerCrit : enemyCrit;

  static Color of(BattleSide side, AttackOutcome outcome) => switch (outcome) {
        AttackOutcome.critical => critical(side),
        // Strong shares the crit hue: both are "that one hurt", and giving the
        // band its own colour would be a third thing to learn for a smaller
        // difference than crit already carries.
        AttackOutcome.strong => critical(side),
        AttackOutcome.hit => hit(side),
        AttackOutcome.glancing => hit(side).withValues(alpha: 0.7),
        AttackOutcome.miss => hit(side).withValues(alpha: missAlpha),
      };

  /// Opacity for the fill behind a die, so a crit reads as hotter than a hit
  /// without changing hue.
  static double fillAlpha(AttackOutcome outcome) => switch (outcome) {
        AttackOutcome.critical => 0.30,
        AttackOutcome.strong => 0.22,
        AttackOutcome.hit => 0.14,
        AttackOutcome.glancing => 0.10,
        AttackOutcome.miss => 0.06,
      };
}
