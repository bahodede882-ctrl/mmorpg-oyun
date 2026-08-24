import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../domain/leaderboard_entry.dart';

/// Riverpod 3 removed StateProvider, so the selected tab is a small Notifier.
class LeaderboardKindNotifier extends Notifier<LeaderboardKind> {
  @override
  LeaderboardKind build() => LeaderboardKind.power;

  void select(LeaderboardKind kind) => state = kind;
}

final leaderboardKindProvider =
    NotifierProvider<LeaderboardKindNotifier, LeaderboardKind>(
  LeaderboardKindNotifier.new,
);

final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) {
  final kind = ref.watch(leaderboardKindProvider);
  final playerId = ref.watch(currentPlayerIdProvider);
  return ref.watch(leaderboardRepositoryProvider).fetch(
        kind: kind,
        currentPlayerId: playerId,
      );
});

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(leaderboardKindProvider);
    final entriesAsync = ref.watch(leaderboardProvider);

    // Chrome is owned by the shell; the segmented control sits in the body.
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<LeaderboardKind>(
              segments: [
                for (final k in LeaderboardKind.values)
                  ButtonSegment(value: k, label: Text(k.label)),
              ],
              selected: {kind},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                ref.read(leaderboardKindProvider.notifier).select(selection.first);
              },
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
        onRefresh: () async => ref.invalidate(leaderboardProvider),
        child: entriesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [
              const SizedBox(height: 80),
              EmptyState(
                icon: Icons.leaderboard_outlined,
                title: 'Rankings unavailable',
                message: 'Global leaderboards need the backend. Pull to retry.',
                action: FilledButton.icon(
                  onPressed: () => ref.invalidate(leaderboardProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ),
            ],
          ),
          data: (entries) {
            if (entries.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.leaderboard_outlined,
                    title: 'No rankings yet',
                    message: 'Be the first to post a score.',
                  ),
                ],
              );
            }

            return ListView.builder(
              itemCount: entries.length,
              itemBuilder: (context, index) => _EntryTile(entry: entries[index])
                  .animate()
                  .fadeIn(duration: 200.ms, delay: (index * 15).ms),
            );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: entry.isCurrentPlayer
          ? theme.colorScheme.primary.withValues(alpha: 0.10)
          : null,
      child: ListTile(
        leading: SizedBox(
          width: 36,
          child: Center(
            child: Text(
              '${entry.rank}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: switch (entry.rank) {
                  1 => const Color(0xFFFFD54F),
                  2 => const Color(0xFFB0BEC5),
                  3 => const Color(0xFFBCAAA4),
                  _ => null,
                },
              ),
            ),
          ),
        ),
        title: Text(entry.name),
        subtitle: entry.subtitle == null ? null : Text(entry.subtitle!),
        trailing: Text('${entry.score}', style: theme.textTheme.titleSmall),
      ),
    );
  }
}
