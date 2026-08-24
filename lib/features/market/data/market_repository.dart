import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/domain/item.dart';
import '../../inventory/data/inventory_repository.dart';
import '../domain/market_order.dart';

/// Player-driven market board.
///
/// Trades are inherently shared state, so unlike inventory there is no offline
/// mode — a listing only exists once the server has it. Gold and item transfer
/// happen inside a Postgres function so a purchase can never half-apply and
/// leave one side out of pocket.
class MarketRepository {
  MarketRepository(this._supabase, this._inventory);

  final SupabaseClient _supabase;
  final InventoryRepository _inventory;

  static const _orders = 'market_orders';
  static const _transactions = 'market_transactions';

  /// Browses the board. Filtering is done server-side where it is cheap
  /// (side, status, archetype) and client-side where it needs catalog
  /// knowledge (enchant level, name search).
  Future<List<MarketOrder>> browse(MarketFilter filter, {int limit = 200}) async {
    final rows = await _supabase
        .from(_orders)
        .select()
        .eq('side', filter.side.name)
        .eq('status', OrderStatus.active.name)
        .gt('remaining', 0)
        .order('unit_price', ascending: filter.side == OrderSide.sell)
        .limit(limit);

    return rows
        .map(_fromRow)
        .where(filter.matches)
        .toList();
  }

  Future<List<MarketOrder>> myOrders(String playerId) async {
    final rows = await _supabase
        .from(_orders)
        .select()
        .eq('seller_id', playerId)
        .order('created_at', ascending: false);

    return rows.map(_fromRow).toList();
  }

  /// Best bid/ask and recent average for one item.
  Future<MarketQuote> quote(String itemId) async {
    final sells = await _supabase
        .from(_orders)
        .select('unit_price')
        .eq('item_id', itemId)
        .eq('side', OrderSide.sell.name)
        .eq('status', OrderStatus.active.name)
        .order('unit_price')
        .limit(1);

    final buys = await _supabase
        .from(_orders)
        .select('unit_price')
        .eq('item_id', itemId)
        .eq('side', OrderSide.buy.name)
        .eq('status', OrderStatus.active.name)
        .order('unit_price', ascending: false)
        .limit(1);

    final recent = await _supabase
        .from(_transactions)
        .select('unit_price')
        .eq('item_id', itemId)
        .order('occurred_at', ascending: false)
        .limit(20);

    final prices = recent
        .map((r) => (r['unit_price'] as num?)?.toInt() ?? 0)
        .where((p) => p > 0)
        .toList();

    return MarketQuote(
      itemId: itemId,
      lowestSell:
          sells.isEmpty ? null : (sells.first['unit_price'] as num).toInt(),
      highestBuy:
          buys.isEmpty ? null : (buys.first['unit_price'] as num).toInt(),
      recentAverage: prices.isEmpty
          ? null
          : prices.reduce((a, b) => a + b) ~/ prices.length,
      activeListings: sells.length,
    );
  }

  Future<List<MarketTransaction>> history(String itemId, {int limit = 50}) async {
    final rows = await _supabase
        .from(_transactions)
        .select()
        .eq('item_id', itemId)
        .order('occurred_at', ascending: false)
        .limit(limit);

    return rows
        .map((row) => MarketTransaction(
              id: row['id'] as String,
              orderId: row['order_id'] as String? ?? '',
              itemId: row['item_id'] as String,
              buyerId: row['buyer_id'] as String? ?? '',
              sellerId: row['seller_id'] as String? ?? '',
              unitPrice: (row['unit_price'] as num?)?.toInt() ?? 0,
              quantity: (row['quantity'] as num?)?.toInt() ?? 0,
              occurredAt:
                  DateTime.tryParse(row['occurred_at'] as String? ?? '')?.toUtc() ??
                      DateTime.now().toUtc(),
            ))
        .toList();
  }

  /// Lists items for sale. The stock is removed from the local inventory only
  /// after the server accepts, so a failed call cannot delete the items.
  Future<MarketError?> listForSale({
    required String playerId,
    required Item item,
    required int quantity,
    required int unitPrice,
  }) async {
    if (unitPrice < 1) return MarketError.invalidPrice;

    final held = await _inventory.read(playerId);
    final entry = held.where((e) => e.item.id == item.id).firstOrNull;
    if (entry == null || entry.quantity < quantity || entry.isEquipped) {
      return MarketError.notEnoughItems;
    }

    try {
      await _supabase.rpc<void>('market_list', params: {
        'p_item_id': item.id,
        'p_quantity': quantity,
        'p_unit_price': unitPrice,
      });
    } catch (_) {
      return MarketError.offline;
    }

    await _inventory.consume(playerId, item.id, quantity: quantity);
    return null;
  }

  /// Buys from an existing sell order.
  ///
  /// Gold debit, gold credit, and order decrement all happen inside
  /// `market_buy`; the client only mirrors the item into local inventory once
  /// the server has confirmed.
  Future<MarketError?> buy({
    required String playerId,
    required MarketOrder order,
    required int quantity,
    required int playerGold,
  }) async {
    if (order.sellerId == playerId) return MarketError.ownOrder;
    if (!order.isActive || quantity > order.remaining) {
      return MarketError.orderGone;
    }
    if (playerGold < order.unitPrice * quantity) {
      return MarketError.notEnoughGold;
    }

    try {
      await _supabase.rpc<void>('market_buy', params: {
        'p_order_id': order.id,
        'p_quantity': quantity,
      });
    } catch (_) {
      return MarketError.offline;
    }

    final item = order.item;
    if (item != null) {
      await _inventory.addAll(playerId, List.filled(quantity, item));
    }
    return null;
  }

  /// Cancels a listing and returns the unsold stock.
  Future<MarketError?> cancel({
    required String playerId,
    required MarketOrder order,
  }) async {
    try {
      await _supabase.rpc<void>('market_cancel', params: {'p_order_id': order.id});
    } catch (_) {
      return MarketError.offline;
    }

    final item = order.item;
    if (item != null && order.remaining > 0) {
      await _inventory.addAll(playerId, List.filled(order.remaining, item));
    }
    return null;
  }

  MarketOrder _fromRow(Map<String, dynamic> row) => MarketOrder(
        id: row['id'] as String,
        itemId: row['item_id'] as String,
        sellerId: row['seller_id'] as String? ?? '',
        sellerName: row['seller_name'] as String? ?? 'Unknown',
        side: row['side'] == OrderSide.buy.name ? OrderSide.buy : OrderSide.sell,
        unitPrice: (row['unit_price'] as num?)?.toInt() ?? 0,
        quantity: (row['quantity'] as num?)?.toInt() ?? 0,
        remaining: (row['remaining'] as num?)?.toInt() ?? 0,
        createdAt:
            DateTime.tryParse(row['created_at'] as String? ?? '')?.toUtc() ??
                DateTime.now().toUtc(),
        expiresAt:
            DateTime.tryParse(row['expires_at'] as String? ?? '')?.toUtc() ??
                DateTime.now().toUtc().add(const Duration(days: 7)),
        status: OrderStatus.values.firstWhere(
          (s) => s.name == row['status'],
          orElse: () => OrderStatus.active,
        ),
      );
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}
