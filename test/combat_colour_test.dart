import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/attack_roll.dart';
import 'package:mmo/core/domain/dice.dart';
import 'package:mmo/core/theme/app_theme.dart';
import 'package:mmo/features/combat_pvp/domain/battle.dart';
import 'package:mmo/shared/widgets/dice_roll_view.dart';

AttackRoll _roll(int face, {AttackOutcome outcome = AttackOutcome.hit}) =>
    AttackRoll(
      die: DiceRoll(sides: 20, face: face),
      damageDie: const DiceRoll(sides: 20, face: 10),
      critFrom: 20,
      band: outcome == AttackOutcome.critical ? AttackOutcome.hit : outcome,
      outcome: outcome,
    );

/// Pumps a settled line (no animation) so colours can be read immediately.
Future<Text> _lineText(
  WidgetTester tester, {
  required BattleSide side,
  required AttackRoll roll,
  String message = 'A strikes B for 10.',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: DiceCombatLine(
          roll: roll,
          message: message,
          side: side,
          animate: false,
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.widget<Text>(find.text(message));
}

void main() {
  group('a fight log says who dealt the damage', () {
    testWidgets('player and enemy strikes are different colours',
        (tester) async {
      final mine =
          await _lineText(tester, side: BattleSide.player, roll: _roll(12));
      final theirs =
          await _lineText(tester, side: BattleSide.opponent, roll: _roll(12));

      expect(mine.style!.color, isNot(theirs.style!.color));
      expect(mine.style!.color, CombatPalette.playerHit);
      expect(theirs.style!.color, CombatPalette.enemyHit);
    });

    testWidgets('crits stay attributable instead of both turning amber',
        (tester) async {
      // The whole point: a crit is the line you most want to identify, and it
      // used to be the one line that hid whose it was.
      final crit = _roll(20, outcome: AttackOutcome.critical);

      final mine = await _lineText(
        tester,
        side: BattleSide.player,
        roll: crit,
        message: 'A finds the gap! 20 damage to B.',
      );
      final theirs = await _lineText(
        tester,
        side: BattleSide.opponent,
        roll: crit,
        message: 'A finds the gap! 20 damage to B.',
      );

      expect(mine.style!.color, isNot(theirs.style!.color));
    });

    testWidgets('a miss keeps its side hue rather than turning grey',
        (tester) async {
      final miss = _roll(1, outcome: AttackOutcome.miss);

      final mine = await _lineText(
        tester,
        side: BattleSide.player,
        roll: miss,
        message: 'A lunges.',
      );
      final theirs = await _lineText(
        tester,
        side: BattleSide.opponent,
        roll: miss,
        message: 'A lunges.',
      );

      expect(mine.style!.color, isNot(theirs.style!.color));
    });
  });

  group('the palette', () {
    test('every outcome differs between the two sides', () {
      for (final outcome in AttackOutcome.values) {
        expect(
          CombatPalette.of(BattleSide.player, outcome),
          isNot(CombatPalette.of(BattleSide.opponent, outcome)),
          reason: '$outcome must be attributable',
        );
      }
    });

    test('a crit is a brighter version of its own side, not a shared colour',
        () {
      for (final side in BattleSide.values) {
        expect(
          CombatPalette.critical(side),
          isNot(CombatPalette.hit(side)),
          reason: 'a crit must read hotter than a plain hit',
        );
      }
      expect(
        CombatPalette.critical(BattleSide.player),
        isNot(CombatPalette.critical(BattleSide.opponent)),
      );
    });

    test('a miss is the side hue faded, so it stays attributable', () {
      for (final side in BattleSide.values) {
        final miss = CombatPalette.of(side, AttackOutcome.miss);
        final hit = CombatPalette.hit(side);

        // Same hue, less presence.
        expect(miss.r, hit.r);
        expect(miss.g, hit.g);
        expect(miss.b, hit.b);
        expect(miss.a, lessThan(hit.a));
      }
    });
  });

  group('colour is not the only signal', () {
    testWidgets('the row is mirrored by side', (tester) async {
      // Red-green is the most common colour blindness, so the log must be
      // readable with hue removed entirely.
      Future<double> dieX(BattleSide side) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: DiceCombatLine(
                roll: _roll(12),
                message: 'A strikes B for 10.',
                side: side,
                animate: false,
              ),
            ),
          ),
        );
        await tester.pump();
        return tester.getCenter(find.byType(DiceRollView)).dx;
      }

      final mine = await dieX(BattleSide.player);
      final theirs = await dieX(BattleSide.opponent);

      expect(mine, lessThan(theirs),
          reason: 'the player rolls on the left, the enemy on the right');
    });

    testWidgets('text alignment follows the side too', (tester) async {
      const message = 'A strikes B for 10.';

      final mine =
          await _lineText(tester, side: BattleSide.player, roll: _roll(12));
      expect(mine.textAlign, TextAlign.start);

      final theirs = await _lineText(
        tester,
        side: BattleSide.opponent,
        roll: _roll(12),
        message: message,
      );
      expect(theirs.textAlign, TextAlign.end);
    });
  });
}
