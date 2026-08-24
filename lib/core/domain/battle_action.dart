/// What a combatant can do on their turn.
///
/// Four choices, in the shape a player already understands from turn-based
/// games: one reliable, one risky, one defensive, one setup. Deliberately not
/// a per-item movelist — the gear system already carries build identity, and a
/// second layer of unique abilities on top would be a lot to learn for the
/// same decision.
enum BattleAction { strike, heavy, guard, focus }

extension BattleActionX on BattleAction {
  String get label => switch (this) {
        BattleAction.strike => 'Strike',
        BattleAction.heavy => 'Heavy',
        BattleAction.guard => 'Guard',
        BattleAction.focus => 'Focus',
      };

  String get hint => switch (this) {
        BattleAction.strike => 'Reliable damage',
        BattleAction.heavy => 'Big, but easy to fumble',
        BattleAction.guard => 'Halve the next hit',
        BattleAction.focus => 'Improve your next roll',
      };

  bool get dealsDamage =>
      this == BattleAction.strike || this == BattleAction.heavy;

  /// Damage multiplier before the roll band is applied.
  double get power => switch (this) {
        BattleAction.strike => 1.0,
        BattleAction.heavy => 1.6,
        _ => 0.0,
      };

  /// Adjustment to the attack die. Heavy trades accuracy for weight, which is
  /// what stops it being strictly better than Strike.
  int get rollModifier => switch (this) {
        BattleAction.heavy => -4,
        _ => 0,
      };
}

/// A temporary state a combatant is carrying.
///
/// All four are consumed by the next relevant event rather than ticking down
/// on a timer: "this applies to your next attack" is one thing to remember,
/// and a duration counter would be two.
enum BattleBuff {
  /// From a natural 20. Your next attack hits harder.
  momentum,

  /// From Guard. The next hit you take is halved.
  guarded,

  /// From Focus, up to three stacks. Each adds to your next attack roll —
  /// this is the dice buff the whole system is built around.
  focused,

  /// From a natural 1. The next hit you take lands harder.
  exposed,
}

extension BattleBuffX on BattleBuff {
  String get label => switch (this) {
        BattleBuff.momentum => 'Momentum',
        BattleBuff.guarded => 'Guarded',
        BattleBuff.focused => 'Focused',
        BattleBuff.exposed => 'Exposed',
      };

  String get hint => switch (this) {
        BattleBuff.momentum => 'Next attack deals more',
        BattleBuff.guarded => 'Next hit taken is halved',
        BattleBuff.focused => 'Adds to your next attack roll',
        BattleBuff.exposed => 'Next hit taken lands harder',
      };

  bool get isGood =>
      this == BattleBuff.momentum ||
      this == BattleBuff.guarded ||
      this == BattleBuff.focused;
}

/// One side's temporary state.
class BuffSet {
  const BuffSet({
    this.momentum = false,
    this.guarded = false,
    this.exposed = false,
    this.focus = 0,
  });

  final bool momentum;
  final bool guarded;
  final bool exposed;

  /// Focus stacks, 0..[maxFocus].
  final int focus;

  static const maxFocus = 3;

  /// Faces added to the attack die per stack. Three stacks is +9 on a d20,
  /// which meaningfully shifts the band without guaranteeing a crit.
  static const focusPerStack = 3;

  static const none = BuffSet();

  int get attackRollBonus => focus * focusPerStack;

  bool get isEmpty => !momentum && !guarded && !exposed && focus == 0;

  List<BattleBuff> get active => [
        if (momentum) BattleBuff.momentum,
        if (guarded) BattleBuff.guarded,
        if (exposed) BattleBuff.exposed,
        if (focus > 0) BattleBuff.focused,
      ];

  BuffSet copyWith({
    bool? momentum,
    bool? guarded,
    bool? exposed,
    int? focus,
  }) =>
      BuffSet(
        momentum: momentum ?? this.momentum,
        guarded: guarded ?? this.guarded,
        exposed: exposed ?? this.exposed,
        focus: (focus ?? this.focus).clamp(0, maxFocus),
      );

  /// After attacking: everything that fed the attack is spent.
  BuffSet spentOnAttack() => copyWith(momentum: false, focus: 0);

  /// After being hit: the defensive states resolve.
  BuffSet spentOnDefence() => copyWith(guarded: false, exposed: false);
}
