import 'dart:math';

import '../../features/combat_pvp/domain/battle.dart';
import 'battle_action.dart';
import 'attack_roll.dart';
import 'dice.dart';

/// Deterministic turn-based combat resolver.
///
/// Takes an injectable [Random] so battles are reproducible in tests and so
/// the same algorithm can run server-side against a shared seed — the client
/// result is a *prediction*, and the server's word is final for PvP.
class CombatEngine {
  const CombatEngine({this.maxTurns = 60, this.dice = const Dice()});

  final Dice dice;

  /// Safety valve: two high-defense combatants could otherwise stalemate.
  final int maxTurns;

  static const _critMultiplier = 1.8;

  /// Faces on the attack die. Every probability below is expressed as a whole
  /// number of these, which is what makes the roll readable: 5% is one face.
  static const attackDieSides = 20;

  /// Momentum, earned on a natural 20, pays out on the *next* attack.
  static const momentumBonus = 1.25;

  /// Guard halves the next hit taken. Halving rather than negating keeps a
  /// defensive turn a trade -- you gave up a turn of damage for it.
  static const guardReduction = 0.5;

  /// A natural 1 leaves you open. The punishment lands on the enemy's next
  /// blow rather than immediately, so a fumble is a mistake you can still
  /// answer by guarding.
  static const exposedPenalty = 1.5;

  /// Half-width of the hidden damage spread.
  ///
  /// Total damage variance is a budget, not a free parameter: the round-robin
  /// contracts are sensitive to how far damage swings. The roll bands took
  /// +/-10% of it, so the hidden die gives back the same, keeping the combined
  /// spread where it was tuned while moving most of the randomness onto the
  /// die the player can actually see.
  /// Ceiling on the damage die once Focus has pushed it past its own faces.
  ///
  /// Three stacks is +9, so a focused strike can reach 29. Capped at 26 to keep
  /// the payoff at a legible +25% rather than an open-ended one.
  static const focusedVarianceCap = 26;

  // --- Balance constants -------------------------------------------------
  // Every one of these exists to stop a single stat becoming the only stat
  // worth stacking. See doc/balance.md for the reasoning and the curves.

  /// Crit floor everyone has, before any rating.
  static const baseCritChance = 0.05;

  /// Crit is hard-capped well below certainty, so a crit build is a strong
  /// tilt rather than a guarantee.
  static const maxCritChance = 0.50;

  /// Rating at which half the remaining crit headroom is bought. Higher means
  /// crit costs more to stack.
  static const critHalfPoint = 140.0;

  /// Mitigation is `def / (def + K)`, where K scales with the *attacker's*
  /// item level. Without that scaling, a fixed K makes armor trivial at high
  /// tiers (or absolute at low ones).
  ///
  /// K must grow on the *same curve* as the defense it is divided against.
  /// The stat budget grows as `powerTier^1.45`, so K uses the same exponent —
  /// scaling it linearly instead makes armor steadily stronger every tier
  /// (measured drift: 18% mitigation at T2 rising to 43% at T9).
  ///
  /// Tuned so full plate sits near 40-45% and cloth near 25% at every tier.
  static const mitigationBase = 5.0;
  static const mitigationScale = 3.5;
  static const mitigationExponent = 1.45;

  /// Hard ceiling on damage reduction. Full-plate builds must still take
  /// damage, or tanks become unkillable rather than durable.
  static const maxMitigation = 0.75;

  /// Crit chance from a rating, with diminishing returns toward [maxCritChance].
  static double critChanceFor(int critRating) {
    if (critRating <= 0) return baseCritChance;
    final headroom = maxCritChance - baseCritChance;
    return baseCritChance + headroom * (critRating / (critRating + critHalfPoint));
  }

  /// Fraction of incoming damage removed by [defense] against an attacker of
  /// [attackerItemLevel].
  static double mitigationFor(int defense, int attackerItemLevel) {
    if (defense <= 0) return 0;

    // itemLevel/100 recovers the power tier, which is the axis the stat
    // budget is defined on.
    final powerTier = max(1.0, attackerItemLevel / 100);
    final k = mitigationBase + mitigationScale * pow(powerTier, mitigationExponent);

    return (defense / (defense + k)).clamp(0.0, maxMitigation);
  }

