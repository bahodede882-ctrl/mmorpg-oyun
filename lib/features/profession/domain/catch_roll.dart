import 'dart:math';

import '../../../core/domain/dice.dart';
import '../data/gathering_content.dart';
import 'profession.dart';

/// One thing pulled out of the water, the ground, or a carcass.
class Catch {
  const Catch({
    required this.material,
    required this.quantity,
    required this.roll,
  });

  final GatheredMaterial material;
  final int quantity;

  /// The d100 behind it, kept so the session summary can show what was rolled
  /// rather than just what appeared.
  final DiceRoll roll;

  int get grade => material.grade;
  String get itemId => material.itemId;
}

/// Rolls what a gathering session actually brings back.
///
/// A flat drop table made every trip the same trip. This is a single d100 read
/// against grade bands, so a session has a shape: mostly common, occasionally
/// something worth keeping, and rarely the thing the best recipes need.
///
/// ```
///   1- 55   grade 1   sell it
///  56- 80   grade 2
///  81- 93   grade 3
///  94- 99   grade 4
///     100   grade 5   the rarest thing the line stocks
/// ```
///
/// Skill is a modifier on the roll, not a separate table, so the bands stay
/// readable and a levelling fisher sees the same ladder tilt rather than a new
/// one appear.
class CatchRoller {
  const CatchRoller({this.dice = const Dice()});

  final Dice dice;

  /// Skill bonus at max level. Twenty points moves the grade-4 threshold from
  /// a 6% chance to a 26% one — a real difference, and still nowhere near
  /// guaranteeing the top grade.
  static const maxSkillBonus = 20;

  /// A level-50 gatherer rolls +20; a level-1 gatherer rolls flat.
  static int skillBonusFor(int professionLevel) {
    final clamped = professionLevel.clamp(1, ProfessionProgress.maxLevel);
    return ((clamped - 1) / (ProfessionProgress.maxLevel - 1) * maxSkillBonus)
        .round();
  }

  /// Reads a roll off the grade ladder.
  ///
  /// A natural 100 is always the top grade whatever the skill, and a natural 1
  /// is always the bottom — the same rule the travel table and the attack die
  /// use, so a lucky novice can still land the catch of their life.
  static int gradeForRoll(DiceRoll roll) {
    if (roll.isFumble) return 1;
    if (roll.isCritical) return GatheredMaterial.maxGrade;

    return switch (roll.total) {
      <= 55 => 1,
      <= 80 => 2,
      <= 93 => 3,
      <= 99 => 4,
      _ => GatheredMaterial.maxGrade,
    };
  }

  /// Rolls a single catch for [kind] at [professionLevel].
  Catch? rollOne(
    ProfessionKind kind,
    Random random, {
    int professionLevel = 1,
  }) {
    final roll = dice.d100(random, modifier: skillBonusFor(professionLevel));
    final grade = gradeForRoll(roll);

    final material = GatheringContent.at(kind, grade);
    if (material == null) return null;

    // Quantity is its own roll, so landing a good grade and landing a lot of
    // it stay separate events.
    final quantity = material.maxQuantity <= 1
        ? 1
        : dice.roll(material.maxQuantity, random).face;

    return Catch(material: material, quantity: quantity, roll: roll);
  }

  /// A whole session's haul: several independent catches, so one trip can turn
  /// up a handful of trout *and* the eel.
  List<Catch> rollSession(
    ProfessionKind kind,
    Random random, {
    int professionLevel = 1,
    int casts = 3,
  }) {
    final results = <Catch>[];
    for (var i = 0; i < casts; i++) {
      final result = rollOne(kind, random, professionLevel: professionLevel);
      if (result != null) results.add(result);
    }
    return results;
  }
}
