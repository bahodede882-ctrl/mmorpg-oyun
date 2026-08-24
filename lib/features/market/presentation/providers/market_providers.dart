import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/game_content.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/domain/item.dart';
import '../../../../core/providers/app_providers.dart';
import '../../data/market_repository.dart';
import '../../domain/market_order.dart';

final marketRepositoryProvider =
    Provider<MarketRepository>((ref) => sl<MarketRepository>());

class MarketFilterNotifier extends Notifier<MarketFilter> {
  @override
  MarketFilter build() {
    // Orders resolve their item lazily; wiring the resolver here keeps the
    // domain layer free of a dependency on the content layer.
    MarketOrder.itemResolver = GameContent.itemById;
    return const MarketFilter();
  }

  void setSearch(String value) => state = state.copyWith(search: value);

  void setArchetype(ItemArchetype? archetype) => state = archetype == null
      ? state.copyWith(clearArchetype: true)
      : state.copyWith(archetype: archetype);

  void setMinEnchant(int value) => state = state.copyWith(minEnchant: value);

  void setSide(OrderSide side) => state = state.copyWith(side: side);
}

final marketFilterProvider =
    NotifierProvider<MarketFilterNotifier, MarketFilter>(
  MarketFilterNotifier.new,
);

final marketListingsProvider = FutureProvider<List<MarketOrder>>((ref) {
  final filter = ref.watch(marketFilterProvider);
  return ref.watch(marketRepositoryProvider).browse(filter);
});

final myMarketOrdersProvider = FutureProvider<List<MarketOrder>>((ref) {
  final playerId = ref.watch(currentPlayerIdProvider);
  if (playerId == null) return Future.value(const []);
  return ref.watch(marketRepositoryProvider).myOrders(playerId);
});

/// Price signal for one item, used by the sell dialog to suggest a price.
final marketQuoteProvider =
    FutureProvider.family<MarketQuote, String>((ref, itemId) {
  return ref.watch(marketRepositoryProvider).quote(itemId);
});
