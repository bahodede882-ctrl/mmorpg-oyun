# Balance framework

Every formula here is enforced by `test/progression_balance_test.dart`. If you
change a constant and a rule breaks, the test tells you which one.

## 1. The progression axis is item level

Character level is a soft gate (it still grants small stat gains). **Item level
decides power.**

```
item.itemLevel   = (tier + enchant) × 100          →  100 … 1400
player.itemLevel = Σ(item.itemLevel × slotWeight) / 4
```

Slot weights: `mainHand 1`, `offHand 1`, `twoHand 2`, `armor 1`, `trinket 1`.
Total weight is always 4, so an empty slot is a real power loss and a
two-hander is not penalised for leaving the off-hand empty.

## 2. Stat budget

One curve drives every item:

```
budget(powerTier) = 4 × powerTier^1.45
powerTier         = tier + enchant
```

Two-handed weapons occupy two slots, so they receive
`budget × 1.7`. Below 2.0 because consolidating into one item is itself
worth something — one drop to find, one item to enchant.

**Measured consequence of getting this wrong:** at 1.0× (one slot's budget) a
two-hander won 7% of matchups, because a one-hander plus shield simply carried
more total stats.

## 3. Enchantment: one enchant = one tier

This is the load-bearing rule. Enchantment does **not** apply a multiplier on
top of tier — it advances `powerTier`, so:

```
T4.1 ≡ T5.0     T5.2 ≡ T7.0     T5.4 ≡ T9.0
```

Growth is still exponential (`t^1.45` is super-linear, and each step adds more
than the last), but the curve stays **monotonic**. Any scheme where enchantment
scales independently of tier lets a cheap low-tier item overtake expensive
high-tier gear and inverts the entire economy.

Cost climbs faster than power — essence cost is `step²` and gold is
`sellValue × 1.5 × step` — so the last enchant is never the cheapest power in
the game.

## 4. Damage

```
mitigation = defense / (defense + K)          capped at 0.75
K          = 5 + 3.5 × powerTier^1.45         powerTier = attackerItemLevel/100

damage     = attack × (1 − mitigation) × variance × critMultiplier
variance   ∈ [0.85, 1.15]
```

**K must use the same exponent as the stat budget.** Defense values grow as
`t^1.45`; if K grows linearly, armor gets steadily stronger every tier
(measured drift: 18% mitigation at T2 rising to 43% at T9). With matched
exponents, full plate holds a stable 25–55% band at every tier — asserted per
tier by test.

The 0.75 cap exists so a tank is durable, not unkillable.

## 5. Critical strike

Crit is a **rating** fed into a diminishing curve, never a raw percentage:

```
critChance = 0.05 + 0.45 × rating / (rating + 140)     asymptote 0.50
```

Diminishing returns are what stop crit being the only stat worth stacking. A
fully committed crit build (max-enchant ranged weapon + leather armor) lands
above 25% but provably below the 50% cap.

Crit damage is a flat ×1.8.

## 6. Classless balance

There are no classes. A build is a weapon archetype × armor archetype, and the
budget spreads are what make them play differently:

| Archetype | ATK | DEF | SPD | HP | CRIT |
| --- | --- | --- | --- | --- | --- |
| One-hand melee | .52 | .05 | .18 | .15 | .20 |
| Two-hand melee | .86 | .05 | −.12 | .20 | .06 |
| Ranged | .50 | — | .30 | .05 | .36 |
| Arcane | .64 | — | .22 | .05 | .22 |
| Linen | .16 | .30 | .20 | .28 | .16 |
| Leather | .05 | .44 | .14 | .28 | .22 |
| Heavy | — | .72 | −.16 | .46 | — |
| Shield | — | .60 | −.08 | .35 | — |

Speed is multiplied by 0.45 when allocated because it is disproportionately
strong (it drives turn order *and* dodge). Crit rating is multiplied by 2.0
because it feeds a diminishing curve.

### The two contracts

A 12-build round robin (4 weapons × 3 armors), measured **symmetrically**,
must satisfy:

- **No dominant build** — best average win rate < 0.75
- **No dead build** — worst average win rate > 0.25
- **Every build has a counter** — no build's worst matchup exceeds 0.55

Measuring symmetrically matters: whoever is passed as `player` wins speed ties
and strikes first, so a one-sided measurement scores a *perfect mirror* at 0.67
and every conclusion drawn from it is wrong.

### Fair comparison

A one-handed weapon leaves the off-hand free and is measured **with a shield**;
a two-hander is not. That trade is the balance. Comparing them without it pits
a two-slot build against a one-slot build.

## 7. Enemies carry item levels too

Enemies have an `itemLevel`, scaled by dungeon floor. Without it every enemy is
treated as tier 1, `K` collapses to ~8, and enemy armor mitigates 75% of player
damage — which is exactly the regression that surfaced when item level was
first introduced.


## 8. Progression rates

Gameplay reaches tasks, quests and professions through a single translator
(`ProgressionRecorder`), so a screen reports *what happened* and never decides
what it advances.

```
gatherXp(item) = 5 + round(sqrt(sellValue) x 4)     per unit
craftXp        = budget(powerTier) x 2
professionXp   = 40 x (level-1) x level             cumulative, 50 levels
tierUnlocked   = (level-1)/5 + 1                    capped at 10
```

Gather XP is square-rooted against sell value on purpose. Wyrm scale is worth
100x a wheat sheaf; paying XP linearly would make every early node worthless
the moment a late one unlocked. The curve keeps the spread meaningful (13 vs
85 per unit) without collapsing the low tiers into filler.

Only materials train a skill. Equipment pulled out of a chest is loot, not a
harvest -- crediting it would let players level gathering without gathering.

### Story gates hold progress, not just claims

A story quest behind its item-level gate banks nothing. Gating only the *claim*
is not enough: a player who cleared dungeons at item level 50 would find the
item-level-250 quest already finished the moment it unlocked, and the chain
would collapse into a single item-level check.

The one exception is `reachedItemLevel`, which is judged against the level
being reported rather than the recorder's own, because the equip that crosses a
gate is the same event that should register on the quest behind it.

| Constant | Where | Guards |
| --- | --- | --- |
| `gatherXpFor` | `ProgressionRecorder` | node relevance across tiers |
| `xpForLevel` | `ProfessionProgress` | profession pacing |
| `requiresItemLevel` | `ObjectiveContent` | story chain order |


## 9. Dice

Every random outcome in the game rolls a real die through one primitive
(`Dice`), and the result is a value (`DiceRoll`) rather than a discarded
number — so travel can show the player exactly what it rolled.

Two rules hold everywhere, and they are what make modifiers safe to add:

- **A natural maximum is always the best result.** No amount of danger removes
  the jackpot.
- **A natural 1 is always the worst.** No amount of luck makes a roll safe.

Both are read off the unmodified face, so a modifier can never manufacture or
erase one.

### Travel: one d20 per roll

```
 nat 1   Caught off guard   ambush, and it costs a die
 2- 4    Ambush             enemy
 5- 6    Hazard             costs a die
 7-10    Nothing            scenery
11-13    Resource node
14-15    Traveller          coin
16-17    A find             an item
18-19    Shrine             hands 1-2 dice back
 nat 20  Treasure           doubled purse, triple XP, plus a boss-curve item
```

Outcomes are ordered worst to best up the die, and a test asserts that
ordering never breaks. Zones shift the roll with `travelModifier`:

| Zone | Modifier | Loot tier |
| --- | --- | --- |
| The Greenfields | 0 | 1 |
| The King's Road | −1 | 2 |
| The Sunken Mire | −2 | 3 |
| Ashfall Reach | −3 | 4 |

That one number replaced four hand-tuned weight maps. The trade is asserted:
a zone may not be both safer and richer than the one before it, or the earlier
zone becomes dead content.

### The pouch

```
maxRolls       = 10
secondsPerRoll = 720      10 x 720s = 2 hours to full
```

Ten is small on purpose. At 120 steps a step was worth nothing individually
and the feed was something to tap through; at ten, a natural 1 costs a tenth
of the session and is worth reading. Hazards take a die, shrines give one
back, so the pouch is a resource the table itself moves.

Daily and story targets were rebuilt around it — 20 rolls a day, not 40, and
50 for the opening quest rather than 100.

### Loot

```
drop count   1-11 nothing | 12-18 one | 19-20 two      (bosses: 2 + d3)
tier offset  1- 6 down    | 7-16 on tier | 17-19 up    | nat 20 two up
gathering    d100 per row against its chance; quantity is its own die
```

`luck` is a flat bonus to these dice, so a magic-find stat plugs in without
touching a table.

Rolling gathering rows as d100 rather than comparing a raw `nextDouble()`
makes the boundary statable and testable: a 0.85 row hits on 1-85 and misses
on 86. `rollDetailed` reports the misses too, so a trip can show why something
did not drop.



### Combat: one d20 per strike

Dungeon, travel and PvP strikes all roll the same attack die.

```
attack roll = d20 + speedMod        speedMod = round((atk.speed - def.speed) x 0.3), clamped +/-6
 nat 1   miss, always
 nat 20  critical, always
 total < 2                miss
 natural face >= critFrom critical
 otherwise                hit
```

This is a **re-expression of the old formula, not a retune.** Every probability
it replaced was already a multiple of 5%, which is one face of a d20:

| Old | New | Checked by |
| --- | --- | --- |
| `0.05 + speedGap x 0.015` miss | speed as a die modifier | miss rate within 3% at gaps 0/5/10/20 |
| `critChanceFor(rating)` | `critFrom = 21 - round(chance x 20)` | crit rate within 3% at 5 ratings |
| `0.85 + rand x 0.30` variance | a second d20 | crit-to-hit damage ratio stays 1.8 |

The 41 existing balance and combat tests passed unchanged after the switch,
which is the real evidence the curves survived.

Three rules are load-bearing:

- **Crit is read off the natural face, not the total.** Speed tilts accuracy
  only. The two were independent before and staying independent is what stops
  a speed build quietly becoming a crit build.
- **Damage variance is its own die.** Reusing the attack roll would make every
  crit land at maximum variance and inflate crit damage ~15% above the 1.8x
  the multiplier claims. A test measures the ratio to catch that.
- **PvP renders the server's die.** The socket parses `roll` off the event
  rather than rolling locally; a client-side die would eventually disagree with
  the damage printed beside it and the player would be watching a lie.

The animation is presentation only — `AttackRoll` is resolved before the widget
is built, so the tumble cannot change an outcome. The result text is held back
until the die settles, since revealing "Natural 20" mid-tumble spoils the only
moment the animation exists for.

### Reading a fight log

A line answers two questions, on two channels that do not collide:

- **Hue says who dealt it.** Green out, red in (`CombatPalette`). Crits are a
  vivid version of the *same* hue rather than a shared amber, because the crit
  is the line you most want to identify and amber-for-both hid whose it was.
  Misses keep the hue and lose the weight, so they stay attributable.
- **Intensity says what the die did.** Crit brighter, miss faded.

Colour is not the only signal: the row is mirrored, player strikes on the left
and incoming ones on the right. Red-green is the most common form of colour
blindness, so a log leaning on hue alone would be unreadable for a real slice
of players. Both channels are asserted by widget test.

### The fight screen

Health bars sit above the log, rolls below it:

```
+---------------------------------------+
|  Wanderer            The Rat King     |   names + item level
|  #########----       ----#########    |   bars face each other
|  179 / 193                 14 / 82    |   amber under 35%, red under 15%
|              Floor 3 of 3             |
+---------------------------------------+
|  [ 15 ]  Wanderer strikes for 19.     |
|          The Rat King finds  [ 20 ]   |   the roll log scrolls
+---------------------------------------+
```

Everything the bars draw comes off the same events the log prints, so the two
can never disagree. That required one fix first: `BattleEvent` used to carry
`actorHpAfter`/`targetHpAfter`, which a reader could only interpret after
working out who had swung. They are now `playerHpAfter`/`enemyHpAfter` — the
same viewpoint on every event, whoever acted. A test walks a whole fight
asserting health never climbs, which is what reading that pair backwards would
look like.

Floor headers carry the enemy `Combatant` and the player's HP entering the
floor. Without them the bars have no denominator until the first blow lands,
and the between-floor breather would never show.

Travel fights now reveal one blow per beat like the dungeon does. They used to
push every event at once, which meant the whole fight's dice tumbled
simultaneously and the health bars had nothing to count down.

PvP draws its bars only once the server has sent `playerMaxHp`/`opponentMaxHp`
in the match payload. Guessing a denominator from local stats would put a bar
on screen that quietly lies.



## 10. Gathering grades

Every gathering line stocks five grades. Grade is the whole mechanic: without
it a profession pays out one material and every session is the same session.

```
grade 1   vendor fodder, 3-4 at a time
grade 2   vendor fodder, 2-3 at a time
grade 3   crafting reagent, 1-2
grade 4   crafting reagent, always 1
grade 5   the rarest thing the line stocks, always 1
```

Grades 4 and 5 are capped at one per catch on purpose — two would make them
ordinary. Sell value climbs steeply with grade and a test asserts it never
inverts, so a rare catch is always worth *something*; the question is whether
it is worth more vendored or crafted.

### The catch roll

One d100 per cast, read off grade bands, with skill as a modifier rather than
a separate table:

```
  1- 55   grade 1
 56- 80   grade 2
 81- 93   grade 3
 94- 99   grade 4
    100   grade 5
skill bonus = 0 at level 1, +20 at level 50
```

Naturals are absolute, exactly as on the travel table and the attack die: a
natural 100 is the top grade for a novice, a natural 1 is the bottom for a
master. A lucky first cast can still land the catch of a lifetime.

Skill tilts the same ladder rather than revealing a new one — the bands a
beginner learns are the bands they keep. A level-50 fisher still lands the top
grade under 25% of the time, asserted by test: skill must not turn a rare
catch into a routine one.

A session is several independent casts (3-5 by activity), so one trip can turn
up a handful of trout *and* the eel.

### Recipes are fed by professions

Three parts, and the split is the point:

| Part | From | When |
| --- | --- | --- |
| Bulk | the paired gathering line, grade 1 | always, scaling with tier |
| Catalyst | the catalyst line, grade rising with tier | tier 4+ |
| Wood | woodcutting | tier 3+ |

```
smithing <- mining      catalyst: mining
tanning  <- hunting     catalyst: fishing
weaving  <- farming     catalyst: farming
alchemy  <- fishing     catalyst: fishing
```

Tanning takes its catalyst from fishing — fish leather and isinglass — which
is what makes a rare catch worth crafting with rather than selling. That is
the claim the whole grade system rests on, so it has its own test.

Catalyst grade by item tier: `<4 → none, <6 → 2, <8 → 3, <10 → 4, else 5`.
Nothing below tier 4 needs a rare catch: the early game has to be craftable
out of what a new character actually finds, or the profession loop never
starts. And a grade-5 catalyst is asked for **one at a time** — gating the top
tier behind finding, not behind grinding.

Woodcutting has no processing profession of its own, so it is the shared
secondary: hafts, frames and looms for every recipe from tier 3.



## 11. Turn-based combat

Fights are played, not watched. Each exchange the player picks one of four
actions; the enemy answers.

| Action | Effect |
| --- | --- |
| Strike | Normal damage |
| Heavy | x1.6 damage, -4 to the attack die |
| Guard | No damage; the next hit taken is halved |
| Focus | No damage; +3 to your next roll, stacking to 3 |

Four generic actions rather than per-item movesets: gear already carries build
identity, and a second layer of unique abilities would be a lot to learn for
the same decision.

### Dice buffs

```
natural 20  ->  Momentum   next attack x1.25
natural 1   ->  Exposed    next hit taken x1.5
Guard       ->  Guarded    next hit taken x0.5
Focus       ->  Focused    +3 per stack to the next roll
```

All four are consumed by the next relevant event rather than ticking on a
timer — "this applies to your next attack" is one thing to remember, a
duration counter is two.

### Two dice per attack

```
attack die   face + speed + action + focus   ->  miss / hit / crit
damage die   face + focus                    ->  glancing / hit / strong
```

The band **is** the damage spread, relabelled — not an extra multiplier. That
distinction was expensive to learn, and the reasoning is worth keeping:

- Making the band a real multiplier **added** a second discrete source of
  randomness. Replacing the variance die with it **removed** a continuous one.
  Both changed how far damage swings, and the round-robin contracts are
  sensitive to exactly that — measured breaches at 0.19 one way and 0.78 the
  other, under every band spread tried.
- Reading the band off the **attack** die tied it to the speed gap: a slow
  build *misses* on the low faces where a fast one merely glances, so the
  band's mean silently differed per build. That handed the slowest build in the
  game a matchup it could not lose. The band has its own die because of it.

### One engine

`resolve()` — the auto-resolver dungeons use and the balance framework
measures — runs through the same `takeTurn` as the interactive battle, with
both sides always choosing Strike. An auto-resolver with its own copy of the
maths drifts from the played game, and the drift is invisible until the
numbers stop meaning anything.

That equivalence is asserted by test, and it caught a real gap: momentum and
exposure fire on plain Strikes too, so the old auto-resolver was *not* the
fight players had.

### The contract that was passing on luck

`every build has a counter` measured 40 runs per pairing. At that sample size
it passed or failed on seed choice — and at 200 runs it revealed that
**twoHandMelee + heavyArmor beat everything**, worst matchup 0.595. That was a
pre-existing flaw the noise had been hiding, not something the turn system
introduced.

Fixed by lowering `twoHandBudgetMultiplier` from 1.7 to 1.5. Two-handers were
paid 1.7 slots' worth of budget for occupying two slots; at that rate the
best-armoured two-hander had no answer.


## Tuning checklist

Changing any constant below should be followed by `flutter test`:

| Constant | Where | Guards |
| --- | --- | --- |
| `1.45` exponent | `ItemCatalog.budgetForTier` | tier pacing |
| `twoHandBudgetMultiplier` | `ItemCatalog` | 1H+shield vs 2H |
| `BuffSet.focusPerStack` | `battle_action.dart` | what a Focus turn buys |
| `momentumBonus` / `guardReduction` / `exposedPenalty` | `CombatEngine` | how much a buff swings an exchange |
| `BattleAction.power` / `rollModifier` | `battle_action.dart` | Heavy's risk-to-reward |
| `mitigationScale` / `mitigationExponent` | `CombatEngine` | armor relevance |
| `maxMitigation` | `CombatEngine` | tank ceiling |
| `critHalfPoint` / `maxCritChance` | `CombatEngine` | crit stacking |
| `_spread` fractions | `ItemCatalog` | build diversity |
| `TravelOutcome.forRoll` bands | `travel_table.dart` | travel pacing |
| `travelModifier` | `WorldContent` | zone risk/reward |
| `maxRolls` / `secondsPerRoll` | `Player` | session length |
| `speedModifierFor` | `CombatEngine` | accuracy vs speed |
| `critFacesFor` | `CombatEngine` | crit band width |
| `CombatPalette` | `app_theme.dart` | who-dealt-it legibility |
| `gradeForRoll` bands | `CatchRoller` | how often a rare catch lands |
| `maxSkillBonus` | `CatchRoller` | what levelling a gathering skill buys |
| `catalystGradeFor` | `Recipe` | how hard high-tier crafts are to supply |