  /// Plays a whole fight out with both sides always choosing
  /// [BattleAction.strike].
  ///
  /// Runs through the same [takeTurn] the interactive battle uses, so the
  /// balance framework measures the fight players actually have — momentum,
  /// exposure and all. An auto-resolver with its own copy of the maths drifts
  /// from the played game, and the drift is invisible until the numbers stop
  /// meaning anything.
  BattleOutcome resolve({
    required Combatant player,
    required Combatant enemy,
    required Random random,
    int? playerStartingHp,
  }) {
    var hero = Fighter(
      combatant: player,
      hp: playerStartingHp ?? player.maxHp,
    );
    var foe = Fighter(combatant: enemy, hp: enemy.maxHp);

    final events = <BattleEvent>[];

    // Faster combatant opens; ties favour the player.
    var playerActs = player.speed >= enemy.speed;
    var turns = 0;

    while (hero.hp > 0 && foe.hp > 0 && turns < maxTurns) {
      turns++;

      final result = takeTurn(
        actor: playerActs ? hero : foe,
        target: playerActs ? foe : hero,
        action: BattleAction.strike,
        side: playerActs ? BattleSide.player : BattleSide.opponent,
        random: random,
      );

      if (playerActs) {
        hero = result.actor;
        foe = result.target;
      } else {
        foe = result.actor;
        hero = result.target;
      }

      events.add(result.event);
      playerActs = !playerActs;
    }

    // A turn-limit stalemate is scored as a loss for the attacker, so players
    // cannot farm unwinnable fights for free.
    final won = foe.hp <= 0 && hero.hp > 0;

    events.add(
      BattleEvent(
        type: won ? BattleEventType.victory : BattleEventType.defeat,
        actor: won ? BattleSide.player : BattleSide.opponent,
        message: won
            ? '${enemy.name} falls.'
            : (hero.hp <= 0
                ? '${player.name} collapses.'
                : 'The fight drags to an exhausted stalemate.'),
        playerHpAfter: hero.hp,
        enemyHpAfter: foe.hp,
      ),
    );

    return BattleOutcome(
      playerWon: won,
      events: events,
      playerHpRemaining: hero.hp,
      turnsTaken: turns,
      playerMaxHp: player.maxHp,
      enemyMaxHp: enemy.maxHp,
    );
  }

  /// Speed's effect on the attack die, in faces.
  ///
  /// The old engine added 1.5% miss chance per point of speed the defender
  /// held; one face is 5%, so 0.3 faces per point reproduces that exactly
  /// while making it something the player can see on the die.
  static int speedModifierFor(Combatant attacker, Combatant defender) =>
      ((attacker.speed - defender.speed) * 0.3).round().clamp(-6, 6);

  /// Lowest natural face that crits, from a crit rating.
  ///
  /// Always at least one face, so a natural 20 crits for everyone — the same
  /// rule the travel table uses, and the reason a fresh character can still
  /// land a lucky hit.
  static int critFacesFor(int critRating) =>
      max(1, (critChanceFor(critRating) * attackDieSides).round());

