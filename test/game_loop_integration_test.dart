@Tags(['integration'])
library;

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/core/domain/player.dart';
import 'package:mmo/core/local/isar_service.dart';
import 'package:mmo/features/activities/data/activity_repository.dart';
import 'package:mmo/features/activities/domain/activity.dart';
import 'package:mmo/features/dungeon/domain/dungeon_runner.dart';
import 'package:mmo/features/inventory/data/inventory_repository.dart';

/// Exercises the real game loop against a real Isar database — not mocks.
/// This is what proves dungeon rewards actually land in the inventory, that
/// equipping changes combat stats, and that gathering timers gate claims.
///
/// Requires the native Isar library (`libisar.dll` on Windows) in the project
/// root. Run with: flutter test test/game_loop_integration_test.dart
void main() {
  late Directory dir;
  late Isar isar;
  late IsarService service;
  late InventoryRepository inventory;
  late ActivityRepository activities;

  const playerId = 'test-player';

  setUpAll(() async {
    await Isar.initializeIsarCore();
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('mmo_loop_');
    // Uses the service's schema list rather than its own copy, so adding a
    // collection cannot silently break these tests.
    isar = await Isar.open(
      IsarService.schemas,
      directory: dir.path,
      name: 'test${dir.path.hashCode}',
    );

    service = IsarService(Future.value(isar));
    inventory = InventoryRepository(service);
    activities = ActivityRepository(service);
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  test('a new character persists and reloads', () async {
    final fresh = Player.newCharacter(id: playerId, username: 'Hero');
    await service.writePlayer(fresh);

    final loaded = await service.readPlayer(playerId);
    expect(loaded, isNotNull);
    expect(loaded!.username, 'Hero');
    expect(loaded.level, 1);
    expect(loaded.energy, Player.maxEnergy);
  });

  test('watchPlayer emits an already-persisted character immediately',
      () async {
    // Regression: the watcher used to rely solely on change events, so a row
    // written before subscription was never emitted and the UI hung on a
    // loading spinner forever.
    await service.writePlayer(
      Player.newCharacter(id: playerId, username: 'Existing'),
    );

    final first = await service
        .watchPlayer(playerId)
        .firstWhere((p) => p != null)
        .timeout(const Duration(seconds: 5));

    expect(first!.username, 'Existing');
  });

  test('watchPlayer emits a character written after subscription', () async {
    final seen = <Player?>[];
    final sub = service.watchPlayer(playerId).listen(seen.add);

    // Let the subscription establish, then write as first-run would.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await service.writePlayer(
      Player.newCharacter(id: playerId, username: 'Latecomer'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await sub.cancel();

    expect(
      seen.whereType<Player>().map((p) => p.username),
      contains('Latecomer'),
    );
  });

  test('dungeon loot lands in the inventory', () async {
    final player = Player.newCharacter(id: playerId, username: 'Hero');
    await service.writePlayer(player);

    // Overpowered so the run reliably completes and drops loot.
    final result = const DungeonRunner().run(
      dungeon: GameContent.dungeons.first,
      player: player,
      equippedAttack: 500,
      equippedDefense: 500,
      equippedSpeed: 100,
      equippedMaxHp: 5000,
      random: Random(1),
    );

    expect(result.victory, isTrue);
    await inventory.addAll(playerId, result.loot);

    final held = await inventory.read(playerId);
    final totalHeld = held.fold<int>(0, (sum, e) => sum + e.quantity);
    expect(totalHeld, result.loot.length);
  });

  test('stacking merges duplicates instead of creating rows', () async {
    await inventory.addAll(playerId, [
      GameContent.items['health_potion']!,
      GameContent.items['health_potion']!,
      GameContent.items['health_potion']!,
    ]);

    final held = await inventory.read(playerId);
    expect(held.length, 1);
    expect(held.single.quantity, 3);
  });

  /// Picks a catalog item by archetype and tier, so these tests survive
  /// content changes as long as the archetype still exists.
  Item pick(ItemArchetype archetype, int tier) => GameContent.items.values
      .firstWhere((i) => i.archetype == archetype && i.tier == tier);

  test('equipping changes effective stats and swaps out the same slot',
      () async {
    final weak = pick(ItemArchetype.oneHandMelee, 2);
    final strong = pick(ItemArchetype.oneHandMelee, 5);
    await inventory.addAll(playerId, [weak, strong]);

    await inventory.equip(playerId, weak);
    var stats = EquippedStats.from(await inventory.read(playerId));
    expect(stats.attack, weak.attackBonus);

    // Equipping a second weapon must unequip the first, not stack both.
    await inventory.equip(playerId, strong);
    stats = EquippedStats.from(await inventory.read(playerId));
    expect(stats.attack, strong.attackBonus,
        reason: 'only one main-hand weapon may be active at a time');

    final equipped = (await inventory.read(playerId)).where((e) => e.isEquipped);
    expect(equipped.length, 1);
  });

  test('armor, weapon and shield can be worn together', () async {
    final sword = pick(ItemArchetype.oneHandMelee, 3);
    final vest = pick(ItemArchetype.leatherArmor, 3);
    final shield = pick(ItemArchetype.shield, 3);
    await inventory.addAll(playerId, [sword, vest, shield]);

    await inventory.equip(playerId, sword);
    await inventory.equip(playerId, vest);
    await inventory.equip(playerId, shield);

    // Every equipped piece contributes to every stat — armor carries a small
    // attack roll and weapons a small defense roll, so the totals are sums
    // across the whole loadout rather than one piece each.
    final stats = EquippedStats.from(await inventory.read(playerId));
    final worn = [sword, vest, shield];
    expect(stats.attack, worn.fold<int>(0, (s, i) => s + i.attackBonus));
    expect(stats.defense, worn.fold<int>(0, (s, i) => s + i.defenseBonus));
    expect(stats.hp, worn.fold<int>(0, (s, i) => s + i.hpBonus));

    final equipped =
        (await inventory.read(playerId)).where((e) => e.isEquipped).toList();
    expect(equipped.length, 3);
  });

  test('a two-hander clears both hands, and a one-hander puts it away',
      () async {
    final sword = pick(ItemArchetype.oneHandMelee, 4);
    final shield = pick(ItemArchetype.shield, 4);
    final greatsword = pick(ItemArchetype.twoHandMelee, 4);
    final vest = pick(ItemArchetype.leatherArmor, 4);
    await inventory.addAll(playerId, [sword, shield, greatsword, vest]);

    await inventory.equip(playerId, sword);
    await inventory.equip(playerId, shield);
    await inventory.equip(playerId, vest);
    expect((await inventory.read(playerId)).where((e) => e.isEquipped).length, 3);

    // The greatsword takes both hands but must leave the armor alone.
    await inventory.equip(playerId, greatsword);
    var equipped =
        (await inventory.read(playerId)).where((e) => e.isEquipped).toList();
    expect(equipped.map((e) => e.item.id).toSet(), {greatsword.id, vest.id});

    // Going back to a one-hander must put the greatsword away.
    await inventory.equip(playerId, sword);
    equipped =
        (await inventory.read(playerId)).where((e) => e.isEquipped).toList();
    expect(equipped.map((e) => e.item.id).toSet(), {sword.id, vest.id});
  });

  test('selling removes the item and reports the gold earned', () async {
    final trout = GameContent.items['river_trout']!;
    await inventory.addAll(playerId, [trout, trout]);

    final earned = await inventory.sell(playerId, trout, 2);
    expect(earned, trout.sellValue * 2);

    final held = await inventory.read(playerId);
    expect(held, isEmpty);
  });

  test('selling more than held fails without changing anything', () async {
    final trout = GameContent.items['river_trout']!;
    await inventory.addAll(playerId, [trout]);

    final earned = await inventory.sell(playerId, trout, 5);
    expect(earned, isNull, reason: 'cannot sell what you do not have');

    final held = await inventory.read(playerId);
    expect(held.single.quantity, 1, reason: 'inventory must be unchanged');
  });

  test('a gathering session cannot be claimed early but can be on time',
      () async {
    final start = DateTime.utc(2026, 1, 1, 12);
    final session = await activities.start(
      ownerId: playerId,
      type: ActivityType.fishing,
      now: start,
    );

    final early = await activities.claim(
      session,
      now: start.add(const Duration(minutes: 1)),
    );
    expect(early, isNull, reason: 'timer must gate the claim');

    final onTime = await activities.claim(
      session,
      now: start.add(ActivityType.fishing.duration),
      random: Random(1),
    );
    expect(onTime, isNotNull);
    expect(onTime!.xp, ActivityType.fishing.xpReward);
  });

  test('a claimed session disappears from the active list', () async {
    final start = DateTime.utc(2026, 1, 1, 12);
    final session = await activities.start(
      ownerId: playerId,
      type: ActivityType.farming,
      now: start,
    );

    expect((await activities.read(playerId)).length, 1);

    await activities.claim(
      session,
      now: start.add(ActivityType.farming.duration),
      random: Random(2),
    );

    expect(await activities.read(playerId), isEmpty);
  });

  test('offline writes queue and can be drained', () async {
    await service.queueAction('player.upsert', '{"id":"$playerId"}');
    await service.queueAction('inventory.upsert', '{"item":"x"}');

    final queued = await service.pendingActions();
    expect(queued.length, 2);

    await service.clearAction(queued.first.isarId);
    expect((await service.pendingActions()).length, 1);
  });

  test('sign-out clears every trace of the local character', () async {
    await service.writePlayer(Player.newCharacter(id: playerId, username: 'X'));
    await inventory.addAll(playerId, [pick(ItemArchetype.oneHandMelee, 1)]);
    await activities.start(ownerId: playerId, type: ActivityType.hunting);
    await service.queueAction('player.upsert', '{}');

    await service.clearAll();

    expect(await service.readPlayer(playerId), isNull);
    expect(await inventory.read(playerId), isEmpty);
    expect(await activities.read(playerId), isEmpty);
    expect(await service.pendingActions(), isEmpty);
  });

  test('full loop: fight, loot, equip, get stronger, level up', () async {
    var player = Player.newCharacter(id: playerId, username: 'Hero');
    await service.writePlayer(player);

    final startingPower = player.power;

    // Fight through the starter dungeon with generous stats.
    final result = const DungeonRunner().run(
      dungeon: GameContent.dungeons.first,
      player: player,
      equippedAttack: 300,
      equippedDefense: 300,
      equippedSpeed: 60,
      equippedMaxHp: 3000,
      random: Random(9),
    );
    expect(result.victory, isTrue);

    // Bank the rewards the way the UI does.
    await inventory.addAll(playerId, result.loot);
    final (levelled, gained) = player.grantXp(result.xpGained);
    player = levelled.copyWith(gold: levelled.gold + result.goldGained);
    await service.writePlayer(player);

    expect(gained, greaterThan(0), reason: 'a full clear should level a level-1 character');

    // Equip the best weapon found, if any.
    final weapons = (await inventory.read(playerId))
        .where((e) => e.item.attackBonus > 0)
        .toList();
    if (weapons.isNotEmpty) {
      weapons.sort((a, b) => b.item.attackBonus.compareTo(a.item.attackBonus));
      await inventory.equip(playerId, weapons.first.item);
    }

    final reloaded = await service.readPlayer(playerId);
    final gear = EquippedStats.from(await inventory.read(playerId));

    expect(reloaded, isNotNull);
    expect(reloaded!.level, greaterThan(1));
    expect(reloaded.gold, greaterThan(50));
    expect(
      reloaded.power + gear.attack,
      greaterThan(startingPower),
      reason: 'the character must be measurably stronger after the run',
    );
  });
}
