import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/combat_engine.dart';
import 'package:mmo/features/combat_pvp/domain/battle.dart';

Combatant _fighter({
  String name = 'A',
  int hp = 100,
  int attack = 20,
  int defense = 10,
  int speed = 5,
}) =>
    Combatant(name: name, maxHp: hp, attack: attack, defense: defense, speed: speed);

void main() {
  const engine = CombatEngine();

  test('a vastly stronger combatant reliably wins', () {
    var wins = 0;
    for (var seed = 0; seed < 50; seed++) {
      final outcome = engine.resolve(
        player: _fighter(attack: 60, defense: 30, hp: 300),
        enemy: _fighter(name: 'B', attack: 5, defense: 1, hp: 40),
        random: Random(seed),
      );
      if (outcome.playerWon) wins++;
    }
    expect(wins, 50, reason: 'a 10x stat advantage should never lose');
  });

  test('the same seed produces an identical battle', () {
    final a = engine.resolve(
      player: _fighter(),
      enemy: _fighter(name: 'B'),
      random: Random(1234),
    );
    final b = engine.resolve(
      player: _fighter(),
      enemy: _fighter(name: 'B'),
      random: Random(1234),
    );

    expect(a.playerWon, b.playerWon);
    expect(a.turnsTaken, b.turnsTaken);
    expect(a.playerHpRemaining, b.playerHpRemaining);
    expect(
      a.events.map((e) => e.message).toList(),
      b.events.map((e) => e.message).toList(),
    );
  });

  test('damage is never zero or negative even against huge defense', () {
    final outcome = engine.resolve(
      player: _fighter(attack: 1),
      enemy: _fighter(name: 'Wall', defense: 10000, hp: 50),
      random: Random(7),
    );

    final hits = outcome.events.where(
      (e) => e.type == BattleEventType.attack || e.type == BattleEventType.critical,
    );

    expect(hits, isNotEmpty);
    for (final hit in hits) {
      expect(hit.damage, greaterThan(0));
    }
  });

  test('battles terminate rather than looping forever', () {
    // Two immovable objects: high defense, low attack.
    final outcome = engine.resolve(
      player: _fighter(attack: 1, defense: 9999, hp: 99999),
      enemy: _fighter(name: 'B', attack: 1, defense: 9999, hp: 99999),
      random: Random(3),
    );

    expect(outcome.turnsTaken, lessThanOrEqualTo(60));
    expect(outcome.playerWon, isFalse, reason: 'a stalemate is not a win');
  });

  test('the faster combatant strikes first', () {
    final outcome = engine.resolve(
      player: _fighter(speed: 30),
      enemy: _fighter(name: 'Slow', speed: 1),
      random: Random(11),
    );

    expect(outcome.events.first.actor, BattleSide.player);
  });

  test('a battle always ends with exactly one victory or defeat event', () {
    for (var seed = 0; seed < 25; seed++) {
      final outcome = engine.resolve(
        player: _fighter(),
        enemy: _fighter(name: 'B', attack: 22),
        random: Random(seed),
      );

      final terminal = outcome.events.where(
        (e) => e.type == BattleEventType.victory || e.type == BattleEventType.defeat,
      );

      expect(terminal.length, 1);
      expect(outcome.events.last, terminal.single);
    }
  });

  test('starting HP is respected so dungeon floors carry damage forward', () {
    final outcome = engine.resolve(
      player: _fighter(hp: 200),
      enemy: _fighter(name: 'B', attack: 1, defense: 1, hp: 1),
      random: Random(5),
      playerStartingHp: 30,
    );

    expect(outcome.playerHpRemaining, lessThanOrEqualTo(30));
  });
}