  /// Rolls one attack.
  ///
  /// [action] and [buffs] shift the die; neither touches the crit rule. Crit
  /// stays keyed to the natural face and the attacker's rating, so Focus buys
  /// a better *band* rather than a better crit chance — the independence of
  /// accuracy and crit is a balance property worth keeping.
  AttackRoll rollAttack(
    Combatant attacker,
    Combatant defender,
    Random random, {
    BattleAction action = BattleAction.strike,
    BuffSet buffs = BuffSet.none,
  }) {
    final die = dice.roll(
      attackDieSides,
      random,
      modifier: speedModifierFor(attacker, defender) +
          action.rollModifier +
          buffs.attackRollBonus,
    );

    final critFrom = attackDieSides + 1 - critFacesFor(attacker.critRating);

    // Naturals are absolute, exactly as on the travel table: a 1 always
    // misses however fast you are, a 20 always crits however slow.
    //
    // Crit is read off the *natural* face so speed and Focus tilt accuracy
    // without also tilting crit -- the two were independent before and stay so.
    final missed = die.isFumble || die.total < AttackRoll.hitFrom;

    // Rolled only when the blow lands, which is what the engine has always
    // done. The branch is deterministic given the attack die, so a seeded
    // replay still reproduces exactly.
    final damageDie = missed
        ? const DiceRoll(sides: attackDieSides, face: 1)
        : dice.roll(attackDieSides, random, modifier: buffs.attackRollBonus);
    final crit = !die.isFumble &&
        (die.isCritical || die.face >= critFrom);

    final band = switch (damageDie.total) {
      _ when missed => AttackOutcome.miss,
      <= AttackRoll.glancingUpTo => AttackOutcome.glancing,
      >= AttackRoll.strongFrom => AttackOutcome.strong,
      _ => AttackOutcome.hit,
    };

    return AttackRoll(
      die: die,
      damageDie: damageDie,
      critFrom: critFrom,
      band: band,
      outcome: missed
          ? AttackOutcome.miss
          : crit
              ? AttackOutcome.critical
              : band,
    );
  }

  /// Resolves one attack into damage.
  ///
  /// Called with the defaults this is exactly the strike the engine has always
  /// made, which is what lets the balance framework keep measuring the real
  /// thing while the player gains choices on top.
  /// Public so the interactive turn API can reuse the exact same strike the
  /// auto-resolver uses -- two code paths would drift.
  Strike strikeFor(
    Combatant attacker,
    Combatant defender,
    Random random, {
    BattleAction action = BattleAction.strike,
    BuffSet attackerBuffs = BuffSet.none,
    BuffSet defenderBuffs = BuffSet.none,
  }) {
    final roll = rollAttack(
      attacker,
      defender,
      random,
      action: action,
      buffs: attackerBuffs,
    );

    if (roll.isMiss) {
      return Strike(BattleEventType.miss, 0, roll);
    }

    // Defense gives diminishing mitigation rather than a flat subtraction, and
    // is measured against the attacker's item level so armor holds its value
    // across the whole progression instead of falling off a cliff.
    final mitigation = mitigationFor(defender.defense, attacker.itemLevel);
    final base = attacker.attack * (1 - mitigation);

    // The damage die *is* the variance, exactly as it always was -- the band
    // is a label on where it landed, not an extra multiplier on top.
    //
    // This distinction was expensive to learn. Making the band a real
    // multiplier added a second, discrete source of randomness; replacing the
    // variance with it removed a continuous one. Both changed how far damage
    // swings, and the round-robin contracts turned out to be sensitive to
    // exactly that: the strongest build went unanswerable at 0.575-0.65 under
    // every spread tried. Left as a pure relabelling, the maths is unchanged
    // and the contracts hold.
    final varianceRoll = roll.damageDie.total.clamp(1, focusedVarianceCap);
    final variance = 0.85 + (varianceRoll - 1) * (0.30 / (attackDieSides - 1));

    final raw = base *
        variance *
        action.power *
        (roll.isCritical ? _critMultiplier : 1.0) *
        (attackerBuffs.momentum ? momentumBonus : 1.0) *
        (defenderBuffs.guarded ? guardReduction : 1.0) *
        (defenderBuffs.exposed ? exposedPenalty : 1.0);

    return Strike(
      roll.isCritical ? BattleEventType.critical : BattleEventType.attack,
      max(1, raw.round()),
      roll,
    );
  }

  String describeStrike(
    String actor,
    String target,
    Strike strike, [
    BattleAction action = BattleAction.strike,
  ]) {
    return switch (strike.type) {
      BattleEventType.miss => '$actor lunges — $target slips the blow.',
      BattleEventType.critical =>
        '$actor finds the gap! ${strike.damage} damage to $target.',
      _ => '$actor strikes $target for ${strike.damage}.',
    };
  }
}

