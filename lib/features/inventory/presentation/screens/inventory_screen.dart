import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/item.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../features/profession/data/gathering_content.dart';
import '../../../../shared/widgets/game_widgets.dart';

/// What the player is looking for, in their words rather than the data model's.
///
/// The old filter row had five options — All, Worn, Weapons, Armor, Other —
/// and overflowed the screen. "Worn" is now answered by the strip at the top,
/// and weapons and armor are both just gear, so three categories cover it and
/// all of them fit.
enum InventoryTab { gear, materials, other }

/// Public because the categorisation rule is worth asserting: every item must
/// land in exactly one tab, or something in the pack becomes unreachable.
extension InventoryTabX on InventoryTab {
  String get label => switch (this) {
        InventoryTab.gear => 'Gear',
        InventoryTab.materials => 'Materials',
        InventoryTab.other => 'Other',
      };

  IconData get icon => switch (this) {
        InventoryTab.gear => Icons.shield_outlined,
        InventoryTab.materials => Icons.inventory_2_outlined,
        InventoryTab.other => Icons.science_outlined,
      };

  bool matches(InventoryEntry entry) => switch (this) {
        InventoryTab.gear => entry.item.isEquippable,
        InventoryTab.materials =>
          entry.item.archetype == ItemArchetype.material,
        InventoryTab.other => !entry.item.isEquippable &&
            entry.item.archetype != ItemArchetype.material,
      };

  String get emptyMessage => switch (this) {
        InventoryTab.gear => 'Clear a dungeon or win a fight to find some.',
        InventoryTab.materials => 'Go fishing, mine, or harvest while you walk.',
        InventoryTab.other => 'Potions and oddments show up here.',
      };
}

class InventoryTabNotifier extends Notifier<InventoryTab> {
  @override
  InventoryTab build() => InventoryTab.gear;

  void select(InventoryTab tab) => state = tab;
}

final inventoryTabProvider =
    NotifierProvider<InventoryTabNotifier, InventoryTab>(
  InventoryTabNotifier.new,
);

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(inventoryProvider);
    final tab = ref.watch(inventoryTabProvider);

    return inventoryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load inventory',
        message: '$e',
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return const EmptyState(
            icon: Icons.backpack_outlined,
            title: 'Your pack is empty',
            message: 'Clear a dungeon or gather to find your first items.',
          );
        }

        return Column(
          children: [
            _EquippedStrip(entries: entries),
            _TabBar(selected: tab),
            Expanded(child: _ItemGrid(entries: entries, tab: tab)),
          ],
        );
      },
    );
  }
}

/// What you are currently wearing, always on screen.
///
/// This is the question the inventory is opened to answer most often, and it
/// used to be answerable only by scrolling a long list hunting for small
/// tick marks.
class _EquippedStrip extends ConsumerWidget {
  const _EquippedStrip({required this.entries});

  final List<InventoryEntry> entries;

