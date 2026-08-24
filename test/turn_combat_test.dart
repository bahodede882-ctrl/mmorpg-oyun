import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/attack_roll.dart';
import 'package:mmo/core/domain/battle_action.dart';
import 'package:mmo/core/domain/combat_engine.dart';
import 'package:mmo/features/combat_pvp/domain/battle.dart';

class _LoadedDie implements Random {
  _LoadedDie(this.face);
  final int face;

  @override
  int nextInt(int max) => face <= max ? face - 1 : max - 1;

  @override
  double nextDouble() => 0.5;

  @override
  bool nextBool() => false;
}

Combatant _c({
  String name = 'A',
  int attack = 40,
  int defense = 10,
  int speed = 10,
  int maxHp = 500,
  int critRating = 0,
}) =>
    Combatant(
      name: name,
      maxHp: maxHp,
      attack: attack,
      defense: defense,
      speed: speed,
      critRating: critRating,
      itemLevel: 300,
    );

Fighter _f(Combatant c, {int? hp, BuffSet buffs = BuffSet.none}) =>
    Fighter(combatant: c, hp: hp ?? c.maxHp, buffs: buffs);

void main() {
  const engine = CombatEngine();

  TurnResult turn(
    BattleAction action, {
    BuffSet actorBuffs = BuffSet.none,
    BuffSet targetBuffs = BuffSet.none,
    Random? random,
    Combatant? actor,
  }) =>
      engine.takeTurn(
        actor: _f(actor ?? _c(name: 'Hero'), buffs: actorBuffs),
        target: _f(_c(name: 'Foe'), buffs: targetBuffs),
        action: action,
        side: BattleSide.player,
        random: random ?? _LoadedDie(10),
      );

  group('the four actions', () {
    test('Strike deals damage', () {
      final result = turn(BattleAction.strike);
      expect(result.event.damage, greaterThan(0));
      expect(result.target.hp, lessThan(result.target.combatant.maxHp));
    });

    test('Heavy hits harder than Strike on the same roll', () {
      final light = turn(BattleAction.strike, random: _LoadedDie(12));
      final heavy = turn(BattleAction.heavy, random: _LoadedDie(12));

      expect(heavy.event.damage, greaterThan(light.event.damage));
    });

    test('Heavy is easier to fumble, which is what pays for the damage', () {
      // Same face, and the -4 drops it under the hit threshold.
      final light = turn(BattleAction.strike, random: _LoadedDie(3));
      final heavy = turn(BattleAction.heavy, random: _LoadedDie(3));

      expect(light.event.damage, greaterThan(0));
      expect(heavy.event.damage, 0);
      expect(heavy.event.type, BattleEventType.miss);
    });

    test('Guard deals nothing and sets up a defence', () {
      final result = turn(BattleAction.guard);
      expect(result.event.damage, 0);
      expect(result.actor.buffs.guarded, isTrue);
      expect(result.target.hp, result.target.combatant.maxHp);
    });

    test('Focus stacks, and stops at the cap', () {
      var buffs = BuffSet.none;
      for (var i = 0; i < 6; i++) {
        buffs = turn(BattleAction.focus, actorBuffs: buffs).actor.buffs;
      }
      expect(buffs.focus, BuffSet.maxFocus);
    });
  });

  group('dice buffs', () {
    test('Focus turns into a better roll, and a bigger hit', () {
      final plain = turn(BattleAction.strike, random: _LoadedDie(9));
      final focused = turn(
        BattleAction.strike,
        actorBuffs: const BuffSet(focus: BuffSet.maxFocus),
        random: _LoadedDie(9),
      );

      // The whole point of spending a turn on Focus.
      expect(focused.event.roll!.die.total,
          greaterThan(plain.event.roll!.die.total));
      expect(focused.event.damage, greaterThan(plain.event.damage));
    });

    test('Focus is spent by the attack it improved', () {
      final result = turn(
        BattleAction.strike,
        actorBuffs: const BuffSet(focus: 2),
      );
      expect(result.actor.buffs.focus, 0);
    });

    test('a natural 20 leaves you with momentum', () {
      final result = turn(BattleAction.strike, random: _LoadedDie(20));
      expect(result.event.roll!.isCritical, isTrue);
      expect(result.actor.buffs.momentum, isTrue);
    });

    test('momentum pays out on the next attack, then is gone', () {
      final plain = turn(BattleAction.strike, random: _LoadedDie(11));
      final charged = turn(
        BattleAction.strike,
        actorBuffs: const BuffSet(momentum: true),
        random: _LoadedDie(11),
      );

      expect(charged.event.damage, greaterThan(plain.event.damage));
      expect(charged.actor.buffs.momentum, isFalse);
    });

    test('a natural 1 leaves you exposed', () {
      final result = turn(BattleAction.strike, random: _LoadedDie(1));
      expect(result.event.type, BattleEventType.miss);
      expect(result.actor.buffs.exposed, isTrue);
    });

    test('Guard halves the blow, and Exposed sharpens it', () {
      final plain = turn(BattleAction.strike, random: _LoadedDie(11));
      final guarded = turn(
        BattleAction.strike,
        targetBuffs: const BuffSet(guarded: true),
        random: _LoadedDie(11),
      );
      final exposed = turn(
        BattleAction.strike,
        targetBuffs: const BuffSet(exposed: true),
        random: _LoadedDie(11),
      );

      expect(guarded.event.damage, lessThan(plain.event.damage));
      expect(exposed.event.damage, greaterThan(plain.event.damage));
    });

    test('defensive states resolve when the blow lands', () {
      final result = turn(
        BattleAction.strike,
        targetBuffs: const BuffSet(guarded: true, exposed: true),
      );
      expect(result.target.buffs.guarded, isFalse);
      expect(result.target.buffs.exposed, isFalse);
    });
  });

  group('the band is readable off the damage die', () {
    test('every landing roll carries a band that is never critical', () {
      final random = Random(5);
      for (var i = 0; i < 500; i++) {
        final roll = engine.rollAttack(_c(), _c(), random);
        expect(roll.band, isNot(AttackOutcome.critical));
        if (roll.isMiss) {
          expect(roll.band, AttackOutcome.miss);
        } else {
          expect(roll.band.lands, isTrue);
        }
      }
    });

    test('speed does not decide the band', () {
      // Reading the band off the attack die tied it to the speed gap and
      // handed the slowest build an unloseable matchup. It has its own die.
      int strongCount(int attackerSpeed) {
        final random = Random(3);
        var strong = 0;
        for (var i = 0; i < 4000; i++) {
          final roll = engine.rollAttack(
            _c(speed: attackerSpeed),
            _c(speed: 10),
            random,
          );
          if (roll.band == AttackOutcome.strong) strong++;
        }
        return strong;
      }

      final slow = strongCount(1);
      final fast = strongCount(30);
      // Within sampling noise of each other, not systematically apart.
      expect((slow - fast).abs(), lessThan(300));
    });
  });

  group('choices are additive on the fight that was always simulated', () {
    test('Strike with no buffs is the auto-resolver, exactly', () {
      // Both engines walk the same random stream, so a seeded turn-by-turn
      // fight of pure Strikes must land the same damage as resolve().
      final auto = engine.resolve(
        player: _c(name: 'Hero', maxHp: 300),
        enemy: _c(name: 'Foe', maxHp: 300),
        random: Random(21),
      );

      var actor = _f(_c(name: 'Hero', maxHp: 300));
      var target = _f(_c(name: 'Foe', maxHp: 300));
      final manual = <int>[];
      final random = Random(21);
      var playerActs = true;

      while (!actor.isDown && !target.isDown && manual.length < 60) {
        final result = engine.takeTurn(
          actor: playerActs ? actor : target,
          target: playerActs ? target : actor,
          action: BattleAction.strike,
          side: playerActs ? BattleSide.player : BattleSide.opponent,
          random: random,
        );
        if (playerActs) {
          actor = result.actor;
          target = result.target;
        } else {
          target = result.actor;
          actor = result.target;
        }
        manual.add(result.event.damage);
        playerActs = !playerActs;
      }

      final autoDamage = [
        for (final e in auto.events)
          if (e.roll != null) e.damage,
      ];

      expect(manual.take(autoDamage.length), autoDamage);
    });
  });

  group('the enemy is readable', () {
    test('it guards when badly hurt and never when healthy', () {
      final random = Random(8);
      final foe = _f(_c(name: 'Foe'));

      var guardsWhenHealthy = 0;
      for (var i = 0; i < 300; i++) {
        final action = engine.chooseEnemyAction(
          _f(_c(name: 'Foe'), hp: 500),
          foe,
          random,
        );
        if (action == BattleAction.guard) guardsWhenHealthy++;
      }
      expect(guardsWhenHealthy, 0);

      var guardsWhenHurt = 0;
      for (var i = 0; i < 300; i++) {
        final action = engine.chooseEnemyAction(
          _f(_c(name: 'Foe'), hp: 40),
          foe,
          random,
        );
        if (action == BattleAction.guard) guardsWhenHurt++;
      }
      expect(guardsWhenHurt, greaterThan(0));
    });

    test('it only ever picks a real action', () {
      final random = Random(2);
      for (var i = 0; i < 400; i++) {
        final action = engine.chooseEnemyAction(
          _f(_c(name: 'Foe'), hp: 1 + random.nextInt(500)),
          _f(_c()),
          random,
        );
        expect(BattleAction.values, contains(action));
      }
    });
  });
}
