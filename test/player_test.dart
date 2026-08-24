import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/player.dart';

Player _player({
  int level = 1,
  int xp = 0,
  int energy = 100,
  DateTime? updatedAt,
  int rolls = Player.maxRolls,
  DateTime? rollsUpdatedAt,
}) {
  return Player(
    id: 'p1',
    username: 'Tester',
    level: level,
    xp: xp,
    gold: 0,
    gems: 0,
    energy: energy,
    hp: 100,
    attack: 10,
    defense: 5,
    speed: 5,
    pvpRating: 1000,
    energyUpdatedAt: updatedAt ?? DateTime.utc(2026, 1, 1, 12),
    rolls: rolls,
    rollsUpdatedAt: rollsUpdatedAt ?? updatedAt ?? DateTime.utc(2026, 1, 1, 12),
  );
}

void main() {
  group('energy regeneration', () {
    final base = DateTime.utc(2026, 1, 1, 12);

    test('regenerates one point per minute', () {
      final player = _player(energy: 50, updatedAt: base);
      expect(player.currentEnergy(base.add(const Duration(minutes: 10))), 60);
    });

    test('never exceeds the cap', () {
      final player = _player(energy: 95, updatedAt: base);
      expect(
        player.currentEnergy(base.add(const Duration(days: 5))),
        Player.maxEnergy,
      );
    });

    test('never drops below zero', () {
      final player = _player(energy: 0, updatedAt: base);
      expect(player.currentEnergy(base), 0);
    });

    test('reports zero wait time when already full', () {
      final player = _player(energy: 100, updatedAt: base);
      expect(player.timeToFullEnergy(base), Duration.zero);
    });

    test('reports the remaining wait when partially drained', () {
      final player = _player(energy: 90, updatedAt: base);
      expect(player.timeToFullEnergy(base), const Duration(minutes: 10));
    });
  });

  group('travel roll regeneration', () {
    final base = DateTime.utc(2026, 1, 1, 12);

    test('regenerates one roll per interval', () {
      final player = _player(rolls: 2, rollsUpdatedAt: base);
      final later = base.add(Duration(seconds: Player.secondsPerRoll * 5));
      expect(player.currentRolls(later), 7);
    });

    test('never exceeds the cap', () {
      final player = _player(rolls: Player.maxRolls - 2, rollsUpdatedAt: base);
      expect(
        player.currentRolls(base.add(const Duration(days: 2))),
        Player.maxRolls,
      );
    });

    test('reports the wait until the next roll', () {
      final player = _player(rolls: 0, rollsUpdatedAt: base);
      final wait = player.timeToNextRoll(base);
      expect(wait.inSeconds, inInclusiveRange(1, Player.secondsPerRoll));
    });

    test('a full bar has no wait', () {
      final player = _player(rolls: Player.maxRolls, rollsUpdatedAt: base);
      expect(player.timeToNextRoll(base), Duration.zero);
    });

    test('a fresh character starts with a full bar', () {
      expect(Player.newCharacter(id: 'x', username: 'N').rolls, Player.maxRolls);
    });
  });

  group('xp and levelling', () {
    test('gaining less than a level keeps the level', () {
      final (updated, gained) = _player().grantXp(50);
      expect(gained, 0);
      expect(updated.level, 1);
      expect(updated.xp, 50);
    });

    test('crossing the threshold levels up and carries the remainder', () {
      // Level 1 needs 100 xp.
      final (updated, gained) = _player().grantXp(130);
      expect(gained, 1);
      expect(updated.level, 2);
      expect(updated.xp, 30);
    });

    test('a huge xp grant rolls multiple levels at once', () {
      final (updated, gained) = _player().grantXp(10000);
      expect(gained, greaterThan(1));
      expect(updated.level, greaterThan(2));
      // Whatever level it lands on, leftover xp must be below that level's cost.
      expect(updated.xp, lessThan(Player.xpForLevel(updated.level)));
    });

    test('levelling raises combat stats', () {
      final before = _player();
      final (after, gained) = before.grantXp(500);

      expect(gained, greaterThan(0));
      expect(after.attack, greaterThan(before.attack));
      expect(after.defense, greaterThan(before.defense));
    });

    test('xp is never left negative', () {
      final (updated, _) = _player().grantXp(0);
      expect(updated.xp, greaterThanOrEqualTo(0));
    });
  });

  test('power scales with stats and level', () {
    final weak = _player(level: 1);
    final strong = _player(level: 20);
    expect(strong.power, greaterThan(weak.power));
  });

  test('a new character starts with sane defaults', () {
    final fresh = Player.newCharacter(id: 'x', username: 'New');
    expect(fresh.level, 1);
    expect(fresh.energy, Player.maxEnergy);
    expect(fresh.isInGuild, isFalse);
    expect(fresh.power, greaterThan(0));
  });

  test('copyWith can clear the guild without clobbering other fields', () {
    final inGuild = _player().copyWith(guildId: 'g1', gold: 500);
    expect(inGuild.isInGuild, isTrue);

    final left = inGuild.copyWith(clearGuild: true);
    expect(left.isInGuild, isFalse);
    expect(left.gold, 500);
  });
}