  /// The shape of a loadout. A two-hander fills the weapon slot and blanks the
  /// off hand, which the grid below could never show.
  static const _slots = [
    (ItemSlot.mainHand, 'Weapon', Icons.colorize),
    (ItemSlot.offHand, 'Off hand', Icons.shield_outlined),
    (ItemSlot.armor, 'Armor', Icons.checkroom),
    (ItemSlot.trinket, 'Trinket', Icons.auto_awesome),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final worn = entries.where((e) => e.isEquipped).toList();
    final stats = ref.watch(effectiveStatsProvider);

    InventoryEntry? find(ItemSlot slot) {
      for (final entry in worn) {
        final itemSlot = entry.item.slot;
        if (itemSlot == slot) return entry;
        // A two-hander shows under the weapon slot rather than vanishing.
        if (slot == ItemSlot.mainHand && itemSlot == ItemSlot.twoHand) {
          return entry;
        }
      }
      return null;
    }

    final twoHanded =
        worn.any((e) => e.item.slot == ItemSlot.twoHand);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('Equipped', style: theme.textTheme.titleSmall),
              const Spacer(),
              if (stats != null)
                Text(
                  'iLvl ${stats.itemLevel}',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (slot, label, icon) in _slots)
                Expanded(
                  child: _SlotBox(
                    entry: find(slot),
                    label: label,
                    icon: icon,
                    // An off hand the two-hander is using is occupied, not
                    // empty, and saying so stops it reading as a gap to fill.
                    blockedBy: slot == ItemSlot.offHand && twoHanded
                        // Reads as an explanation of what the weapon is doing,
                        // not as the name of the slot -- 'Two-handed' sat
                        // where 'Off hand' does and looked like a slot title.
                        ? 'Both hands'
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlotBox extends StatelessWidget {
  const _SlotBox({
    required this.entry,
    required this.label,
    required this.icon,
    this.blockedBy,
  });

  final InventoryEntry? entry;
  final String label;
  final IconData icon;
  final String? blockedBy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = entry?.item;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          if (item != null)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => _ItemSheet(entry: entry!),
              ),
              child: ItemIcon(item: item, size: 46),
            )
          else
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant,
                  style: BorderStyle.solid,
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant
                    .withValues(alpha: blockedBy != null ? 0.3 : 0.55),
              ),
            ),
          const SizedBox(height: 5),
          Text(
            blockedBy ?? label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: item == null
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBar extends ConsumerWidget {
  const _TabBar({required this.selected});

  final InventoryTab selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Row(
        children: [
          for (final tab in InventoryTab.values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ChoiceChip(
                  // Three labels sized to fit, rather than five in a strip
                  // that scrolled the last one off the edge of the screen.
                  label: SizedBox(
                    width: double.infinity,
                    child: Text(tab.label, textAlign: TextAlign.center),
                  ),
                  selected: selected == tab,
                  showCheckmark: false,
                  onSelected: (_) =>
                      ref.read(inventoryTabProvider.notifier).select(tab),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemGrid extends ConsumerWidget {
  const _ItemGrid({required this.entries, required this.tab});

  final List<InventoryEntry> entries;
  final InventoryTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider).value;

    final visible = entries.where(tab.matches).toList()
      // Worn first, then best gear, then everything else. A player scanning
      // for an upgrade should not have to hunt for the good items.
      ..sort((a, b) {
        if (a.isEquipped != b.isEquipped) return a.isEquipped ? -1 : 1;
        final byLevel = b.item.itemLevel.compareTo(a.item.itemLevel);
        if (byLevel != 0) return byLevel;
        return a.item.name.compareTo(b.item.name);
      });

    if (visible.isEmpty) {
      return EmptyState(
        icon: tab.icon,
        title: 'No ${tab.label.toLowerCase()} yet',
        message: tab.emptyMessage,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        // Sized by width rather than a fixed column count, so a tablet uses
        // the space instead of stretching three columns across it.
        maxCrossAxisExtent: 130,
        mainAxisExtent: 150,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final entry = visible[index];

        // Grade is what decides sell-or-keep, and it is the word the collect
        // dialog already uses. Rarity is still there in the border colour.
        final grade = GatheringContent.materialById(entry.item.id)?.grade;

        return ItemCard(
          item: entry.item,
          quantity: entry.quantity,
          isEquipped: entry.isEquipped,
          caption: grade == null ? null : 'Grade $grade',
          locked: player != null && !entry.item.usableBy(player.level),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (_) => _ItemSheet(entry: entry),
          ),
        ).animate().fadeIn(duration: 160.ms);
      },
    );
  }
}

class _ItemSheet extends ConsumerWidget {
  const _ItemSheet({required this.entry});

  final InventoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final item = entry.item;
    final playerId = ref.watch(currentPlayerIdProvider);
    final player = ref.watch(playerProvider).value;
    final meetsLevel = player == null || item.usableBy(player.level);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ItemIcon(item: item, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: item.rarity.color),
                      ),
                      Text(
                        '${item.rarity.label} · ${item.archetype.label}'
                        '${item.isEquippable ? ' · ${item.slot.label}' : ''}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (entry.quantity > 1)
                  Text('×${entry.quantity}',
                      style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            Text(item.description, style: theme.textTheme.bodyMedium),

            // The full stat spread lives here rather than on every grid tile,
            // which is what let the tiles drop to one number each.
            if (item.isEquippable) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatChip(
                      icon: Icons.shield_moon_outlined,
                      value: 'iLvl ${item.itemLevel}'),
                  if (item.attackBonus != 0)
                    StatChip(icon: Icons.colorize, value: 'ATK +${item.attackBonus}'),
                  if (item.defenseBonus != 0)
                    StatChip(
                        icon: Icons.shield_outlined,
                        value: 'DEF +${item.defenseBonus}'),
                  if (item.speedBonus != 0)
                    StatChip(
                      icon: Icons.speed,
                      value: 'SPD ${item.speedBonus > 0 ? '+' : ''}'
                          '${item.speedBonus}',
                    ),
                  if (item.hpBonus != 0)
                    StatChip(
                        icon: Icons.favorite_outline, value: 'HP +${item.hpBonus}'),
                ],
              ),
            ],

            if (!meetsLevel) ...[
              const SizedBox(height: 12),
              Text(
                'Requires level ${item.levelRequirement}.',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],

            const SizedBox(height: 18),

            if (item.isEquippable)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (playerId == null || (!meetsLevel && !entry.isEquipped))
                      ? null
                      : () async {
                          final repo = ref.read(inventoryRepositoryProvider);
                          if (entry.isEquipped) {
                            await repo.unequip(playerId, item);
                          } else {
                            await repo.equip(playerId, item);
                          }
                          if (context.mounted) Navigator.of(context).pop();
                        },
                  icon: Icon(
                      entry.isEquipped ? Icons.remove_circle_outline : Icons.check),
                  label: Text(entry.isEquipped ? 'Unequip' : 'Equip'),
                ),
              ),

            if (item.slot == ItemSlot.consumable)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: playerId == null
                      ? null
                      : () async {
                          final used = await ref
                              .read(inventoryRepositoryProvider)
                              .consume(playerId, item.id);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    used ? 'Used ${item.name}.' : 'None left.'),
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.local_drink_outlined),
                  label: const Text('Use'),
                ),
              ),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: (playerId == null || entry.isEquipped)
                    ? null
                    : () => _sell(context, ref, playerId),
                icon: const Icon(Icons.sell_outlined),
                label: Text(
                  entry.isEquipped
                      ? 'Unequip before selling'
                      : 'Sell one · ${item.sellValue} gold',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sell(BuildContext context, WidgetRef ref, String playerId) async {
    final player = ref.read(playerProvider).value;
    if (player == null) return;

    final earned =
        await ref.read(inventoryRepositoryProvider).sell(playerId, entry.item, 1);
    if (earned == null) return;

    await ref.read(playerControllerProvider.notifier).save(
          player.copyWith(gold: player.gold + earned),
        );

    if (!context.mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sold for $earned gold.')),
    );
  }
}
