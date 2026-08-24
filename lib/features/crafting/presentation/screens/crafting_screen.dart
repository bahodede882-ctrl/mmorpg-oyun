import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/game_content.dart';
import '../../../../core/domain/item.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/progression_providers.dart';
import '../../../../core/providers/progression_recorder.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../../profession/domain/profession.dart';
import '../../domain/recipe.dart';

/// Crafting and enchanting.
///
/// Two tabs because they are different verbs: crafting turns materials into a
/// new item, enchanting takes something you already own and pushes it up the
/// power curve.
class CraftingScreen extends ConsumerWidget {
  const CraftingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Craft', icon: Icon(Icons.hardware_outlined, size: 18)),
              Tab(text: 'Enchant', icon: Icon(Icons.auto_awesome, size: 18)),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [_CraftTab(), _EnchantTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CraftTab extends ConsumerWidget {
  const _CraftTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final professions = ref.watch(professionsProvider).value ?? const {};
    final inventory = ref.watch(inventoryProvider).value ?? const [];

    // Show what the player's skills can actually make, one tier below and at
    // their unlock, rather than the entire thousand-item catalog.
    final craftable = <Recipe>[];
    for (final archetype in ItemArchetype.values) {
      if (!archetype.isWeapon && !archetype.isArmor) continue;

      final profession = Recipe.professionFor(archetype);
      final level = professions[profession]?.level ?? 1;
      final maxTier = professions[profession]?.tierUnlocked ?? 1;

      for (var tier = maxTier; tier >= 1 && craftable.length < 60; tier--) {
        final candidates = GameContent.itemsFor(archetype, tier);
        if (candidates.isEmpty) continue;

        final recipe = Recipe.forItem(candidates.first);
        if (recipe == null) continue;
        if (recipe.professionLevelRequired > level) continue;

        craftable.add(recipe);
        break;
      }
    }

    if (craftable.isEmpty) {
      return const EmptyState(
        icon: Icons.hardware_outlined,
        title: 'Nothing craftable yet',
        message: 'Level a processing profession to unlock recipes.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'What you can make is set by your professions. Level a skill to '
          'unlock higher tiers.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        for (final recipe in craftable)
          _RecipeCard(recipe: recipe, inventory: inventory),
      ].animate(interval: 35.ms).fadeIn(duration: 200.ms),
    );
  }
}

class _RecipeCard extends ConsumerStatefulWidget {
  const _RecipeCard({required this.recipe, required this.inventory});

  final Recipe recipe;
  final List<InventoryEntry> inventory;

