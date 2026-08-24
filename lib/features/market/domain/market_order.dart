import '../../../core/domain/item.dart';

enum OrderSide { sell, buy }

enum OrderStatus { active, filled, cancelled, expired }

/// A listing on the market board.
///
/// Orders reference an item *id* rather than an embedded item, so enchanted
/// variants (`..._t5_e2`) list naturally and a catalog change never
/// invalidates history.
class MarketOrder {
  const MarketOrder({
    required this.id,
    required this.itemId,
    required this.sellerId,
    required this.sellerName,
    required this.side,
    required this.unitPrice,
    required this.quantity,
    required this.remaining,
    required this.createdAt,
    required this.expiresAt,
    this.status = OrderStatus.active,
  });

  final String id;
  final String itemId;
  final String sellerId;
  final String sellerName;
  final OrderSide side;

  /// Price per unit, in gold. Total is [unitPrice] × quantity.
  final int unitPrice;

  final int quantity;
  final int remaining;
  final DateTime createdAt;
  final DateTime expiresAt;
  final OrderStatus status;

  int get totalPrice => unitPrice * remaining;

  bool get isActive => status == OrderStatus.active && remaining > 0;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  /// Resolved item, or null if the id no longer exists in the catalog.
  Item? get item => _resolver?.call(itemId);

  /// Injected so the domain layer stays free of a content-layer import.
  static Item? Function(String id)? _resolver;
  static set itemResolver(Item? Function(String id) resolver) =>
      _resolver = resolver;

  MarketOrder copyWith({int? remaining, OrderStatus? status}) => MarketOrder(
        id: id,
        itemId: itemId,
        sellerId: sellerId,
        sellerName: sellerName,
        side: side,
        unitPrice: unitPrice,
        quantity: quantity,
        remaining: remaining ?? this.remaining,
        createdAt: createdAt,
        expiresAt: expiresAt,
        status: status ?? this.status,
      );
}

/// A completed trade. Kept separately from orders so price history survives
/// the order being filled and removed.
class MarketTransaction {
  const MarketTransaction({
    required this.id,
    required this.orderId,
    required this.itemId,
    required this.buyerId,
    required this.sellerId,
    required this.unitPrice,
    required this.quantity,
    required this.occurredAt,
  });

  final String id;
  final String orderId;
  final String itemId;
  final String buyerId;
  final String sellerId;
  final int unitPrice;
  final int quantity;
  final DateTime occurredAt;

  int get total => unitPrice * quantity;
}

/// Aggregated price signal for one item, so players can price sensibly rather
/// than guessing — the single biggest quality-of-life feature a market board
/// can offer.
class MarketQuote {
  const MarketQuote({
    required this.itemId,
    required this.lowestSell,
    required this.highestBuy,
    required this.recentAverage,
    required this.activeListings,
  });

  final String itemId;
  final int? lowestSell;
  final int? highestBuy;
  final int? recentAverage;
  final int activeListings;

  /// The gap a trader can capture. Null when one side of the book is empty.
  int? get spread => (lowestSell != null && highestBuy != null)
      ? lowestSell! - highestBuy!
      : null;
}

/// Filters for browsing the board.
class MarketFilter {
  const MarketFilter({
    this.archetype,
    this.minTier,
    this.maxTier,
    this.minEnchant,
    this.search = '',
    this.side = OrderSide.sell,
  });

  final ItemArchetype? archetype;
  final int? minTier;
  final int? maxTier;
  final int? minEnchant;
  final String search;
  final OrderSide side;

  bool matches(MarketOrder order) {
    if (order.side != side) return false;
    if (!order.isActive) return false;

    final item = order.item;
    if (item == null) return false;

    if (archetype != null && item.archetype != archetype) return false;
    if (minTier != null && item.tier < minTier!) return false;
    if (maxTier != null && item.tier > maxTier!) return false;
    if (minEnchant != null && item.enchant < minEnchant!) return false;

    if (search.isNotEmpty &&
        !item.name.toLowerCase().contains(search.toLowerCase())) {
      return false;
    }

    return true;
  }

  MarketFilter copyWith({
    ItemArchetype? archetype,
    bool clearArchetype = false,
    int? minTier,
    int? maxTier,
    int? minEnchant,
    String? search,
    OrderSide? side,
  }) =>
      MarketFilter(
        archetype: clearArchetype ? null : (archetype ?? this.archetype),
        minTier: minTier ?? this.minTier,
        maxTier: maxTier ?? this.maxTier,
        minEnchant: minEnchant ?? this.minEnchant,
        search: search ?? this.search,
        side: side ?? this.side,
      );
}

/// Why a market action was refused. Returned rather than thrown so the UI can
/// show a specific message instead of a generic failure.
enum MarketError {
  notEnoughGold,
  notEnoughItems,
  orderGone,
  ownOrder,
  invalidPrice,
  offline,
}

extension MarketErrorX on MarketError {
  String get message => switch (this) {
        MarketError.notEnoughGold => 'You cannot afford that.',
        MarketError.notEnoughItems => 'You do not have enough to list.',
        MarketError.orderGone => 'That listing was already taken.',
        MarketError.ownOrder => 'You cannot buy your own listing.',
        MarketError.invalidPrice => 'Set a price of at least 1 gold.',
        MarketError.offline => 'The market needs a connection.',
      };
}
