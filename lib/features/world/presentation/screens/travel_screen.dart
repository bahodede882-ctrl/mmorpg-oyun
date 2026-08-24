import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/data/game_content.dart';
import '../../../../core/domain/battle_action.dart';
import '../../../../core/domain/combat_engine.dart';
import '../../../../core/domain/dice.dart';
import '../../../../core/domain/player.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/progression_recorder.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/battle_hud.dart';
import '../../../../shared/widgets/dice_roll_view.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../../combat_pvp/domain/battle.dart';
import '../../data/world_content.dart';
import '../../domain/encounter.dart';
import '../../domain/encounter_roller.dart';
import '../../domain/travel_table.dart';
import '../../../dungeon/domain/dungeon.dart';
import '../../domain/zone.dart';

/// The travel loop: spend a die, read the roll, resolve whatever it turned up.
///
/// The d20 is shown on every line rather than hidden behind the result, so a
/// bad run reads as bad luck the player can see instead of a system they have
/// to take on trust. Encounters that need a decision (a fight, a resource
/// node) block the next roll until resolved.
class TravelScreen extends ConsumerStatefulWidget {
  const TravelScreen({required this.zoneId, super.key});

  final String zoneId;

  @override
  ConsumerState<TravelScreen> createState() => _TravelScreenState();
}

class _TravelScreenState extends ConsumerState<TravelScreen> {
  final _feed = <_FeedEntry>[];
  final _scroll = ScrollController();
  final _random = Random();

  Encounter? _pending;
  bool _busy = false;

  /// Set while a fight is in progress. The player picks an action, the enemy
  /// answers, and the fight advances one exchange at a time -- it is no longer
  /// resolved up front and replayed.
  Fighter? _hero;
  Fighter? _foe;

  /// Kept for the reward payout, which happens after `_pending` is cleared.
  Enemy? _pendingEnemy;
  BattleFlash? _flash;
  int _exchange = 0;

  /// Pause between the player's blow and the answer, so the two read as
  /// separate events rather than one burst.
  static const _beat = Duration(milliseconds: 620);

