import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/player.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../data/world_content.dart';

class ZoneListScreen extends ConsumerWidget {
  const ZoneListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider).value;
    final now = ref.watch(clockProvider).value ?? DateTime.now().toUtc();
    final theme = Theme.of(context);

    if (player == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Travel')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final rolls = player.currentRolls(now);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: StatChip(
                icon: Icons.casino_outlined,
                value: '$rolls',
                color: const Color(0xFF66BB6A),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatBar(
                    label: 'Travel dice',
                    value: rolls,
                    max: Player.maxRolls,
                    color: const Color(0xFF66BB6A),
                    trailing: rolls >= Player.maxRolls
                        ? '$rolls / ${Player.maxRolls}'
                        : '$rolls / ${Player.maxRolls} · next in '
                            '${formatDuration(player.timeToNextRoll(now))}'
                            ' · full in '
                            '${formatDuration(player.timeToFullRolls(now))}',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${player.totalRolls} rolls made in total.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Where will you walk?', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final zone in WorldContent.zones)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(zone.name, style: theme.textTheme.titleMedium),
                        ),
                        if (!zone.isUnlockedFor(player.level))
                          Chip(
                            visualDensity: VisualDensity.compact,
                            avatar: const Icon(Icons.lock_outline, size: 15),
                            label: Text('Level ${zone.minLevel}'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(zone.description, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: zone.isUnlockedFor(player.level)
                            ? () => context.push('/travel/${zone.id}')
                            : null,
                        icon: const Icon(Icons.directions_walk),
                        label: Text(
                          zone.isUnlockedFor(player.level) ? 'Set out' : 'Locked',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ].animate(interval: 60.ms).fadeIn(duration: 240.ms).slideY(begin: 0.08, end: 0),
      ),
    );
  }
}
