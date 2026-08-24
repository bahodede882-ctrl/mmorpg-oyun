import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/data/game_content.dart';
import '../../../../core/domain/attack_roll.dart';
import '../../../../core/domain/item.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/progression_recorder.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/battle_hud.dart';
import '../../../../shared/widgets/dice_roll_view.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../../combat_pvp/domain/battle.dart';
import '../../domain/dungeon.dart';
import '../../domain/dungeon_runner.dart';

/// Plays back a resolved dungeon run one line at a time.
///
/// The whole run is computed up-front by [DungeonRunner], then revealed on a
/// timer — so the outcome cannot change based on how long the player watches,
/// and leaving the screen early never corrupts the result.
class DungeonRunScreen extends ConsumerStatefulWidget {
  const DungeonRunScreen({required this.dungeonId, super.key});

  final String dungeonId;

  @override
  ConsumerState<DungeonRunScreen> createState() => _DungeonRunScreenState();
}

class _DungeonRunScreenState extends ConsumerState<DungeonRunScreen> {
  DungeonResult? _result;
  final _revealed = <DungeonLogLine>[];
  final _scrollController = ScrollController();
  Timer? _ticker;

  /// One line per beat. Long enough for the die to finish tumbling and be
  /// read before the next one lands.
  static const _beat = Duration(milliseconds: 620);
  bool _running = false;
  bool _rewardsApplied = false;
  String? _error;

  /// The fight the HUD is currently drawing. Updated as the replay crosses
  /// floor headers rather than derived from the whole log, so the bars follow
  /// the playback instead of jumping to the final state.
  Combatant? _enemy;
  int _enemyHp = 0;
  int _playerHp = 0;
  int _floor = 0;
  BattleFlash? _flash;

  Dungeon? get _dungeon => GameContent.dungeonById(widget.dungeonId);

  @override
  void dispose() {
    _ticker?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  /// Keeps the newest line visible as the log reveals. Without this the view
  /// stays pinned at floor 1 and the player never sees the boss fight.
  void _scrollToLatest() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _start() async {
    final dungeon = _dungeon;
    final player = ref.read(playerProvider).value;
    final stats = ref.read(effectiveStatsProvider);

    if (dungeon == null || player == null || stats == null) return;

    final spent = await ref
        .read(playerControllerProvider.notifier)
        .spendEnergy(player, dungeon.energyCost);

    if (!spent) {
      setState(() => _error = 'Not enough energy to enter.');
      return;
    }

    final result = const DungeonRunner().run(
      dungeon: dungeon,
      player: player,
      equippedAttack: stats.attack,
      equippedDefense: stats.defense,
      equippedSpeed: stats.speed,
      equippedMaxHp: stats.maxHp,
      equippedCritRating: stats.critRating,
      equippedItemLevel: stats.itemLevel,
    );

    setState(() {
      _result = result;
      _running = true;
      _revealed.clear();
      _error = null;
      _enemy = null;
      _enemyHp = 0;
      _floor = 0;
      _flash = null;
      _playerHp = stats.maxHp;
    });

    _playback(result);
  }

  void _playback(DungeonResult result) {
    var index = 0;
    _ticker?.cancel();
    _ticker = Timer.periodic(_beat, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (index >= result.log.length) {
        timer.cancel();
        setState(() => _running = false);
        unawaited(_applyRewards(result));
        return;
      }

      final line = result.log[index];
      index++;

      // Sound follows the roll, not the wording. This used to sniff the text
      // for 'finds the gap', which silently stopped working whenever the
      // combat prose was reworded.
      final audio = ref.read(audioServiceProvider);
      switch (line.roll?.outcome) {
        case AttackOutcome.critical:
          unawaited(audio.play(Sfx.crit));
        case AttackOutcome.strong:
        case AttackOutcome.hit:
        case AttackOutcome.glancing:
          unawaited(audio.play(Sfx.hit));
        case AttackOutcome.miss || null:
          break;
      }

      setState(() {
        _revealed.add(line);
        _advanceHud(line, index);
      });
      _scrollToLatest();
    });
  }

  /// Pulls the health bars forward one line.
  ///
  /// Everything the HUD shows comes off the log itself, so the bars can never
  /// disagree with the text beside them.
  void _advanceHud(DungeonLogLine line, int index) {
    if (line.kind == DungeonLogKind.floorHeader) {
      _enemy = line.enemy;
      _enemyHp = line.enemy?.maxHp ?? 0;
      _playerHp = line.playerHpAtStart ?? _playerHp;
      _floor++;
      _flash = null;
      return;
    }

    final event = line.event;
    if (event == null) return;

    final tookDamage = event.damage > 0;
    _playerHp = event.playerHpAfter ?? _playerHp;
    _enemyHp = event.enemyHpAfter ?? _enemyHp;

    // The flash belongs over whoever *took* the hit, which is the side that
    // did not act.
    _flash = tookDamage
        ? BattleFlash(
            side: event.actor == BattleSide.player
                ? BattleSide.opponent
                : BattleSide.player,
            damage: event.damage,
            isCritical: event.type == BattleEventType.critical,
            key: ValueKey(index),
          )
        : null;
  }