  Zone? get _zone => WorldContent.zoneById(widget.zoneId);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _roll() async {
    final zone = _zone;
    final player = ref.read(playerProvider).value;
    if (zone == null || player == null || _busy || _pending != null) return;

    final now = DateTime.now().toUtc();
    if (player.currentRolls(now) <= 0) {
      _push(_FeedEntry.system('No dice left. They come back on their own.'));
      return;
    }

    setState(() => _busy = true);
    try {
      final encounter = const EncounterRoller().roll(
        zone: zone,
        player: player,
        random: _random,
      );

      // The die is always spent, and any passive reward banked with it.
      final levels = await ref.read(playerControllerProvider.notifier).takeRoll(
            player,
            xp: encounter.kind.isInteractive ? 0 : encounter.xp,
            gold: encounter.kind.isInteractive ? 0 : encounter.gold,
            rollDelta: encounter.rollDelta,
          );

      if (levels < 0) return;

      await ref.read(progressionRecorderProvider).walked();

      // Non-interactive payloads settle immediately.
      if (!encounter.kind.isInteractive) {
        await _applyPassive(encounter);
      }

      _push(_FeedEntry.encounter(encounter));

      if (levels > 0 && mounted) {
        unawaited(ref.read(audioServiceProvider).play(Sfx.levelUp));
        _push(_FeedEntry.system('Level up! You are now level ${player.level + levels}.'));
      }

      if (encounter.kind.isInteractive) {
        setState(() => _pending = encounter);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Applies HP changes and item pickups for encounters that resolve on their
  /// own. XP and gold are already banked by [takeRoll].
  Future<void> _applyPassive(Encounter encounter) async {
    final playerId = ref.read(currentPlayerIdProvider);
    if (playerId == null) return;

    if (encounter.items.isNotEmpty) {
      await ref.read(inventoryRepositoryProvider).addAll(playerId, encounter.items);
      unawaited(ref.read(audioServiceProvider).play(Sfx.loot));
    }
  }

  Future<void> _fight() async {
    final encounter = _pending;
    final enemy = encounter?.enemy;
    final player = ref.read(playerProvider).value;
    final stats = ref.read(effectiveStatsProvider);

    if (encounter == null || enemy == null || player == null || stats == null) {
      return;
    }

    final hero = Combatant(
      name: player.username,
      maxHp: stats.maxHp,
      attack: stats.attack,
      defense: stats.defense,
      speed: stats.speed,
      critRating: stats.critRating,
      itemLevel: stats.itemLevel < 100 ? 100 : stats.itemLevel,
    );

    setState(() {
      _pending = null;
      _pendingEnemy = enemy;
      _hero = Fighter(combatant: hero, hp: hero.maxHp);
      _foe = Fighter(
        combatant: enemy.toCombatant(),
        hp: enemy.toCombatant().maxHp,
      );
      _flash = null;
      _exchange = 0;
    });
  }

  /// One exchange: the player's chosen action, then the enemy's answer.
  Future<void> _act(BattleAction action) async {
    final hero = _hero;
    final foe = _foe;
    final encounter = _pendingEnemy;
    final player = ref.read(playerProvider).value;

    if (hero == null || foe == null || encounter == null || player == null) {
      return;
    }
    if (_busy) return;

    setState(() => _busy = true);
    try {
      const engine = CombatEngine();

      var me = hero;
      var them = foe;

      final mine = engine.takeTurn(
        actor: me,
        target: them,
        action: action,
        side: BattleSide.player,
        random: _random,
      );
      me = mine.actor;
      them = mine.target;
      _applyExchange(mine, BattleSide.player);

      if (!them.isDown) {
        await Future<void>.delayed(_beat);
        if (!mounted) return;

        final theirs = engine.takeTurn(
          actor: them,
          target: me,
          action: engine.chooseEnemyAction(them, me, _random),
          side: BattleSide.opponent,
          random: _random,
        );
        them = theirs.actor;
        me = theirs.target;
        _applyExchange(theirs, BattleSide.opponent);
      }

      setState(() {
        _hero = me;
        _foe = them;
      });

      if (them.isDown || me.isDown) {
        await _finishFight(won: them.isDown && !me.isDown, enemy: encounter);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _applyExchange(TurnResult result, BattleSide side) {
    setState(() {
      _exchange++;
      _hero = side == BattleSide.player ? result.actor : result.target;
      _foe = side == BattleSide.player ? result.target : result.actor;
      _flash = result.event.damage > 0
          ? BattleFlash(
              side: side == BattleSide.player
                  ? BattleSide.opponent
                  : BattleSide.player,
              damage: result.event.damage,
              isCritical: result.event.type == BattleEventType.critical,
              key: ValueKey('turn-$_exchange'),
            )
          : null;
    });
    _push(_FeedEntry.combat(result.event));
  }

  Future<void> _finishFight({required bool won, required Enemy enemy}) async {
    final player = ref.read(playerProvider).value;
    final playerId = ref.read(currentPlayerIdProvider);
    if (player == null) return;

    try {
      if (won) {
        final loot = const EncounterRoller()
            .generator
            .rollDrops(tier: _zone!.lootTier, isBoss: false, random: _random);

        final levels = await ref
            .read(playerControllerProvider.notifier)
            .grantRewards(player, xp: enemy.xpReward, gold: enemy.goldReward);

        if (loot.isNotEmpty && playerId != null) {
          await ref.read(inventoryRepositoryProvider).addAll(playerId, loot);
        }

        await ref.read(progressionRecorderProvider).wonFight();

        unawaited(ref.read(audioServiceProvider)
            .play(levels > 0 ? Sfx.levelUp : Sfx.victory));

        _push(_FeedEntry.reward(
          '+${enemy.xpReward} XP · +${enemy.goldReward} gold'
          '${loot.isEmpty ? '' : ' · ${loot.map((i) => i.name).join(', ')}'}',
        ));
      } else {
        unawaited(ref.read(audioServiceProvider).play(Sfx.defeat));
        _push(_FeedEntry.system(
          'You break off and limp away. No reward this time.',
        ));
      }
    } finally {
      if (mounted) {
        setState(() {
          _pending = null;
          _pendingEnemy = null;
          _hero = null;
          _foe = null;
          _flash = null;
        });
      }
    }
  }

  Future<void> _flee() async {
    _push(_FeedEntry.system('You slip away before it notices.'));
    setState(() => _pending = null);
  }

  Future<void> _harvest() async {
    final encounter = _pending;
    final itemId = encounter?.resourceItemId;
    final player = ref.read(playerProvider).value;
    final playerId = ref.read(currentPlayerIdProvider);

    if (encounter == null || itemId == null || player == null || playerId == null) {
      return;
    }

    setState(() => _busy = true);
    try {
      final content = GameContent.itemById(itemId);
      if (content == null) return;

      final quantity = const Dice().roll(3, _random).face;
      await ref
          .read(inventoryRepositoryProvider)
          .addAll(playerId, List.filled(quantity, content));

      final levels = await ref
          .read(playerControllerProvider.notifier)
          .grantRewards(player, xp: 6 + encounter.resourceLevelRequired * 2);

      await ref.read(progressionRecorderProvider).gathered(content, quantity);

      unawaited(ref.read(audioServiceProvider)
          .play(levels > 0 ? Sfx.levelUp : Sfx.loot));

      _push(_FeedEntry.reward('${content.name} ×$quantity'));
    } finally {
      if (mounted) {
        setState(() {
          _pending = null;
          _busy = false;
        });
      }
    }
  }

  void _push(_FeedEntry entry) {
    if (!mounted) return;
    setState(() {
      _feed.add(entry);
      // Keep the feed bounded; walking sessions can run for hundreds of rolls.
      if (_feed.length > 200) _feed.removeRange(0, _feed.length - 200);
    });
    _scrollToLatest();
  }

  @override
  Widget build(BuildContext context) {
    final zone = _zone;
    if (zone == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.help_outline, title: 'Unknown place'),
      );
    }

    final theme = Theme.of(context);
    final player = ref.watch(playerProvider).value;
    final now = ref.watch(clockProvider).value ?? DateTime.now().toUtc();
    final rolls = player?.currentRolls(now) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(zone.name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: StatChip(
                icon: Icons.casino_outlined,
                value: '$rolls / ${Player.maxRolls}',
                color: rolls > 0
                    ? const Color(0xFF66BB6A)
                    : Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Only while a fight is playing. Walking has no health bars to show,
          // and a permanently pinned empty HUD would just eat the feed.
          if (_foe case final foe?)
            if (_hero case final hero?)
              BattleHud(
                player: BattleHudSide(
                  name: hero.combatant.name,
                  hp: hero.hp,
                  maxHp: hero.combatant.maxHp,
                  buffs: hero.buffs,
                ),
                enemy: BattleHudSide(
                  name: foe.combatant.name,
                  hp: foe.hp,
                  maxHp: foe.combatant.maxHp,
                  subtitle: 'iLvl ${foe.combatant.itemLevel}',
                  buffs: foe.buffs,
                ),
                flash: _flash,
              ),
          Expanded(
            child: _feed.isEmpty
                ? EmptyState(
                    icon: Icons.explore_outlined,
                    title: zone.name,
                    message: zone.description,
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _feed.length,
                    itemBuilder: (context, index) => _feed[index].build(context),
                  ),
          ),
          _buildActions(theme, rolls),
        ],
      ),
    );
  }

  /// The four actions, two to a row. Two rows of two beats one row of four:
  /// the labels stay readable and the hints fit underneath.
  Widget _buildBattleActions(ThemeData theme) {
    Widget button(BattleAction action) {
      // Both label and hint take their colour from the button they sit on.
      // Reading the hint off the surface palette left "Reliable damage" as
      // pale grey on a pale fill -- effectively invisible.
      final onButton = action.dealsDamage
          ? theme.colorScheme.onPrimary
          : theme.colorScheme.onSurface;

      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: FilledButton(
            onPressed: _busy ? null : () => _act(action),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 10),
              backgroundColor: action.dealsDamage
                  ? null
                  : theme.colorScheme.surfaceContainerHighest,
              foregroundColor: onButton,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  action.label,
                  style: theme.textTheme.labelLarge?.copyWith(color: onButton),
                ),
                Text(
                  action.hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: onButton.withValues(alpha: 0.75)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          button(BattleAction.strike),
          button(BattleAction.heavy),
        ]),
        Row(children: [
          button(BattleAction.guard),
          button(BattleAction.focus),
        ]),
      ],
    );
  }

