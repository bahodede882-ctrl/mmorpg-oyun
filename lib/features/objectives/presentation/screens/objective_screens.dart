import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/game_content.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/progression_providers.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../domain/objective.dart';

/// Daily and weekly tasks — the repeatable background loop.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final theme = Theme.of(context);

    if (tasks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final daily = tasks
        .where((t) => t.objective.cadence == ObjectiveCadence.daily)
        .toList();
    final weekly = tasks
        .where((t) => t.objective.cadence == ObjectiveCadence.weekly)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Daily', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final task in daily) _ObjectiveCard(state: task),
        const SizedBox(height: 20),
        Text('Weekly', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final task in weekly) _ObjectiveCard(state: task),
      ].animate(interval: 45.ms).fadeIn(duration: 220.ms),
    );
  }
}

/// Story progression, gated on item level.
class QuestsScreen extends ConsumerWidget {
  const QuestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quests = ref.watch(questsProvider);
    final stats = ref.watch(effectiveStatsProvider);
    final theme = Theme.of(context);

    if (quests.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final itemLevel = stats?.itemLevel ?? 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Story quests unlock on item level, not character level.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        for (final quest in quests)
          _ObjectiveCard(
            state: quest,
            locked: itemLevel < quest.objective.requiresItemLevel,
            lockLabel: 'Requires iLvl ${quest.objective.requiresItemLevel}',
          ),
      ].animate(interval: 45.ms).fadeIn(duration: 220.ms),
    );
  }
}

class _ObjectiveCard extends ConsumerStatefulWidget {
  const _ObjectiveCard({
    required this.state,
    this.locked = false,
    this.lockLabel,
  });

  final ObjectiveState state;
  final bool locked;
  final String? lockLabel;

  @override
  ConsumerState<_ObjectiveCard> createState() => _ObjectiveCardState();
}

class _ObjectiveCardState extends ConsumerState<_ObjectiveCard> {
  bool _busy = false;

  Future<void> _claim() async {
    final player = ref.read(playerProvider).value;
    final playerId = ref.read(currentPlayerIdProvider);
    if (player == null || playerId == null || _busy) return;

    setState(() => _busy = true);
    try {
      final reward = widget.state.objective.reward;

      await ref
          .read(playerControllerProvider.notifier)
          .grantRewards(player, xp: reward.xp, gold: reward.gold);

      final itemId = reward.itemId;
      if (itemId != null) {
        final item = GameContent.itemById(itemId);
        if (item != null) {
          await ref
              .read(inventoryRepositoryProvider)
              .addAll(playerId, List.filled(reward.itemCount, item));
        }
      }

      await ref
          .read(objectiveControllerProvider)
          .claim(widget.state.objective.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Claimed: ${reward.summary}')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final objective = state.objective;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: widget.locked ? 0.55 : 1,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(objective.title,
                        style: theme.textTheme.titleSmall),
                  ),
                  if (state.progress.claimed)
                    Icon(Icons.check_circle,
                        size: 18, color: theme.colorScheme.primary)
                  else if (widget.locked)
                    const Icon(Icons.lock_outline, size: 16),
                ],
              ),
              const SizedBox(height: 4),
              Text(objective.description, style: theme.textTheme.bodySmall),
              const SizedBox(height: 10),
              StatBar(
                label: widget.locked
                    ? (widget.lockLabel ?? 'Locked')
                    : 'Progress',
                value: state.progress.progress.clamp(0, objective.target),
                max: objective.target,
                color: state.isComplete
                    ? theme.colorScheme.primary
                    : const Color(0xFF66BB6A),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      objective.reward.summary,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.primary),
                    ),
                  ),
                  FilledButton(
                    onPressed:
                        (state.isClaimable && !widget.locked && !_busy)
                            ? _claim
                            : null,
                    child: Text(
                      state.progress.claimed
                          ? 'Claimed'
                          : state.isComplete
                              ? 'Claim'
                              : 'In progress',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