  /// Rewards are applied exactly once, after playback finishes.
  Future<void> _applyRewards(DungeonResult result) async {
    if (_rewardsApplied) return;
    _rewardsApplied = true;

    final player = ref.read(playerProvider).value;
    final playerId = ref.read(currentPlayerIdProvider);
    if (player == null || playerId == null) return;

    final levelsGained = await ref
        .read(playerControllerProvider.notifier)
        .grantRewards(player, xp: result.xpGained, gold: result.goldGained);

    if (result.loot.isNotEmpty) {
      await ref.read(inventoryRepositoryProvider).addAll(playerId, result.loot);
    }

    // Only a clear counts. Being driven back on floor four is not a delve
    // completed, however much of the log the player watched.
    if (result.victory) {
      await ref.read(progressionRecorderProvider).clearedDungeon();
    }

    final audio = ref.read(audioServiceProvider);
    if (levelsGained > 0) {
      unawaited(audio.play(Sfx.levelUp));
    } else {
      unawaited(audio.play(result.victory ? Sfx.victory : Sfx.defeat));
    }

    if (!mounted) return;
    if (levelsGained > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            levelsGained == 1
                ? 'Level up! You are now level ${player.level + 1}.'
                : 'Level up! +$levelsGained levels.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dungeon = _dungeon;
    if (dungeon == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.help_outline,
          title: 'Unknown dungeon',
        ),
      );
    }

    final result = _result;

    return Scaffold(
      appBar: AppBar(title: Text(dungeon.name)),
      body: result == null ? _buildBriefing(dungeon) : _buildRun(result),
    );
  }

  Widget _buildBriefing(Dungeon dungeon) {
    final theme = Theme.of(context);
    final stats = ref.watch(effectiveStatsProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(dungeon.description, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('You will face', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Text('${dungeon.floors} floors, ending with a boss.',
                    style: theme.textTheme.bodySmall),
                const Divider(height: 24),
                Text('Your loadout', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                if (stats != null)
                  Text(
                    'ATK ${stats.attack} · DEF ${stats.defense} · '
                    'SPD ${stats.speed} · HP ${stats.maxHp}',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.local_fire_department_outlined),
          label: Text('Descend · ${dungeon.energyCost} energy'),
        ),
      ],
    );
  }

  Widget _buildRun(DungeonResult result) {
    final theme = Theme.of(context);
    final player = ref.watch(playerProvider).value;
    final stats = ref.watch(effectiveStatsProvider);
    final enemy = _enemy;

    return Column(
      children: [
        if (enemy != null)
          BattleHud(
            player: BattleHudSide(
              name: player?.username ?? 'You',
              hp: _playerHp,
              maxHp: stats?.maxHp ?? _playerHp,
              subtitle: stats == null ? null : 'iLvl ${stats.itemLevel}',
            ),
            enemy: BattleHudSide(
              name: enemy.name,
              hp: _enemyHp,
              maxHp: enemy.maxHp,
              subtitle: 'iLvl ${enemy.itemLevel}',
            ),
            flash: _flash,
            footnote: 'Floor $_floor of ${_dungeon?.floors ?? _floor}',
          ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _revealed.length,
            itemBuilder: (context, index) {
              final line = _revealed[index];
              final roll = line.roll;

              // Only the newest line tumbles. Re-animating everything on every
              // rebuild would have the whole log rolling at once.
              final isNewest = index == _revealed.length - 1;

              if (roll != null) {
                return DiceCombatLine(
                  // Keyed by position so Flutter does not recycle a settled
                  // die into a new line and skip its animation.
                  key: ValueKey(index),
                  roll: roll,
                  message: line.text,
                  animate: isNewest,
                  side: line.event?.actor ?? BattleSide.player,
                );
              }

              final isHeader = line.kind == DungeonLogKind.floorHeader;

              // Victory and defeat carry an actor but no die, so they still
              // get the side colour -- otherwise the one line that says who
              // won is the only uncoloured line in the fight.
              final actor = line.event?.actor;

              return Padding(
                padding: EdgeInsets.only(top: isHeader ? 18 : 4, bottom: 2),
                child: Text(
                  isHeader ? '— ${line.text} —' : line.text,
                  style: isHeader
                      ? theme.textTheme.titleSmall
                      : theme.textTheme.bodyMedium?.copyWith(
                          color: switch (line.kind) {
                            DungeonLogKind.loot => const Color(0xFF4FC3F7),
                            DungeonLogKind.strike when actor != null =>
                              CombatPalette.hit(actor),
                            _ => null,
                          },
                          fontWeight: actor != null ? FontWeight.w600 : null,
                        ),
                ).animate().fadeIn(duration: 200.ms).slideX(begin: 0.05, end: 0),
              );
            },
          ),
        ),
        if (!_running) _buildSummary(result),
      ],
    );
  }

  Widget _buildSummary(DungeonResult result) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.victory ? 'Dungeon cleared' : 'You were driven back',
            style: theme.textTheme.titleMedium?.copyWith(
              color: result.victory
                  ? theme.colorScheme.primary
                  : theme.colorScheme.error,
            ),
          ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 10),
          Row(
            children: [
              StatChip(icon: Icons.star_outline, value: '+${result.xpGained} XP'),
              const SizedBox(width: 8),
              StatChip(
                icon: Icons.monetization_on_outlined,
                value: '+${result.goldGained}',
                color: const Color(0xFFFFC107),
              ),
              const SizedBox(width: 8),
              StatChip(
                icon: Icons.layers_outlined,
                value: '${result.floorsCleared} floors',
              ),
            ],
          ),
          if (result.loot.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Loot', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in _stackLoot(result.loot).entries)
                  Chip(
                    avatar: ItemIcon(item: entry.key, size: 22),
                    label: Text(
                      entry.value > 1
                          ? '${entry.key.name} ×${entry.value}'
                          : entry.key.name,
                      style: TextStyle(color: entry.key.rarity.color),
                    ),
                  ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.8, 0.8)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Return'),
            ),
          ),
        ],
      ),
    );
  }

  Map<Item, int> _stackLoot(List<Item> loot) {
    final counts = <Item, int>{};
    for (final item in loot) {
      counts.update(item, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts;
  }
}