  Widget _buildActions(ThemeData theme, int rolls) {
    final pending = _pending;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: _hero != null
            // A fight in progress replaces the travel controls entirely: there
            // is exactly one decision to make and it is which action to take.
            ? _buildBattleActions(theme)
            : pending == null
            ? FilledButton.icon(
                onPressed: (_busy || rolls <= 0) ? null : _roll,
                icon: const Icon(Icons.casino_outlined),
                label: Text(rolls <= 0 ? 'Out of dice' : 'Roll to travel'),
              )
            : Row(
                children: [
                  if (pending.kind == EncounterKind.enemy) ...[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _fight,
                        icon: const Icon(Icons.local_fire_department_outlined),
                        label: const Text('Fight'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _flee,
                        icon: const Icon(Icons.directions_run),
                        label: const Text('Flee'),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _harvest,
                        icon: const Icon(Icons.agriculture_outlined),
                        label: const Text('Harvest'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _busy ? null : () => setState(() => _pending = null),
                        child: const Text('Leave it'),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// One line in the travel feed.
class _FeedEntry {
  const _FeedEntry._(this._kind, this._text, {this.encounter, this.event});

  factory _FeedEntry.encounter(Encounter e) => _FeedEntry._('encounter', e.message, encounter: e);
  factory _FeedEntry.system(String text) => _FeedEntry._('system', text);
  factory _FeedEntry.reward(String text) => _FeedEntry._('reward', text);
  factory _FeedEntry.combat(BattleEvent e) => _FeedEntry._('combat', e.message, event: e);

  final String _kind;
  final String _text;
  final Encounter? encounter;
  final BattleEvent? event;

  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_kind == 'reward') {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(
          _text,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.primary),
        ),
      ).animate().fadeIn(duration: 180.ms);
    }

    if (_kind == 'combat') {
      // Travel fights run through the same engine as dungeons, so they get the
      // same die. The bookend victory line carries no roll and falls through.
      if (event?.roll case final roll?) {
        return DiceCombatLine(
          roll: roll,
          message: _text,
          side: event!.actor,
        );
      }

      // Victory/defeat: no die, but still attributable.
      final actor = event?.actor;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          _text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: actor == null ? null : CombatPalette.hit(actor),
            fontWeight: actor == null ? null : FontWeight.w600,
          ),
        ),
      ).animate().fadeIn(duration: 150.ms);
    }

    if (_kind == 'system') {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(_text, style: theme.textTheme.bodySmall),
      ).animate().fadeIn(duration: 180.ms);
    }

