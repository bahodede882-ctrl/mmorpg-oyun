import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/progression_providers.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../domain/profession.dart';

class ProfessionScreen extends ConsumerWidget {
  const ProfessionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final professions = ref.watch(professionsProvider).value;

    if (professions == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final grouped = <String, List<ProfessionProgress>>{};
    for (final progress in professions.values) {
      grouped.putIfAbsent(progress.kind.group, () => []).add(progress);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Skills level from use. What you can gather and craft is decided '
          'here, not by any class.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        for (final entry in grouped.entries) ...[
          Text(entry.key, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final progress in entry.value)
            _ProfessionCard(progress: progress),
          const SizedBox(height: 12),
        ],
      ].animate(interval: 40.ms).fadeIn(duration: 220.ms),
    );
  }
}

class _ProfessionCard extends StatelessWidget {
  const _ProfessionCard({required this.progress});

  final ProfessionProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(progress.kind.label,
                      style: theme.textTheme.titleSmall),
                ),
                StatChip(
                  icon: Icons.military_tech_outlined,
                  value: 'Lv ${progress.level}',
                ),
                const SizedBox(width: 6),
                StatChip(
                  icon: Icons.layers_outlined,
                  value: 'T${progress.tierUnlocked}',
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(progress.kind.flavour, style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            StatBar(
              label: progress.isMaxed ? 'Mastered' : 'Progress',
              value: progress.isMaxed ? 1 : progress.xpIntoLevel,
              max: progress.isMaxed ? 1 : progress.xpForNextLevel,
              color: theme.colorScheme.primary,
              trailing: progress.isMaxed
                  ? 'Max'
                  : '${progress.xpIntoLevel} / ${progress.xpForNextLevel}',
            ),
          ],
        ),
      ),
    );
  }
}
