import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/item.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../domain/market_order.dart';
import '../providers/market_providers.dart';

/// Player-driven market board.
class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Browse', icon: Icon(Icons.storefront_outlined, size: 18)),
              Tab(text: 'My listings', icon: Icon(Icons.sell_outlined, size: 18)),
            ],
          ),
          const Expanded(
            child: TabBarView(children: [_BrowseTab(), _MyListingsTab()]),
          ),
        ],
      ),
    );
  }
}

class _BrowseTab extends ConsumerWidget {
  const _BrowseTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filter = ref.watch(marketFilterProvider);
    final listings = ref.watch(marketListingsProvider);

    return Column(
      children: [
        _FilterBar(filter: filter),
        Expanded(
          child: listings.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Market unreachable',
              message: 'Trading is between real players, so it needs the '
                  'backend online.',
              action: FilledButton.icon(
                onPressed: () => ref.invalidate(marketListingsProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ),
            data: (orders) {
              if (orders.isEmpty) {
                return const EmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'Nothing listed',
                  message: 'Be the first to put something up for sale.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) =>
                    _OrderTile(order: orders[index])
                        .animate()
                        .fadeIn(duration: 180.ms),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'Prices are set by players. Nothing here is sold by the game.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({required this.filter});

  final MarketFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(marketFilterProvider.notifier);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search items',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: notifier.setSearch,
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              FilterChip(
                label: const Text('All'),
                selected: filter.archetype == null,
                onSelected: (_) => notifier.setArchetype(null),
              ),
              const SizedBox(width: 8),
              for (final archetype in ItemArchetype.values)
                if (archetype.isWeapon || archetype.isArmor)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(archetype.label),
                      selected: filter.archetype == archetype,
                      onSelected: (_) => notifier.setArchetype(archetype),
                    ),
                  ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (var e = 0; e <= Item.maxEnchant; e++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(e == 0 ? 'Any enchant' : '+$e or better'),
                    selected: (filter.minEnchant ?? 0) == e,
                    onSelected: (_) => notifier.setMinEnchant(e),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderTile extends ConsumerWidget {
  const _OrderTile({required this.order});

  final MarketOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final item = order.item;
    if (item == null) return const SizedBox.shrink();

    return ListTile(
      leading: ItemIcon(item: item),
      title: Row(
        children: [
          Flexible(
            child: Text(
              item.name,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: item.rarity.color),
            ),
          ),
          const SizedBox(width: 6),
          Text(item.tierLabel, style: theme.textTheme.labelSmall),
        ],
      ),
      subtitle: Text(
        'iLvl ${item.itemLevel} · ${order.remaining} left · ${order.sellerName}',
        style: theme.textTheme.bodySmall,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('${order.unitPrice}',
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: const Color(0xFFFFC107))),
          Text('each', style: theme.textTheme.labelSmall),
        ],
      ),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => _BuySheet(order: order),
      ),
    );
  }
}

class _BuySheet extends ConsumerStatefulWidget {
  const _BuySheet({required this.order});

  final MarketOrder order;

  @override
  ConsumerState<_BuySheet> createState() => _BuySheetState();
}

class _BuySheetState extends ConsumerState<_BuySheet> {
  int _quantity = 1;
  bool _busy = false;

  Future<void> _buy() async {
    final playerId = ref.read(currentPlayerIdProvider);
    final player = ref.read(playerProvider).value;
    if (playerId == null || player == null || _busy) return;

    setState(() => _busy = true);
    try {
      final error = await ref.read(marketRepositoryProvider).buy(
            playerId: playerId,
            order: widget.order,
            quantity: _quantity,
            playerGold: player.gold,
          );

      if (!mounted) return;

      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
        return;
      }

      // Gold is debited server-side; mirror it locally so the HUD is correct
      // without waiting for a refetch.
      await ref.read(playerControllerProvider.notifier).save(
            player.copyWith(
              gold: player.gold - widget.order.unitPrice * _quantity,
            ),
          );

      ref.invalidate(marketListingsProvider);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.order.item;
    if (item == null) return const SizedBox.shrink();

    final total = widget.order.unitPrice * _quantity;
    final player = ref.watch(playerProvider).value;
    final affordable = (player?.gold ?? 0) >= total;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ItemIcon(item: item, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: item.rarity.color)),
                      Text(
                        '${item.tierLabel} · iLvl ${item.itemLevel} · '
                        '${item.archetype.label}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (item.attackBonus != 0)
                  StatChip(icon: Icons.colorize, value: 'ATK +${item.attackBonus}'),
                if (item.defenseBonus != 0)
                  StatChip(
                      icon: Icons.shield_outlined,
                      value: 'DEF +${item.defenseBonus}'),
                if (item.hpBonus != 0)
                  StatChip(
                      icon: Icons.favorite_outline, value: 'HP +${item.hpBonus}'),
                if (item.critRating != 0)
                  StatChip(
                      icon: Icons.flash_on_outlined,
                      value: 'CRIT +${item.critRating}'),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text('Quantity'),
                const Spacer(),
                IconButton(
                  onPressed:
                      _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_quantity', style: theme.textTheme.titleMedium),
                IconButton(
                  onPressed: _quantity < widget.order.remaining
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Total', style: theme.textTheme.titleSmall),
                const Spacer(),
                Text(
                  '$total gold',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: affordable
                        ? const Color(0xFFFFC107)
                        : theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (affordable && !_busy) ? _buy : null,
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(affordable ? 'Buy' : 'Not enough gold'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyListingsTab extends ConsumerWidget {
  const _MyListingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myMarketOrdersProvider);

    return mine.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load your listings',
        action: FilledButton.icon(
          onPressed: () => ref.invalidate(myMarketOrdersProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ),
      data: (orders) {
        if (orders.isEmpty) {
          return const EmptyState(
            icon: Icons.sell_outlined,
            title: 'You have nothing listed',
            message: 'Sell something from your inventory to start trading.',
          );
        }

        return ListView.separated(
          itemCount: orders.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final order = orders[index];
            final item = order.item;
            if (item == null) return const SizedBox.shrink();

            return ListTile(
              leading: ItemIcon(item: item),
              title: Text(item.name,
                  style: TextStyle(color: item.rarity.color)),
              subtitle: Text(
                '${order.remaining}/${order.quantity} left · '
                '${order.unitPrice} each · ${order.status.name}',
              ),
              trailing: order.isActive
                  ? TextButton(
                      onPressed: () async {
                        final playerId = ref.read(currentPlayerIdProvider);
                        if (playerId == null) return;
                        await ref.read(marketRepositoryProvider).cancel(
                              playerId: playerId,
                              order: order,
                            );
                        ref.invalidate(myMarketOrdersProvider);
                      },
                      child: const Text('Cancel'),
                    )
                  : null,
            );
          },
        );
      },
    );
  }
}
