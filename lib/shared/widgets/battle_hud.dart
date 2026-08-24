import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/domain/battle_action.dart';
import '../../core/theme/app_theme.dart';
import '../../features/combat_pvp/domain/battle.dart';

/// One combatant's state, as the HUD needs it.
class BattleHudSide {
  const BattleHudSide({
    required this.name,
    required this.hp,
    required this.maxHp,
    this.subtitle,
    this.buffs = BuffSet.none,
  });

  final String name;
  final int hp;
  final int maxHp;

  /// A short qualifier under the name — item level, floor, rank.
  final String? subtitle;

  /// What this side is carrying into the next exchange. Shown because a buff
  /// the player cannot see is a buff they cannot plan around.
  final BuffSet buffs;

  double get fraction => maxHp <= 0 ? 0 : (hp / maxHp).clamp(0.0, 1.0);
  bool get isDown => hp <= 0;
}

/// The fight header: both health bars, facing each other.
///
/// Sits above the roll log so the two questions a player asks mid-fight —
/// "how am I doing" and "how is it doing" — are answered without scrolling,
/// while the log below stays free to scroll on its own.
///
/// The bars mirror: the player's drains right-to-left and the enemy's
/// left-to-right, toward the centre. That matches the log convention (yours on
/// the left, theirs on the right) so the whole screen reads one way.
class BattleHud extends StatelessWidget {
  const BattleHud({
    required this.player,
    required this.enemy,
    this.footnote,
    this.flash,
    super.key,
  });

  final BattleHudSide player;
  final BattleHudSide enemy;

  /// The most recent damage, floated over whichever side took it. Its key must
  /// change per hit or the animation will not replay.
  final BattleFlash? flash;

  /// Optional line under the bars — floor number, turn count, status.
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _SidePanel(
                    side: player,
                    color: CombatPalette.playerHit,
                    alignEnd: false,
                    flash: flash?.side == BattleSide.player ? flash : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'vs',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: _SidePanel(
                    side: enemy,
                    color: CombatPalette.enemyHit,
                    alignEnd: true,
                    flash: flash?.side == BattleSide.opponent ? flash : null,
                  ),
                ),
              ],
            ),
            if (footnote != null) ...[
              const SizedBox(height: 8),
              Text(
                footnote!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.side,
    required this.color,
    required this.alignEnd,
    this.flash,
  });

  final BattleHudSide side;
  final Color color;
  final BattleFlash? flash;

  /// Mirrors the panel so the enemy's bar drains toward the centre.
  final bool alignEnd;

  /// Below this the bar turns amber, then red — a health bar that only ever
  /// gets shorter makes "am I about to die" a measuring exercise.
  static const warnAt = 0.35;
  static const dangerAt = 0.15;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fraction = side.fraction;

    final barColor = switch (fraction) {
      _ when side.isDown => theme.colorScheme.onSurfaceVariant,
      < dangerAt => const Color(0xFFE53935),
      < warnAt => const Color(0xFFFFA726),
      _ => color,
    };

    final panel = Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          side.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: theme.textTheme.titleSmall?.copyWith(
            color: side.isDown ? theme.colorScheme.onSurfaceVariant : null,
            decoration: side.isDown ? TextDecoration.lineThrough : null,
          ),
        ),
        if (side.subtitle != null)
          Text(
            side.subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 6),
        // Directionality flips the fill so the enemy's bar empties toward the
        // middle. Rotating or scaling it would flip the text with it.
        Directionality(
          textDirection: alignEnd ? TextDirection.rtl : TextDirection.ltr,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: TweenAnimationBuilder<double>(
              // Health slides rather than snapping, so a big hit is visible as
              // movement even if the player was reading the log at the time.
              // End-only: no fill-up on the first build, animates on every
              // change after.
              tween: Tween<double>(end: fraction),
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 9,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
          ),
        ),
        if (side.buffs.active.isNotEmpty) ...[
          const SizedBox(height: 5),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            alignment: alignEnd ? WrapAlignment.end : WrapAlignment.start,
            children: [
              for (final buff in side.buffs.active)
                _BuffChip(buff: buff, stacks: side.buffs.focus),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Text(
          '${side.hp} / ${side.maxHp}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: barColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );

    final hit = flash;
    if (hit == null) return panel;

    // Floated rather than inserted, so the bars never jump when a number
    // appears over them.
    return Stack(
      clipBehavior: Clip.none,
      alignment: alignEnd ? Alignment.topRight : Alignment.topLeft,
      children: [
        panel,
        Positioned(
          top: -6,
          left: alignEnd ? null : 0,
          right: alignEnd ? 0 : null,
          child: DamageFlash(
            key: hit.key,
            damage: hit.damage,
            side: hit.side,
            isCritical: hit.isCritical,
          ),
        ),
      ],
    );
  }
}

/// A single hit, for the floating number over a health bar.
class BattleFlash {
  const BattleFlash({
    required this.side,
    required this.damage,
    required this.isCritical,
    required this.key,
  });

  /// Which side *took* the damage.
  final BattleSide side;
  final int damage;
  final bool isCritical;

  /// Must differ between hits, or Flutter reuses the widget and the number
  /// sits there instead of floating up again.
  final Key key;
}

/// Floating damage number, thrown up when a side takes a hit.
class DamageFlash extends StatelessWidget {
  const DamageFlash({
    required this.damage,
    required this.side,
    required this.isCritical,
    super.key,
  });

  final int damage;
  final BattleSide side;
  final bool isCritical;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isCritical
        ? CombatPalette.critical(side)
        : CombatPalette.hit(side);

    return Text(
      '-$damage',
      style: theme.textTheme.titleMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w800,
      ),
    )
        .animate()
        .fadeIn(duration: 90.ms)
        .slideY(begin: 0.4, end: -0.6, duration: 640.ms, curve: Curves.easeOut)
        .fadeOut(delay: 380.ms, duration: 260.ms);
  }
}

class _BuffChip extends StatelessWidget {
  const _BuffChip({required this.buff, required this.stacks});

  final BattleBuff buff;

  /// Only meaningful for [BattleBuff.focused]; the others are on or off.
  final int stacks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color =
        buff.isGood ? const Color(0xFF4FC3F7) : theme.colorScheme.error;

    return Tooltip(
      message: buff.hint,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(
          buff == BattleBuff.focused && stacks > 1
              ? '${buff.label} ×$stacks'
              : buff.label,
          style: theme.textTheme.labelSmall?.copyWith(color: color),
        ),
      ),
    );
  }
}
