import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/progression_providers.dart';
import '../../../../core/providers/progression_recorder.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../../profession/data/gathering_content.dart';
import '../../domain/activity.dart';

class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider).value;
    final sessions = ref.watch(activitySessionsProvider).value ?? const [];
    final now = ref.watch(clockProvider).value ?? DateTime.now().toUtc();

    if (player == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Activities')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final energy = player.currentEnergy(now);
    final active = {for (final s in sessions) s.type: s};

    return Scaffold(
      appBar: AppBar(title: const Text('Activities')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Gathering continues while the app is closed.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          for (final type in ActivityType.values)
            _ActivityCard(
              type: type,
              session: active[type],
              now: now,
              energy: energy,
            ),
        ].animate(interval: 70.ms).fadeIn(duration: 250.ms).slideY(begin: 0.08, end: 0),
      ),
    );
  }
}

class _ActivityCard extends ConsumerStatefulWidget {
  const _ActivityCard({
    required this.type,
    required this.session,
    required this.now,
    required this.energy,
  });

  final ActivityType type;
  final ActivitySession? session;
  final DateTime now;
  final int energy;

  @override
  ConsumerState<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends ConsumerState<_ActivityCard> {
  bool _busy = false;

  Future<void> _start() async {
    final player = ref.read(playerProvider).value;
    final playerId = ref.read(currentPlayerIdProvider);
    if (player == null || playerId == null || _busy) return;

    setState(() => _busy = true);
    try {
      final spent = await ref
          .read(playerControllerProvider.notifier)
          .spendEnergy(player, widget.type.energyCost);

      if (!spent) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not enough energy.')),
        );
        return;
      }

      await ref
          .read(activityRepositoryProvider)
          .start(ownerId: playerId, type: widget.type);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _claim() async {
    final session = widget.session;
    final player = ref.read(playerProvider).value;
    final playerId = ref.read(currentPlayerIdProvider);
    if (session == null || player == null || playerId == null || _busy) return;

    setState(() => _busy = true);
    try {
      // The catch is rolled against the skill that earned it, so levelling
      // fishing visibly changes what comes out of the water.
      final level = ref
              .read(professionsProvider)
              .value?[widget.type.profession]
              ?.level ??
          1;

      final reward = await ref.read(activityRepositoryProvider).claim(
            session,
            now: widget.now,
            professionLevel: level,
          );

      if (reward == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not ready yet.')),
        );
        return;
      }

      final levels = await ref
          .read(playerControllerProvider.notifier)
          .grantRewards(player, xp: reward.xp, gold: reward.gold);

      if (reward.items.isNotEmpty) {
        await ref.read(inventoryRepositoryProvider).addAll(playerId, reward.items);
      }

      // Trained by what the session actually produced, not by which button
      // was pressed: a fishing trip that lands a hide trains hunting.
      await ref.read(progressionRecorderProvider).gatheredAll(reward.items);

      unawaited(ref.read(audioServiceProvider).play(levels > 0 ? Sfx.levelUp : Sfx.loot));

      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (_) => _RewardDialog(reward: reward, levelsGained: levels),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = widget.session;
    final type = widget.type;
    final ready = session?.isReady(widget.now) ?? false;
    final affordable = widget.energy >= type.energyCost;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconFor(type), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(type.label, style: theme.textTheme.titleMedium),
                ),
                StatChip(
                  icon: Icons.bolt,
                  value: '${type.energyCost}',
                  color: affordable ? const Color(0xFFFFC107) : theme.colorScheme.error,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(type.flavour, style: theme.textTheme.bodySmall),
            const SizedBox(height: 14),

            if (session != null) ...[
              StatBar(
                label: ready ? 'Ready to collect' : 'In progress',
                value: session.progress(widget.now) * 100,
                max: 100,
                color: ready ? theme.colorScheme.primary : const Color(0xFF66BB6A),
                trailing: ready
                    ? 'Done'
                    : formatDuration(session.remaining(widget.now)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: ready && !_busy ? _claim : null,
                  icon: const Icon(Icons.card_giftcard),
                  label: Text(ready ? 'Collect' : 'Working…'),
                ),
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: affordable && !_busy ? _start : null,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(
                    affordable
                        ? 'Start · ${formatDuration(type.duration)}'
                        : 'Not enough energy',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(ActivityType type) => switch (type) {
        ActivityType.fishing => Icons.set_meal_outlined,
        ActivityType.farming => Icons.grass_outlined,
        ActivityType.hunting => Icons.forest_outlined,
      };
}

class _RewardDialog extends StatelessWidget {
  const _RewardDialog({required this.reward, required this.levelsGained});

  final ActivityReward reward;
  final int levelsGained;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // A grade-5 catch is the rarest thing its line stocks; saying so is the
    // difference between "you got a fish" and "you got *that* fish".
    final best = reward.bestGrade;

    return AlertDialog(
      title: Text(
        levelsGained > 0
            ? 'Level up!'
            : switch (best) {
                >= 5 => 'The catch of a lifetime',
                4 => 'A rare haul',
                3 => 'Something worth keeping',
                _ => 'Collected',
              },
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatChip(icon: Icons.star_outline, value: '+${reward.xp} XP'),
              const SizedBox(width: 8),
              StatChip(
                icon: Icons.monetization_on_outlined,
                value: '+${reward.gold}',
                color: const Color(0xFFFFC107),
              ),
            ],
          ),
          if (reward.items.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Gathered', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final item in reward.items.toSet())
              Builder(builder: (context) {
                final grade =
                    GatheringContent.materialById(item.id)?.grade ?? 1;
                final count =
                    reward.items.where((i) => i.id == item.id).length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      ItemIcon(item: item, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.name} ×$count',
                              style: TextStyle(color: item.rarity.color),
                            ),
                            // Says outright what the material is *for*, so a
                            // player never vendors the one ingredient their
                            // next craft needed.
                            Text(
                              grade >= 3
                                  ? 'Grade $grade · crafting reagent'
                                  : 'Grade $grade · sells for '
                                      '${item.sellValue} each',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: grade >= 3
                                    ? item.rarity.color
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Nice'),
        ),
      ],
    );
  }
}