/// One resolved blow: what it was, how much it did, and the dice behind it.
class Strike {
  const Strike(this.type, this.damage, this.roll);
  final BattleEventType type;
  final int damage;
  final AttackRoll roll;
}

/// One side's state part-way through an interactive battle.
class Fighter {
  const Fighter({
    required this.combatant,
    required this.hp,
    this.buffs = BuffSet.none,
  });

  final Combatant combatant;
  final int hp;
  final BuffSet buffs;

  bool get isDown => hp <= 0;

  Fighter copyWith({int? hp, BuffSet? buffs}) => Fighter(
        combatant: combatant,
        hp: hp ?? this.hp,
        buffs: buffs ?? this.buffs,
      );
}

/// The result of one combatant taking one turn.
class TurnResult {
  const TurnResult({
    required this.actor,
    required this.target,
    required this.event,
  });

  final Fighter actor;
  final Fighter target;
  final BattleEvent event;
}

/// Turn-by-turn combat, for battles the player is actually playing.
///
/// [CombatEngine.resolve] is this same maths with both sides always choosing
/// [BattleAction.strike] and never carrying a buff, which is why the balance
/// framework still measures the real thing: choices are strictly additive on
/// top of the fight it has always simulated.
extension InteractiveCombat on CombatEngine {
  TurnResult takeTurn({
    required Fighter actor,
    required Fighter target,
    required BattleAction action,
    required BattleSide side,
    required Random random,
  }) {
    if (!action.dealsDamage) {
      final buffs = switch (action) {
        BattleAction.guard => actor.buffs.copyWith(guarded: true),
        BattleAction.focus =>
          actor.buffs.copyWith(focus: actor.buffs.focus + 1),
        _ => actor.buffs,
      };

      return TurnResult(
        actor: actor.copyWith(buffs: buffs),
        target: target,
        event: BattleEvent(
          type: BattleEventType.defend,
          actor: side,
          message: action == BattleAction.guard
              ? '${actor.combatant.name} braces.'
              : '${actor.combatant.name} takes aim.',
          playerHpAfter: side == BattleSide.player ? actor.hp : target.hp,
          enemyHpAfter: side == BattleSide.player ? target.hp : actor.hp,
        ),
      );
    }

    final strike = strikeFor(
      actor.combatant,
      target.combatant,
      random,
      action: action,
      attackerBuffs: actor.buffs,
      defenderBuffs: target.buffs,
    );

    final targetHp =
        (target.hp - strike.damage).clamp(0, target.combatant.maxHp).toInt();

    // A natural 20 leaves you with the initiative; a natural 1 leaves you
    // open. Both land on the *next* exchange rather than this one, so a
    // fumble is a mistake you still get a turn to answer.
    final actorBuffs = actor.buffs.spentOnAttack().copyWith(
          momentum: strike.roll.die.isCritical,
          exposed: strike.roll.die.isFumble,
        );

    return TurnResult(
      actor: actor.copyWith(buffs: actorBuffs),
      target: target.copyWith(
        hp: targetHp,
        buffs: target.buffs.spentOnDefence(),
      ),
      event: BattleEvent(
        type: strike.type,
        actor: side,
        message: describeStrike(
          actor.combatant.name,
          target.combatant.name,
          strike,
          action,
        ),
        damage: strike.damage,
        roll: strike.roll,
        playerHpAfter: side == BattleSide.player ? actor.hp : targetHp,
        enemyHpAfter: side == BattleSide.player ? targetHp : actor.hp,
      ),
    );
  }

  /// What the enemy does on its turn.
  ///
  /// Legible on purpose: guard when badly hurt, otherwise mostly strike with
  /// the occasional heavy. A player should be able to learn the pattern —
  /// unpredictable-but-unreadable is not the same as difficult.
  BattleAction chooseEnemyAction(Fighter enemy, Fighter foe, Random random) {
    final hurt = enemy.hp / enemy.combatant.maxHp;
    if (hurt < 0.3 && !enemy.buffs.guarded && random.nextInt(3) == 0) {
      return BattleAction.guard;
    }
    return random.nextInt(4) == 0 ? BattleAction.heavy : BattleAction.strike;
  }
}