    final e = encounter!;
    final reward = e.rewardSummary;

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _DieBadge(roll: e.roll, outcome: e.outcome),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _tint(e.kind, theme).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  e.outcome.label,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: _tint(e.kind, theme)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(e.message, style: theme.textTheme.bodyMedium),
          // The reward line is generated from the payload, so scenery simply
          // has none rather than implying one.
          if (reward != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                reward,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: e.rollDelta < 0
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    ).animate().fadeIn(duration: 220.ms).slideX(begin: 0.04, end: 0);
  }

  static Color _tint(EncounterKind kind, ThemeData theme) => switch (kind) {
        EncounterKind.enemy => theme.colorScheme.error,
        EncounterKind.hazard => theme.colorScheme.error,
        EncounterKind.treasure => const Color(0xFFFFC107),
        EncounterKind.item => const Color(0xFF4FC3F7),
        EncounterKind.resource => const Color(0xFF66BB6A),
        EncounterKind.shrine => const Color(0xFF9575CD),
        EncounterKind.npc => const Color(0xFF4DD0E1),
        EncounterKind.ambience => theme.colorScheme.onSurfaceVariant,
      };
}

/// The die that produced a result, shown next to it.
///
/// The whole point of rolling in the open is that the player sees the number,
/// so this is deliberately the first thing on the line rather than a detail
/// tucked at the end. Naturals are called out because they bypass the zone
/// modifier and are the only rolls whose outcome is fixed.
class _DieBadge extends StatelessWidget {
  const _DieBadge({required this.roll, required this.outcome});

  final DiceRoll roll;
  final TravelOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (outcome.tone) {
      <= -2 => theme.colorScheme.error,
      -1 => const Color(0xFFFF8A65),
      0 => theme.colorScheme.onSurfaceVariant,
      1 => const Color(0xFF66BB6A),
      2 => const Color(0xFF4FC3F7),
      _ => const Color(0xFFFFC107),
    };
    final natural = roll.isCritical || roll.isFumble;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: natural ? 0.30 : 0.14),
        borderRadius: BorderRadius.circular(6),
        border: natural ? Border.all(color: color, width: 1.2) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.casino_outlined, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            // The natural face leads; the modified total only shows when a
            // zone actually moved it, so a safe road stays uncluttered.
            roll.modifier == 0 ? '${roll.face}' : '${roll.face} â ${roll.total}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: natural ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          if (natural) ...[
            const SizedBox(width: 5),
            Text(
              roll.isCritical ? 'NAT 20' : 'NAT 1',
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}
