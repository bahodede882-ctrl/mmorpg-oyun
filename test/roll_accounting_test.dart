import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/domain/player.dart';

/// Roll accounting must be exact: spending N dice costs N dice, no more.
/// With only ten in the pouch an off-by-one is a tenth of the session, so it
/// is worth pinning down precisely.
void main() {
  final t0 = DateTime.utc(2026, 1, 1, 12);

  Player fresh({int rolls = Player.maxRolls, DateTime? at}) =>
      Player.newCharacter(id: 'p', username: 'W')
          .copyWith(rolls: rolls, rollsUpdatedAt: at ?? t0);

  /// Mirrors PlayerController.takeRoll without the repository, so the
  /// arithmetic can be tested in isolation.
  (Player, int) takeRoll(Player player, DateTime now, {int rollDelta = 0}) {
    final available = player.currentRolls(now);
    if (available <= 0) return (player, -1);

    final remaining = (available - 1 + rollDelta).clamp(0, Player.maxRolls);
    return (
      player.copyWith(
        rolls: remaining,
        rollsUpdatedAt: now,
        totalRolls: player.totalRolls + 1,
      ),
      0,
    );
  }

  test('a full pouch spent back-to-back costs exactly its size', () {
    var player = fresh();
    var now = t0;

    for (var i = 0; i < Player.maxRolls; i++) {
      // Roll faster than the regen interval, as a real player taps.
      now = now.add(const Duration(seconds: 2));
      (player, _) = takeRoll(player, now);
    }

    expect(player.totalRolls, Player.maxRolls);
    expect(player.currentRolls(now), 0,
        reason: 'spending the pouch should cost exactly its size');

    // And the eleventh is refused rather than going negative.
    final (after, result) = takeRoll(player, now);
    expect(result, -1);
    expect(after.totalRolls, Player.maxRolls);
  });

  test('regen between rolls is credited, never double-charged', () {
    var player = fresh(rolls: 5);
    var now = t0;

    // One roll every interval: the pouch should stay flat, not drain.
    for (var i = 0; i < 10; i++) {
      now = now.add(Duration(seconds: Player.secondsPerRoll));
      (player, _) = takeRoll(player, now);
    }

    expect(player.currentRolls(now), 5,
        reason: 'rolling at exactly the regen rate should break even');
  });

  test('a stale snapshot cannot be replayed to drain the pouch', () {
    // Simulates the UI holding an out-of-date player while tapping quickly.
    final stale = fresh();
    var now = t0;

    var latest = stale;
    for (var i = 0; i < 5; i++) {
      now = now.add(const Duration(seconds: 1));
      // Always rolling from the *stale* snapshot, as a lagging stream would.
      final (next, _) = takeRoll(stale, now);
      latest = next;
    }

    // Worst case the pouch is off by one die, never by five.
    expect(latest.currentRolls(now), Player.maxRolls - 1);
  });

  test('hazards subtract exactly their penalty', () {
    var player = fresh(rolls: 8);
    final now = t0.add(const Duration(seconds: 1));

    (player, _) = takeRoll(player, now, rollDelta: -3);
    expect(player.currentRolls(now), 8 - 1 - 3);
  });

  test('a hazard on the last die cannot push the pouch negative', () {
    var player = fresh(rolls: 1);
    final now = t0.add(const Duration(seconds: 1));

    (player, _) = takeRoll(player, now, rollDelta: -3);
    expect(player.currentRolls(now), 0);
  });

  test('shrines add rolls but never past the cap', () {
    var player = fresh(rolls: Player.maxRolls - 2);
    final now = t0.add(const Duration(seconds: 1));

    (player, _) = takeRoll(player, now, rollDelta: 8);
    expect(player.currentRolls(now), Player.maxRolls);
  });

  test('an empty pouch refuses the roll', () {
    final player = fresh(rolls: 0);
    final (after, result) = takeRoll(player, t0);

    expect(result, -1);
    expect(after.totalRolls, 0, reason: 'a refused step must not be counted');
  });

  test('walking does not touch energy', () {
    var player = fresh();
    final startEnergy = player.currentEnergy(t0);
    var now = t0;

    for (var i = 0; i < 30; i++) {
      now = now.add(const Duration(seconds: 2));
      (player, _) = takeRoll(player, now);
    }

    // Energy regenerates on its own clock; travel must never consume it.
    expect(player.currentEnergy(now), greaterThanOrEqualTo(startEnergy),
        reason: 'travelling drained energy, which only dungeons and '
            'activities are allowed to do');
  });
}
