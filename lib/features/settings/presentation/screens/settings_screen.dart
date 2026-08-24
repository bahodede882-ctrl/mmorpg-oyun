import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/guest_session.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/local/isar_service.dart';
import '../../../../core/providers/app_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioServiceProvider);
    final player = ref.watch(playerProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Sound effects'),
            value: audio.sfxEnabled,
            onChanged: (value) async {
              await audio.setSfxEnabled(value);
              if (mounted) setState(() {});
            },
          ),
          SwitchListTile(
            title: const Text('Music'),
            value: audio.musicEnabled,
            onChanged: (value) async {
              await audio.setMusicEnabled(value);
              if (mounted) setState(() {});
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Sync now'),
            subtitle: const Text('Push any changes made while offline'),
            trailing: const Icon(Icons.sync),
            onTap: () async {
              final flushed =
                  await ref.read(playerRepositoryProvider).syncPending();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    flushed == 0 ? 'Nothing to sync.' : 'Synced $flushed change(s).',
                  ),
                ),
              );
            },
          ),
          const Divider(),
          if (player != null)
            ListTile(
              title: Text(player.username),
              subtitle: Text('Level ${player.level} · Power ${player.power}'),
            ),
          ListTile(
            title: const Text('Sign out'),
            trailing: const Icon(Icons.logout),
            onTap: () => _signOut(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Locally cached progress for this character will be cleared from '
          'this device. Anything already synced stays on the server.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Flush anything queued before wiping the local cache, so offline progress
    // is not silently discarded on sign-out.
    await ref.read(playerRepositoryProvider).syncPending();
    await sl<IsarService>().clearAll();
    await ref.read(socketServiceProvider).disconnect();
    await GuestSession.end();
    await ref.read(supabaseProvider).auth.signOut();
  }
}
