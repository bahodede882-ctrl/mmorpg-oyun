import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/domain/item.dart';
import '../../core/theme/app_theme.dart';

/// A labelled progress bar used for HP, XP, energy, and activity timers.
class StatBar extends StatelessWidget {
  const StatBar({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
    this.showNumbers = true,
    this.trailing,
    super.key,
  });

  final String label;
  final num value;
  final num max;
  final Color color;
  final bool showNumbers;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final fraction = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0).toDouble();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: theme.textTheme.labelSmall),
            ),
            if (showNumbers)
              Text(
                trailing ?? '${value.round()} / ${max.round()}',
                style: theme.textTheme.labelSmall,
              ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

/// Small currency/stat chip used across the HUD.
class StatChip extends StatelessWidget {
  const StatChip({
    required this.icon,
    required this.value,
    this.color,
    super.key,
  });

  final IconData icon;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color ?? theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(value, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

/// Item icon with rarity ring. Falls back to a slot glyph when the item has
/// no art yet, so missing assets never render as a broken box.
class ItemIcon extends StatelessWidget {
  const ItemIcon({required this.item, this.size = 44, super.key});

  final Item item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = item.iconUrl;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: item.rarity.color, width: 1.6),
        color: item.rarity.color.withValues(alpha: 0.12),
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? Icon(item.archetype.icon, size: size * 0.5, color: item.rarity.color)
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (_, _) => Center(
                child: SizedBox(
                  width: size * 0.3,
                  height: size * 0.3,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (_, _, _) =>
                  Icon(item.archetype.icon, size: size * 0.5, color: item.rarity.color),
            ),
    );
  }
}

/// Row used in inventory and loot lists.
class ItemTile extends StatelessWidget {
  const ItemTile({
    required this.item,
    this.quantity = 1,
    this.isEquipped = false,
    this.onTap,
    this.trailing,
    super.key,
  });

  final Item item;
  final int quantity;
  final bool isEquipped;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: ItemIcon(item: item),
      title: Row(
        children: [
          Flexible(
            child: AutoSizeText(
              item.name,
              maxLines: 1,
              minFontSize: 11,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(color: item.rarity.color),
            ),
          ),
          if (quantity > 1) ...[
            const SizedBox(width: 6),
            Text('×$quantity', style: theme.textTheme.labelMedium),
          ],
          if (isEquipped) ...[
            const SizedBox(width: 6),
            Icon(Icons.check_circle, size: 15, color: theme.colorScheme.primary),
          ],
        ],
      ),
      subtitle: AutoSizeText(
        _statLine(item),
        maxLines: 1,
        minFontSize: 10,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall,
      ),
      trailing: trailing,
    );
  }

  static String _statLine(Item item) {
    final parts = <String>[];
    if (item.attackBonus != 0) parts.add('ATK ${_signed(item.attackBonus)}');
    if (item.defenseBonus != 0) parts.add('DEF ${_signed(item.defenseBonus)}');
    if (item.speedBonus != 0) parts.add('SPD ${_signed(item.speedBonus)}');
    if (item.hpBonus != 0) parts.add('HP ${_signed(item.hpBonus)}');
    return parts.isEmpty ? item.rarity.label : parts.join(' · ');
  }

  static String _signed(int value) => value > 0 ? '+$value' : '$value';
}

/// Consistent empty state, used wherever a list has nothing in it or a
/// server-backed screen cannot reach the backend.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 14),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

/// Formats a countdown as `1h 04m` / `04:31`, which reads better than
/// Duration.toString() in a game HUD.
String formatDuration(Duration d) {
  if (d.inHours > 0) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours}h ${minutes}m';
  }
  final minutes = d.inMinutes.toString().padLeft(2, '0');
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Grid tile used by the inventory.
///
/// Deliberately shows one number, not four. The list version puts
/// "ATK +29 · DEF +2 · SPD -2 · HP +27" under every row, which is four
/// abbreviations the player has to decode on every item to find the one they
/// wanted. Item level answers "is this better?" on its own, and the full
/// spread is one tap away in the detail sheet.
class ItemCard extends StatelessWidget {
  const ItemCard({
    required this.item,
    this.quantity = 1,
    this.isEquipped = false,
    this.locked = false,
    this.caption,
    this.onTap,
    super.key,
  });

  final Item item;
  final int quantity;
  final bool isEquipped;

  /// Overrides the line under the name. Lets the caller say something more
  /// useful than a rarity word without this widget knowing why.
  final String? caption;

  /// Level-gated. Dimmed rather than hidden, so the player can see what they
  /// are working toward.
  final bool locked;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: Material(
        color: isEquipped
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isEquipped
                    ? theme.colorScheme.primary
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ItemIcon(item: item, size: 46),
                    if (quantity > 1)
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: Text(
                            '$quantity',
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                      ),
                    if (locked)
                      Positioned(
                        left: -2,
                        top: -2,
                        child: Icon(
                          Icons.lock,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 30,
                  child: Center(
                    child: AutoSizeText(
                      item.name,
                      maxLines: 2,
                      minFontSize: 9,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: item.rarity.color),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEquipped
                      ? 'Worn'
                      : caption ??
                          (item.isEquippable
                              ? 'iLvl ${item.itemLevel}'
                              : item.rarity.label),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isEquipped
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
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
