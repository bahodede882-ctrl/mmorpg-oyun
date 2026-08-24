import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/game_content.dart';
import '../../../../core/domain/player.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../domain/dungeon.dart';

class DungeonListScreen extends ConsumerWidget {
  const DungeonListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider).value;
    final now = ref.watch(clockProvider).value ?? DateTime.now().toUtc();

    return Scaffold(
      appBar: AppBar(title: const Text('Dungeons')),
      body: player == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final dungeon in GameContent.dungeons)
                  _DungeonCard(
                    dungeon: dungeon,
                    player: player,
                    energy: player.currentEnergy(now),
                  ),
              ].animate(interval: 70.ms).fadeIn(duration: 250.ms).slideY(begin: 0.1, end: 0),
            ),
    );
  }
}

class _DungeonCard extends StatelessWidget {
  const _DungeonCard({
    required this.dungeon,
    required this.player,
    required this.energy,
  });

  final Dungeon dungeon;
  final Player player;
  final int energy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unlocked = dungeon.isUnlockedFor(player.level);
    final affordable = energy >= dungeon.energyCost;
    final canEnter = unlocked && affordable;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(dungeon.name, style: theme.textTheme.titleMedium),
                ),
                if (!unlocked)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('Level ${dungeon.minLevel}'),
                    avatar: const Icon(Icons.lock_outline, size: 15),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(dungeon.description, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              children: [
                StatChip(icon: Icons.layers_outlined, value: '${dungeon.floors} floors'),
                const SizedBox(width: 8),
                StatChip(
                  icon: Icons.bolt,
                  value: '${dungeon.energyCost}',
                  color: affordable ? const Color(0xFFFFC107) : theme.colorScheme.error,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: canEnter
                    ? () => context.push('/dungeons/${dungeon.id}')
                    : null,
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  !unlocked
                      ? 'Locked'
                      : !affordable
                          ? 'Not enough energy'
                          : 'Enter',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
