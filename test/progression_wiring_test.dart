@Tags(['integration'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/core/local/cached_models.dart';
import 'package:mmo/core/local/isar_service.dart';
import 'package:mmo/core/providers/progression_providers.dart';
import 'package:mmo/core/providers/progression_recorder.dart';
import 'package:mmo/features/objectives/data/objective_content.dart';
import 'package:mmo/features/objectives/domain/objective.dart';
import 'package:mmo/features/profession/domain/profession.dart';
import 'package:mmo/features/world/data/world_content.dart';

/// Proves that gameplay events actually reach tasks, quests, and professions.
///
/// Screens used to render progression that never moved: the models, storage
/// and UI all existed but nothing called them. These tests pin the wiring down
/// at the layer the screens call, so a refactor that drops a call site fails
/// here rather than shipping counters stuck on zero.
void main() {
  late Directory dir;
  late Isar isar;
  late IsarService service;
  late ProgressionRecorder recorder;

  const playerId = 'test-player';

  /// A recorder for a player wearing gear of [itemLevel]. Story gates are
  /// evaluated against it, so tests can walk the chain deliberately.
  ProgressionRecorder recorderAt(int itemLevel) => ProgressionRecorder(
        ObjectiveController(service, playerId),
        ProfessionController(service, playerId),
        playerItemLevel: itemLevel,
      );

  setUpAll(() async {
    await Isar.initializeIsarCore();
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('mmo_prog_');
    isar = await Isar.open(
      IsarService.schemas,
      directory: dir.path,
      name: 'test${dir.path.hashCode}',
    );
    service = IsarService(Future.value(isar));
    recorder = recorderAt(9999);
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  Future<int> progressOf(String objectiveId) async {
    final rows =
        await isar.cachedObjectives.filter().ownerIdEqualTo(playerId).findAll();
    for (final row in rows) {
      if (row.objectiveId == objectiveId) return row.progress;
    }
    return 0;
  }

  Future<int> xpOf(ProfessionKind kind) async {
    final rows =
        await isar.cachedProfessions.filter().ownerIdEqualTo(playerId).findAll();
    for (final row in rows) {
      if (row.kind == kind.name) return row.xp;
    }
    return 0;
  }

  Item material(String id) => GameContent.itemById(id)!;

  group('travel', () {
    test('walking advances both the daily task and the story quest', () async {
      for (var i = 0; i < 12; i++) {
        await recorder.walked();
      }

      // One event, every objective that tracks it. The call site does not know
      // which objectives exist.
      expect(await progressOf('daily_walk'), 12);
      expect(await progressOf('story_1'), 12);
    });

    test('winning a fight advances the daily, losing does not', () async {
      await recorder.wonFight();
      await recorder.wonFight();
      expect(await progressOf('daily_fights'), 2);

      // There is no `lostFight`; a defeat simply never reaches the recorder.
      expect(await progressOf('daily_walk'), 0);
    });
  });

  group('gathering', () {
    test('a harvest advances the task and trains the matching skill', () async {
      await recorder.gathered(material('river_trout'), 3);

      expect(await progressOf('daily_gather'), 3);
      expect(
        await xpOf(ProfessionKind.fishing),
        ProgressionRecorder.gatherXpFor(material('river_trout')) * 3,
      );
      expect(await xpOf(ProfessionKind.hunting), 0);
    });

    test('rarer materials pay more per unit', () {
      final trout = ProgressionRecorder.gatherXpFor(material('river_trout'));
      final scale = ProgressionRecorder.gatherXpFor(material('wyrm_scale'));

      expect(scale, greaterThan(trout * 3));
      // ...but not so much more that early nodes become worthless. Sell value
      // differs by 66x; XP must not.
      expect(scale, lessThan(trout * 10));
    });

    test('equipment is loot, not a harvest', () async {
      final sword = GameContent.items.values
          .firstWhere((i) => i.archetype == ItemArchetype.oneHandMelee);

      await recorder.gathered(sword, 1);

      expect(await progressOf('daily_gather'), 0);
      for (final kind in ProfessionKind.values) {
        expect(await xpOf(kind), 0, reason: '${kind.name} should be untouched');
      }
    });

    test('a mixed haul trains each skill it actually contains', () async {
      await recorder.gatheredAll([
        material('river_trout'),
        material('river_trout'),
        material('boar_hide'),
        material('iron_ore'),
      ]);

      expect(await progressOf('daily_gather'), 4);
      expect(
        await xpOf(ProfessionKind.fishing),
        ProgressionRecorder.gatherXpFor(material('river_trout')) * 2,
      );
      expect(
        await xpOf(ProfessionKind.hunting),
        ProgressionRecorder.gatherXpFor(material('boar_hide')),
      );
      expect(
        await xpOf(ProfessionKind.mining),
        ProgressionRecorder.gatherXpFor(material('iron_ore')),
      );
      expect(await xpOf(ProfessionKind.farming), 0);
    });
  });

  group('dungeons', () {
    test('a clear advances the weekly and the story quest', () async {
      await recorder.clearedDungeon();

      expect(await progressOf('weekly_dungeons'), 1);
      expect(await progressOf('story_3'), 1);
    });
  });

  group('crafting', () {
    test('a craft advances the task and trains the profession', () async {
      await recorder.crafted(ProfessionKind.smithing, 40);

      expect(await progressOf('weekly_craft'), 1);
      expect(await progressOf('story_4'), 1);
      expect(await xpOf(ProfessionKind.smithing), 40);
    });

    test('enchanting trains alchemy without counting as a craft', () async {
      await recorder.enchanted(500);

      expect(await xpOf(ProfessionKind.alchemy), 500);
      expect(await progressOf('weekly_craft'), 0);
    });
  });

  group('item level', () {
    test('is a high-water mark, not a running total', () async {
      await recorder.reachedItemLevel(300);
      expect(await progressOf('story_2'), 300);

      // Equipping three 300 pieces in a row is still item level 300.
      await recorder.reachedItemLevel(300);
      await recorder.reachedItemLevel(300);
      expect(await progressOf('story_2'), 300);
    });

    test('does not regress when gear is swapped down', () async {
      await recorder.reachedItemLevel(650);
      expect(await progressOf('story_5'), 650);

      // Selling the good sword must not un-complete a claimed quest.
      await recorder.reachedItemLevel(200);
      expect(await progressOf('story_5'), 650);
    });
  });

  group('content reachability', () {
    test('every gathering profession has at least one node in the world', () {
      final reachable = <ProfessionKind>{
        for (final id in WorldContent.resourceNodes.keys)
          if (ProgressionRecorder.gatheringSkills[id] != null)
            ProgressionRecorder.gatheringSkills[id]!,
      };

      final gathering =
          ProfessionKind.values.where((k) => k.isGathering).toSet();

      // Mining and woodcutting shipped with no source at all: both were listed
      // on the profession screen and could never be levelled.
      expect(reachable, containsAll(gathering));
    });

    test('every world node yields a material that trains something', () {
      for (final id in WorldContent.resourceNodes.keys) {
        final item = GameContent.itemById(id);
        expect(item, isNotNull, reason: '$id has no item definition');
        expect(item!.archetype, ItemArchetype.material, reason: id);
        expect(ProgressionRecorder.gatheringSkills[id], isNotNull,
            reason: '$id trains no profession');
      }
    });

    test('every objective kind has a recorder path', () {
      // A kind with no call site is a task that can never complete. This set is
      // the contract: adding a kind forces a decision about who reports it.
      const wired = {
        ObjectiveKind.travelRolls,
        ObjectiveKind.winFights,
        ObjectiveKind.clearDungeon,
        ObjectiveKind.gatherItems,
        ObjectiveKind.craftItems,
        ObjectiveKind.reachItemLevel,
      };

      expect(wired, containsAll(ObjectiveKind.values));
      for (final objective in ObjectiveContent.all) {
        expect(wired, contains(objective.kind), reason: objective.id);
      }
    });
  });

  group('story gating', () {
    test('a locked quest banks no progress', () async {
      // "The Warren Beneath" needs item level 250.
      await recorderAt(50).clearedDungeon();

      expect(await progressOf('story_3'), 0);
      // The weekly has no gate, so the same clear still counts there.
      expect(await progressOf('weekly_dungeons'), 1);
    });

    test('a quest cannot be pre-completed before it unlocks', () async {
      final poor = recorderAt(50);
      for (var i = 0; i < 5; i++) {
        await poor.clearedDungeon();
      }
      expect(await progressOf('story_3'), 0);

      // Reaching the gate does not retroactively hand over the five clears.
      await recorderAt(300).clearedDungeon();
      expect(await progressOf('story_3'), 1);
    });

    test('reaching a gate is judged on the level being reported', () async {
      // The equip that crosses 100 is the same event that should register on
      // the quest gated at 100, so the recorder must not be judged on the
      // stats it was built with.
      await recorderAt(0).reachedItemLevel(150);

      expect(await progressOf('story_2'), 150);
    });

    test('ungated dailies are unaffected by item level', () async {
      await recorderAt(0).walked(rolls: 7);

      expect(await progressOf('daily_walk'), 7);
      expect(await progressOf('story_1'), 7);
    });
  });
}
