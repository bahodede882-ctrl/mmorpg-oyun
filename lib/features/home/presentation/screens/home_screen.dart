import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/player.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../shared/widgets/game_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kicks off the load/create of the player row on first build.
    ref.watch(playerLoaderProvider);

    final playerAsync = ref.watch(playerProvider);

    // No Scaffold or AppBar: this screen renders inside the shell, which owns
    // the chrome. Nesting a second AppBar here would stack two title bars.
    return playerAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load your character',
        message: '$e',
      ),
      data: (player) {
        if (player == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return _HomeBody(player: player);
      },
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(effectiveStatsProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now().toUtc();
    final energy = player.currentEnergy(now);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _CharacterCard(player: player, energy: energy, now: now),
        const SizedBox(height: 16),

        if (stats != null) ...[
          Text('Combat stats', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatBlock(label: 'ATK', value: stats.attack, base: player.attack),
                  _StatBlock(label: 'DEF', value: stats.defense, base: player.defense),
                  _StatBlock(label: 'SPD', value: stats.speed, base: player.speed),
                  _StatBlock(label: 'HP', value: stats.maxHp, base: player.maxHp),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],

        Text('Where to?', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        _DestinationTile(
          icon: Icons.explore_outlined,
          title: 'Travel',
          subtitle: 'Walk the world and see what finds you',
          onTap: () => context.push('/travel'),
        ),
        _DestinationTile(
          icon: Icons.castle_outlined,
          title: 'Dungeons',
          subtitle: 'Fight through floors for gear and gold',
          onTap: () => context.push('/dungeons'),
        ),
        _DestinationTile(
          icon: Icons.sports_martial_arts,
          title: 'Arena',
          subtitle: 'Ranked battles against other players',
          onTap: () => context.push('/arena'),
        ),
        _DestinationTile(
          icon: Icons.grass_outlined,
          title: 'Side activities',
          subtitle: 'Fishing, farming, and hunting',
          onTap: () => context.push('/activities'),
        ),
      ].animate(interval: 60.ms).fadeIn(duration: 260.ms).slideY(begin: 0.08, end: 0),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.player,
    required this.energy,
    required this.now,
  });

  final Player player;
  final int energy;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final toFull = player.timeToFullEnergy(now);
    final rolls = player.currentRolls(now);
    final rollsFull = rolls >= Player.maxRolls;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    player.username.characters.first.toUpperCase(),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(player.username, style: theme.textTheme.titleMedium),
                      Text(
                        'Level ${player.level} · Power ${player.power}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StatBar(
              label: 'Experience',
              value: player.xp,
              max: player.xpToNextLevel,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 10),
            StatBar(
              label: 'Travel dice',
              value: player.currentRolls(now),
              max: Player.maxRolls,
              color: const Color(0xFF66BB6A),
              trailing: rollsFull
                  ? '$rolls / ${Player.maxRolls}'
                  : '$rolls / ${Player.maxRolls} · full in '
                      '${formatDuration(player.timeToFullRolls(now))}',
            ),
            const SizedBox(height: 10),
            StatBar(
              label: 'Energy',
              value: energy,
              max: Player.maxEnergy,
              color: const Color(0xFFFFC107),
              trailing: energy >= Player.maxEnergy
                  ? '$energy / ${Player.maxEnergy}'
                  : '$energy / ${Player.maxEnergy} · full in ${formatDuration(toFull)}',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                StatChip(
                  icon: Icons.monetization_on_outlined,
                  value: '${player.gold}',
                  color: const Color(0xFFFFC107),
                ),
                const SizedBox(width: 8),
                StatChip(
                  icon: Icons.diamond_outlined,
                  value: '${player.gems}',
                  color: const Color(0xFF4FC3F7),
                ),
                const SizedBox(width: 8),
                StatChip(
                  icon: Icons.military_tech_outlined,
                  value: '${player.pvpRating}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.label, required this.value, required this.base});

  final String label;
  final int value;
  final int base;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bonus = value - base;

    return Column(
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        const SizedBox(height: 2),
        Text('$value', style: theme.textTheme.titleMedium),
        if (bonus > 0)
          Text(
            '+$bonus',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
      ],
    );
  }
}

class _DestinationTile extends StatelessWidget {
  const _DestinationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, size: 28),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
