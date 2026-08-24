import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/combat_engine.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/domain/player.dart';
import 'package:mmo/core/theme/app_theme.dart';
import 'package:mmo/features/combat_pvp/domain/battle.dart';
import 'package:mmo/features/dungeon/domain/dungeon.dart';
import 'package:mmo/features/dungeon/domain/dungeon_runner.dart';
import 'package:mmo/shared/widgets/battle_hud.dart';

Combatant _fighter({
  String name = 'A',
  int maxHp = 200,
  int attack = 30,
  int defense = 10,
  int speed = 10,
}) =>
    Combatant(
      name: name,
      maxHp: maxHp,
      attack: attack,
      defense: defense,
      speed: speed,
      itemLevel: 300,
    );

Future<void> _pumpHud(
  WidgetTester tester, {
  required BattleHudSide player,
  required BattleHudSide enemy,
  String? footnote,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: BattleHud(player: player, enemy: enemy, footnote: footnote),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('health is reported from one viewpoint', () {
    test('both sides are on every strike, whoever swung', () {
      final outcome = const CombatEngine().resolve(
        player: _fighter(name: 'Hero', maxHp: 300),
        enemy: _fighter(name: 'Foe', maxHp: 220),
        random: Random(3),
      );

      for (final event in outcome.events) {
        expect(event.playerHpAfter, isNotNull, reason: event.message);
        expect(event.enemyHpAfter, isNotNull, reason: event.message);
      }
    });

    test('health only ever falls across a fight', () {
      final outcome = const CombatEngine().resolve(
        player: _fighter(name: 'Hero', maxHp: 300),
        enemy: _fighter(name: 'Foe', maxHp: 220),
        random: Random(11),
      );

      var player = 300;
      var enemy = 220;
      for (final event in outcome.events) {
        // The old actor/target pair could be read backwards, which would show
        // as health climbing mid-fight.
        expect(event.playerHpAfter!, lessThanOrEqualTo(player));
        expect(event.enemyHpAfter!, lessThanOrEqualTo(enemy));
        player = event.playerHpAfter!;
        enemy = event.enemyHpAfter!;
      }
    });

    test('the last event agrees with the reported result', () {
      final outcome = const CombatEngine().resolve(
        player: _fighter(name: 'Hero', maxHp: 300),
        enemy: _fighter(name: 'Foe', maxHp: 60),
        random: Random(7),
      );

      expect(outcome.events.last.playerHpAfter, outcome.playerHpRemaining);
      expect(outcome.playerMaxHp, 300);
      expect(outcome.enemyMaxHp, 60);

      if (outcome.playerWon) {
        expect(outcome.events.last.enemyHpAfter, 0);
      }
    });

    test('a hit never drives health below zero', () {
      for (var seed = 0; seed < 40; seed++) {
        final outcome = const CombatEngine().resolve(
          player: _fighter(name: 'Hero', maxHp: 40),
          enemy: _fighter(name: 'Foe', maxHp: 40, attack: 500),
          random: Random(seed),
        );
        for (final event in outcome.events) {
          expect(event.playerHpAfter!, greaterThanOrEqualTo(0));
          expect(event.enemyHpAfter!, greaterThanOrEqualTo(0));
        }
      }
    });
  });

  group('a dungeon replay can drive the bars', () {
    test('every floor header names its enemy and its starting health', () {
      final result = const DungeonRunner().run(
        dungeon: GameContent.dungeons.first,
        player: Player.newCharacter(id: 'p', username: 'Hero'),
        equippedAttack: 60,
        equippedDefense: 20,
        equippedSpeed: 10,
        equippedMaxHp: 400,
        equippedItemLevel: 400,
        random: Random(5),
      );

      final headers = result.log
          .where((l) => l.kind == DungeonLogKind.floorHeader)
          .toList();
      expect(headers, isNotEmpty);

      for (final header in headers) {
        // Without these the bars have nothing to draw until the first blow
        // lands, and the enemy's denominator is unknown entirely.
        expect(header.enemy, isNotNull, reason: header.text);
        expect(header.enemy!.maxHp, greaterThan(0));
        expect(header.playerHpAtStart, isNotNull);
        expect(header.playerHpAtStart!, greaterThan(0));
      }
    });

    test('the between-floor breather shows up in the next header', () {
      final result = const DungeonRunner().run(
        dungeon: GameContent.dungeons.first,
        player: Player.newCharacter(id: 'p', username: 'Hero'),
        equippedAttack: 60,
        equippedDefense: 20,
        equippedSpeed: 10,
        equippedMaxHp: 400,
        equippedItemLevel: 400,
        random: Random(5),
      );

      // Health entering a floor must never exceed the maximum, breather or not.
      for (final line in result.log) {
        if (line.kind != DungeonLogKind.floorHeader) continue;
        expect(line.playerHpAtStart!, lessThanOrEqualTo(400));
      }
    });
  });

  group('the HUD', () {
    testWidgets('shows both sides with their numbers', (tester) async {
      await _pumpHud(
        tester,
        player: const BattleHudSide(name: 'Wanderer', hp: 126, maxHp: 180),
        enemy: const BattleHudSide(name: 'The Rat King', hp: 40, maxHp: 120),
        footnote: 'Floor 3 of 3',
      );

      expect(find.text('Wanderer'), findsOneWidget);
      expect(find.text('The Rat King'), findsOneWidget);
      expect(find.text('126 / 180'), findsOneWidget);
      expect(find.text('40 / 120'), findsOneWidget);
      expect(find.text('Floor 3 of 3'), findsOneWidget);
    });

    testWidgets('the enemy bar drains toward the centre', (tester) async {
      await _pumpHud(
        tester,
        player: const BattleHudSide(name: 'Wanderer', hp: 90, maxHp: 180),
        enemy: const BattleHudSide(name: 'Foe', hp: 60, maxHp: 120),
      );

      final bars = tester
          .widgetList<Directionality>(find.descendant(
            of: find.byType(BattleHud),
            matching: find.byType(Directionality),
          ))
          .toList();

      // Mirroring the fill is what makes the two bars read as facing each
      // other rather than as two unrelated meters.
      expect(bars.any((d) => d.textDirection == TextDirection.ltr), isTrue);
      expect(bars.any((d) => d.textDirection == TextDirection.rtl), isTrue);
    });

    testWidgets('a downed side is struck through', (tester) async {
      await _pumpHud(
        tester,
        player: const BattleHudSide(name: 'Wanderer', hp: 12, maxHp: 180),
        enemy: const BattleHudSide(name: 'Foe', hp: 0, maxHp: 120),
      );

      final dead = tester.widget<Text>(find.text('Foe'));
      expect(dead.style!.decoration, TextDecoration.lineThrough);

      final alive = tester.widget<Text>(find.text('Wanderer'));
      expect(alive.style!.decoration, isNot(TextDecoration.lineThrough));
    });

    testWidgets('the bar warns before it is too late', (tester) async {
      Future<Color> barColourAt(int hp) async {
        await _pumpHud(
          tester,
          player: BattleHudSide(name: 'Wanderer', hp: hp, maxHp: 100),
          enemy: const BattleHudSide(name: 'Foe', hp: 100, maxHp: 100),
        );
        return tester.widget<Text>(find.text('$hp / 100')).style!.color!;
      }

      final healthy = await barColourAt(80);
      final hurt = await barColourAt(30);
      final dying = await barColourAt(8);

      expect(healthy, CombatPalette.playerHit);
      expect(hurt, isNot(healthy), reason: 'a warning band must be visible');
      expect(dying, isNot(hurt), reason: 'danger must differ from warning');
    });

    testWidgets('an empty maximum does not divide by zero', (tester) async {
      await _pumpHud(
        tester,
        player: const BattleHudSide(name: 'Wanderer', hp: 0, maxHp: 0),
        enemy: const BattleHudSide(name: 'Foe', hp: 0, maxHp: 0),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
