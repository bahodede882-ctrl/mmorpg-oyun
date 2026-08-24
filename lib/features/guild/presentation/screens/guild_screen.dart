import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../domain/guild.dart';

final myGuildProvider = FutureProvider<Guild?>((ref) async {
  final player = ref.watch(playerProvider).value;
  final guildId = player?.guildId;
  if (guildId == null) return null;
  return ref.watch(guildRepositoryProvider).fetchGuild(guildId);
});

final guildMembersProvider = FutureProvider<List<GuildMember>>((ref) async {
  final guild = await ref.watch(myGuildProvider.future);
  if (guild == null) return const [];
  return ref.watch(guildRepositoryProvider).fetchMembers(guild.id);
});

final guildSearchProvider = FutureProvider<List<Guild>>((ref) {
  return ref.watch(guildRepositoryProvider).searchGuilds();
});

class GuildScreen extends ConsumerWidget {
  const GuildScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider).value;

    // Chrome is owned by the shell.
    if (player == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return player.isInGuild ? const _MyGuildView() : const _GuildBrowser();
  }
}

class _MyGuildView extends ConsumerWidget {
  const _MyGuildView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final guildAsync = ref.watch(myGuildProvider);
    final membersAsync = ref.watch(guildMembersProvider);

    return guildAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not reach your guild',
        message: 'Guilds are server-backed and need the backend online.',
        action: FilledButton.icon(
          onPressed: () => ref.invalidate(myGuildProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ),
      data: (guild) {
        if (guild == null) return const _GuildBrowser();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('[${guild.tag}] ${guild.name}',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(guild.description, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 14),
                    StatBar(
                      label: 'Guild level ${guild.level}',
                      value: guild.xp,
                      max: Guild.xpForLevel(guild.level),
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 10),
                    StatChip(
                      icon: Icons.group_outlined,
                      value: '${guild.memberCount} / ${guild.maxMembers}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Members', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            membersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Could not load members: $e',
                  style: theme.textTheme.bodySmall),
              data: (members) => Column(
                children: [
                  for (final member in members)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(member.username.characters.first.toUpperCase()),
                        ),
                        title: Text(member.username),
                        subtitle: Text(
                          'Level ${member.level} · ${member.role.label}',
                        ),
                        trailing: Text('${member.power}'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _confirmLeave(context, ref),
              icon: const Icon(Icons.logout),
              label: const Text('Leave guild'),
            ),
          ].animate(interval: 50.ms).fadeIn(duration: 220.ms),
        );
      },
    );
  }

  Future<void> _confirmLeave(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave guild?'),
        content: const Text(
          'You will lose your contribution standing and need an invite to rejoin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref.read(guildRepositoryProvider).leaveGuild();
      ref.invalidate(myGuildProvider);
      ref.invalidate(playerLoaderProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not leave: $e')),
        );
      }
    }
  }
}

class _GuildBrowser extends ConsumerWidget {
  const _GuildBrowser();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final guildsAsync = ref.watch(guildSearchProvider);

    return guildsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Guild hall unreachable',
        message: 'Guilds are shared between players, so they need the backend '
            'online. Dungeons and gathering still work offline.',
        action: FilledButton.icon(
          onPressed: () => ref.invalidate(guildSearchProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ),
      data: (guilds) {
        if (guilds.isEmpty) {
          return const EmptyState(
            icon: Icons.shield_outlined,
            title: 'No guilds yet',
            message: 'Found the first one and start recruiting.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: guilds.length,
          itemBuilder: (context, index) {
            final guild = guilds[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text('[${guild.tag}] ${guild.name}'),
                subtitle: Text(
                  'Level ${guild.level} · ${guild.memberCount}/${guild.maxMembers}',
                  style: theme.textTheme.bodySmall,
                ),
                trailing: FilledButton(
                  onPressed: guild.isFull
                      ? null
                      : () async {
                          try {
                            await ref
                                .read(guildRepositoryProvider)
                                .joinGuild(guild.id);
                            ref.invalidate(playerLoaderProvider);
                            ref.invalidate(myGuildProvider);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Could not join: $e')),
                              );
                            }
                          }
                        },
                  child: Text(guild.isFull ? 'Full' : 'Join'),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