  @override
  ConsumerState<_RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends ConsumerState<_RecipeCard> {
  bool _busy = false;

  int _held(String itemId) {
    for (final entry in widget.inventory) {
      if (entry.item.id == itemId) return entry.quantity;
    }
    return 0;
  }

  bool get _hasMaterials => widget.recipe.ingredients
      .every((i) => _held(i.itemId) >= i.quantity);

  Future<void> _craft() async {
    final playerId = ref.read(currentPlayerIdProvider);
    if (playerId == null || _busy || !_hasMaterials) return;

    setState(() => _busy = true);
    try {
      final inventory = ref.read(inventoryRepositoryProvider);

      // Consume first: if any consume fails the craft does not happen, so a
      // partial spend cannot produce a free item.
      for (final ingredient in widget.recipe.ingredients) {
        final ok = await inventory.consume(playerId, ingredient.itemId,
            quantity: ingredient.quantity);
        if (!ok) return;
      }

      await inventory.addAll(playerId, [widget.recipe.output]);
      await ref.read(progressionRecorderProvider).crafted(
            widget.recipe.profession,
            widget.recipe.xpReward,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Crafted ${widget.recipe.output.name}.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.recipe.output;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ItemIcon(item: item, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: item.rarity.color)),
                      Text(
                        '${item.tierLabel} · iLvl ${item.itemLevel} · '
                        '${widget.recipe.profession.label}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final ingredient in widget.recipe.ingredients)
                  _IngredientChip(
                    itemId: ingredient.itemId,
                    needed: ingredient.quantity,
                    held: _held(ingredient.itemId),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (_hasMaterials && !_busy) ? _craft : null,
                icon: const Icon(Icons.hardware_outlined),
                label: Text(_hasMaterials ? 'Craft' : 'Missing materials'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientChip extends StatelessWidget {
  const _IngredientChip({
    required this.itemId,
    required this.needed,
    required this.held,
  });

  final String itemId;
  final int needed;
  final int held;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = GameContent.itemById(itemId);
    final enough = held >= needed;

    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: item == null ? null : ItemIcon(item: item, size: 20),
      label: Text(
        '${item?.name ?? itemId} $held/$needed',
        style: theme.textTheme.labelSmall?.copyWith(
          color: enough ? null : theme.colorScheme.error,
        ),
      ),
    );
  }
}

class _EnchantTab extends ConsumerWidget {
  const _EnchantTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final inventory = ref.watch(inventoryProvider).value ?? const [];

    final upgradable = inventory
        .where((e) => e.item.isEquippable && e.item.enchant < Item.maxEnchant)
        .toList();

    if (upgradable.isEmpty) {
      return const EmptyState(
        icon: Icons.auto_awesome,
        title: 'Nothing to enchant',
        message: 'Find or craft equipment first.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Each enchantment is worth roughly a full tier — and costs '
          'accordingly.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        for (final entry in upgradable) _EnchantCard(entry: entry),
      ].animate(interval: 35.ms).fadeIn(duration: 200.ms),
    );
  }
}

class _EnchantCard extends ConsumerStatefulWidget {
  const _EnchantCard({required this.entry});

  final InventoryEntry entry;

  @override
  ConsumerState<_EnchantCard> createState() => _EnchantCardState();
}

class _EnchantCardState extends ConsumerState<_EnchantCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.entry.item;
    final recipe = EnchantRecipe.forItem(item);
    if (recipe == null) return const SizedBox.shrink();

    final inventory = ref.watch(inventoryProvider).value ?? const [];
    final player = ref.watch(playerProvider).value;
    final professions = ref.watch(professionsProvider).value ?? const {};
    final alchemy = professions[ProfessionKind.alchemy]?.level ?? 1;

    var essenceHeld = 0;
    for (final e in inventory) {
      if (e.item.id == recipe.essence) essenceHeld = e.quantity;
    }

    final hasEssence = essenceHeld >= recipe.essenceCount;
    final hasGold = (player?.gold ?? 0) >= recipe.goldCost;
    final hasSkill = alchemy >= recipe.professionLevelRequired;
    final canEnchant = hasEssence && hasGold && hasSkill && !_busy;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ItemIcon(item: item, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: item.rarity.color)),
                      Row(
                        children: [
                          Text(item.tierLabel, style: theme.textTheme.bodySmall),
                          const Icon(Icons.arrow_right_alt, size: 16),
                          Text(
                            recipe.output.tierLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Shows exactly what changes, so the player can judge the cost.
            _StatDelta(before: item, after: recipe.output),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _IngredientChip(
                  itemId: recipe.essence,
                  needed: recipe.essenceCount,
                  held: essenceHeld,
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.monetization_on_outlined, size: 15),
                  label: Text(
                    '${recipe.goldCost}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: hasGold ? null : theme.colorScheme.error,
                    ),
                  ),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.science_outlined, size: 15),
                  label: Text(
                    'Alchemy ${recipe.professionLevelRequired}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: hasSkill ? null : theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: canEnchant ? _enchant : null,
                icon: const Icon(Icons.auto_awesome),
                label: Text('Enchant to ${recipe.output.tierLabel}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _enchant() async {
    final playerId = ref.read(currentPlayerIdProvider);
    final player = ref.read(playerProvider).value;
    final recipe = EnchantRecipe.forItem(widget.entry.item);
    if (playerId == null || player == null || recipe == null || _busy) return;

    setState(() => _busy = true);
    try {
      final inventory = ref.read(inventoryRepositoryProvider);

      final paidEssence = await inventory.consume(playerId, recipe.essence,
          quantity: recipe.essenceCount);
      if (!paidEssence) return;

      final consumedItem =
          await inventory.consume(playerId, widget.entry.item.id);
      if (!consumedItem) return;

      await inventory.addAll(playerId, [recipe.output]);
      await ref
          .read(playerControllerProvider.notifier)
          .save(player.copyWith(gold: player.gold - recipe.goldCost));
      await ref
          .read(progressionRecorderProvider)
          .enchanted(recipe.output.itemLevel);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Now ${recipe.output.name}.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// Side-by-side stat comparison. Players consistently ask for this and its
/// absence is a common complaint about the genre.
class _StatDelta extends StatelessWidget {
  const _StatDelta({required this.before, required this.after});

  final Item before;
  final Item after;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final rows = <(String, int, int)>[
      ('ATK', before.attackBonus, after.attackBonus),
      ('DEF', before.defenseBonus, after.defenseBonus),
      ('HP', before.hpBonus, after.hpBonus),
      ('CRIT', before.critRating, after.critRating),
      ('iLvl', before.itemLevel, after.itemLevel),
    ].where((r) => r.$2 != 0 || r.$3 != 0).toList();

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final (label, from, to) in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$label ', style: theme.textTheme.labelSmall),
              Text('$from', style: theme.textTheme.bodySmall),
              const Icon(Icons.arrow_right_alt, size: 14),
              Text(
                '$to',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

