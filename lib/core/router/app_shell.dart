import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/game_widgets.dart';
import '../domain/player.dart';
import '../providers/app_providers.dart';
import '../providers/progression_recorder.dart';

/// One entry in the left menu.
class _Destination {
  const _Destination(this.path, this.label, this.icon, this.selectedIcon);

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Menu groups. The four gameplay hubs the design calls for sit together in
/// their own section rather than being scattered among social screens.
const _groups = <String, List<_Destination>>{
  'Character': [
    _Destination('/home', 'Overview', Icons.person_outline, Icons.person),
    _Destination('/inventory', 'Inventory', Icons.backpack_outlined, Icons.backpack),
  ],
  'Advancement': [
    _Destination('/profession', 'Profession', Icons.construction_outlined, Icons.construction),
    _Destination('/crafting', 'Crafting', Icons.hardware_outlined, Icons.hardware),
    _Destination('/tasks', 'Tasks', Icons.checklist_outlined, Icons.checklist),
    _Destination('/quests', 'Quests', Icons.auto_stories_outlined, Icons.auto_stories),
  ],
  'World': [
    _Destination('/market', 'Market', Icons.storefront_outlined, Icons.storefront),
    _Destination('/guild', 'Guild', Icons.shield_outlined, Icons.shield),
    _Destination('/leaderboard', 'Leaderboard', Icons.leaderboard_outlined, Icons.leaderboard),
  ],
};

final _allDestinations = [for (final g in _groups.values) ...g];

/// App frame with a persistent left menu.
///
/// The menu is permanent on wide screens and a drawer on phones — the same
/// widget tree either way, so a destination never renders differently
/// depending on how it was reached.
class AppShell extends ConsumerWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  /// Below this the menu collapses into a drawer.
  static const permanentMenuBreakpoint = 900.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final wide = MediaQuery.sizeOf(context).width >= permanentMenuBreakpoint;

    // Item level is a property of the loadout, so it is reported from the one
    // widget that outlives every screen that can change gear. Recording it
    // inside the inventory screen would miss gear gained from a dungeon, a
    // craft, or a market purchase.
    ref.listen(effectiveStatsProvider, (previous, next) {
      if (next == null || next.itemLevel == previous?.itemLevel) return;
      unawaited(
        ref.read(progressionRecorderProvider).reachedItemLevel(next.itemLevel),
      );
    });

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 280,
              child: _Menu(location: location, onTap: (path) => context.go(path)),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      drawer: Drawer(
        child: _Menu(
          location: location,
          onTap: (path) {
            Navigator.of(context).pop();
            context.go(path);
          },
        ),
      ),
      appBar: AppBar(
        title: Text(_titleFor(location)),
        actions: const [_HudSummary()],
      ),
      body: child,
    );
  }

  static String _titleFor(String location) {
    for (final destination in _allDestinations) {
      if (location.startsWith(destination.path)) return destination.label;
    }
    return 'Realm';
  }
}

class _Menu extends ConsumerWidget {
  const _Menu({required this.location, required this.onTap});

  final String location;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final player = ref.watch(playerProvider).value;
    final stats = ref.watch(effectiveStatsProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now().toUtc();

    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (player != null)
              _MenuHeader(player: player, stats: stats, now: now),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final entry in _groups.entries) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                      child: Text(
                        entry.key.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    for (final destination in entry.value)
                      _MenuTile(
                        destination: destination,
                        selected: location.startsWith(destination.path),
                        onTap: () => onTap(destination.path),
                      ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () => onTap('/settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Material(
        color: selected
            ? theme.colorScheme.primary.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 21,
                  color: selected ? theme.colorScheme.primary : null,
                ),
                const SizedBox(width: 14),
                Text(
                  destination.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: selected ? theme.colorScheme.primary : null,
                    fontWeight: selected ? FontWeight.w600 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Character summary pinned to the top of the menu. Item level is displayed
/// most prominently — it is the progression metric, not character level.
class _MenuHeader extends StatelessWidget {
  const _MenuHeader({
    required this.player,
    required this.stats,
    required this.now,
  });

  final Player player;
  final EffectiveStats? stats;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(player.username.characters.first.toUpperCase()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(player.username, style: theme.textTheme.titleSmall),
                    Text(
                      'iLvl ${stats?.itemLevel ?? 0} · Lv ${player.level}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              StatChip(
                icon: Icons.casino_outlined,
                value: '${player.currentRolls(now)}',
                color: const Color(0xFF66BB6A),
              ),
              const SizedBox(width: 6),
              StatChip(
                icon: Icons.bolt,
                value: '${player.currentEnergy(now)}',
                color: const Color(0xFFFFC107),
              ),
              const SizedBox(width: 6),
              StatChip(
                icon: Icons.monetization_on_outlined,
                value: '${player.gold}',
                color: const Color(0xFFFFC107),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact HUD for the phone app bar, where the menu header is hidden.
class _HudSummary extends ConsumerWidget {
  const _HudSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider).value;
    final stats = ref.watch(effectiveStatsProvider);
    if (player == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Center(
        child: StatChip(
          icon: Icons.shield_moon_outlined,
          value: 'iLvl ${stats?.itemLevel ?? 0}',
        ),
      ),
    );
  }
}
