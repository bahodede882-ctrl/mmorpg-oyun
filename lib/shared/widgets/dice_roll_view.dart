import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/domain/attack_roll.dart';
import '../../core/theme/app_theme.dart';
import '../../features/combat_pvp/domain/battle.dart';

/// An attack die that tumbles through random faces, then settles on the one
/// the engine actually rolled.
///
/// The tumble is presentation only. The result was decided by [AttackRoll]
/// before this widget was built, so nothing here can change the outcome — the
/// animation shows the roll, it does not make it.
class DiceRollView extends StatefulWidget {
  const DiceRollView({
    required this.roll,
    required this.side,
    this.size = 44,
    this.animate = true,
    super.key,
  });

  final AttackRoll roll;

  /// Who rolled it. Drives the hue, so a die is attributable on its own even
  /// when the text beside it has scrolled out of reach.
  final BattleSide side;

  final double size;

  /// False for lines already scrolled past, so a long replay does not have
  /// thirty dice tumbling at once.
  final bool animate;

  /// How long the die tumbles before settling.
  /// Tumble plus the text reveal that follows it must fit inside one replay
  /// beat, or lines start landing on top of each other.
  static const tumble = Duration(milliseconds: 400);

  @override
  State<DiceRollView> createState() => _DiceRollViewState();
}

class _DiceRollViewState extends State<DiceRollView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _random = Random();

  /// The face currently shown while tumbling; ignored once settled.
  int _shown = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DiceRollView.tumble,
    );

    if (widget.animate) {
      // Faces change on a fixed cadence rather than every frame, which reads
      // as a die tumbling instead of a blur of noise.
      _controller.addListener(() {
        final step = (_controller.value * 9).floor();
        if (step != _lastStep) {
          _lastStep = step;
          setState(() => _shown = 1 + _random.nextInt(widget.roll.die.sides));
        }
      });
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  int _lastStep = -1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roll = widget.roll;
    final color = CombatPalette.of(widget.side, roll.outcome);
    final natural = roll.die.isCritical || roll.die.isFumble;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final settled = _controller.isCompleted || !widget.animate;
        final face = settled ? roll.die.face : _shown;

        final die = Container(
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: settled
                ? color.withValues(
                    alpha: natural
                        ? 0.34
                        : CombatPalette.fillAlpha(roll.outcome),
                  )
                : theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(widget.size * 0.22),
            border: Border.all(
              color: settled ? color : theme.colorScheme.outlineVariant,
              width: natural && settled ? 2 : 1,
            ),
          ),
          child: Text(
            '$face',
            style: theme.textTheme.titleMedium?.copyWith(
              color: settled ? color : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        );

        if (!settled) {
          // Tumbling: rock the die rather than spinning it a full turn, so the
          // number stays readable the whole way through.
          final wobble = sin(_controller.value * pi * 6) * 0.12;
          return Transform.rotate(angle: wobble, child: die);
        }

        // The settle pop belongs to the roll that just happened. Replaying it
        // for history would set every visible die bouncing again each time the
        // list rebuilt on scroll.
        if (!widget.animate) return die;

        return die
            .animate()
            .scaleXY(
              begin: natural ? 1.35 : 1.15,
              end: 1,
              duration: 260.ms,
              curve: Curves.elasticOut,
            )
            .fadeIn(duration: 120.ms);
      },
    );
  }

}

/// A full combat line: the die, what it needed, and what happened.
///
/// Whose blow it was is signalled twice, on purpose. Colour carries it (green
/// out, red in), and the row is mirrored so the player's strikes hang off the
/// left and incoming ones off the right. Red-green is the most common form of
/// colour blindness, so a log that leaned on hue alone would be unreadable for
/// a real slice of players.
class DiceCombatLine extends StatelessWidget {
  const DiceCombatLine({
    required this.roll,
    required this.message,
    required this.side,
    this.animate = true,
    super.key,
  });

  final AttackRoll roll;
  final String message;

  /// Who struck.
  final BattleSide side;

  final bool animate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final natural = roll.die.isCritical || roll.die.isFumble;
    final color = CombatPalette.of(side, roll.outcome);
    final outgoing = side == BattleSide.player;

    final text = Column(
      crossAxisAlignment:
          outgoing ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          message,
          textAlign: outgoing ? TextAlign.start : TextAlign.end,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: roll.isCritical ? FontWeight.w600 : null,
          ),
        ),
        Text(
          natural
              ? (roll.die.isCritical ? 'Natural 20' : 'Natural 1')
              // Only worth showing the arithmetic when speed moved it.
              : (roll.die.modifier == 0
                  ? roll.requirement
                  : '${roll.label} · ${roll.requirement}'),
          textAlign: outgoing ? TextAlign.start : TextAlign.end,
          style: theme.textTheme.labelSmall?.copyWith(
            color: natural
                ? color
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            fontWeight: natural ? FontWeight.w700 : null,
          ),
        ),
      ],
    );

    final row = <Widget>[
      DiceRollView(roll: roll, side: side, animate: animate, size: 40),
      const SizedBox(width: 12),
      Expanded(child: _reveal(text)),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: outgoing ? row : row.reversed.toList(),
      ),
    );
  }

  /// Holds the text back until the die has settled. Revealing "Natural 20"
  /// while the die is still tumbling spoils the only moment the animation
  /// exists for. History lines skip this rather than animating to a hidden
  /// state -- a `target: 0` fade would leave the whole log blank.
  Widget _reveal(Widget child) => animate
      ? child.animate().fadeIn(delay: DiceRollView.tumble, duration: 180.ms)
      : child;
}
