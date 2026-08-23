# MMO

A text-based, image-enhanced MMORPG client for Android and iOS, built in Flutter.

Guilds, dungeons, side activities (fishing / farming / hunting), ranked PvP, and
global leaderboards.

## Running it

The game is playable right now with no backend — tap **Play offline** on the
login screen. A local character is created in Isar, and dungeons, gathering,
inventory, equipment, and levelling all work on-device.

```bash
flutter run
```

With a Supabase project provisioned:

```bash
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=your-key
```

Optional, for ranked PvP against your own combat server:

```bash
flutter run --dart-define=COMBAT_SERVER_URL=https://combat.example.com
```

## Architecture

Feature-first, three layers per feature. `domain/` is pure Dart with no Flutter
or package imports, which is what keeps game rules testable and the storage and
backend choices swappable.

```
lib/
  core/
    audio/         AudioService — pooled players, degrades to silence
    auth/          GuestSession — local-only play
    background/    workmanager registration
    config/        Env (dart-define)
    data/          GameContent — items, enemies, dungeons, drop tables
    di/            get_it service locator
    domain/        Player, Item, CombatEngine, LootRoller
    local/         Isar schemas + IsarService (cache & offline queue)
    network/       Dio client
    providers/     Riverpod graph
    realtime/      SocketService (authoritative PvP)
    router/        go_router config, auth gate, shell
    theme/
  features/
    activities/ auth/ combat_pvp/ dungeon/ guild/ home/ inventory/
    leaderboard/ settings/
supabase/schema.sql
```

### The step loop

The heartbeat of the game, and the genre's defining mechanic: **steps** are a
resource that regenerates on wall-clock time (1 per 15s, cap 120), and each one
rolls an encounter in whichever zone you are walking.

Four zones gate by level and carry their own encounter mix, enemy pool and loot
tier, so the swamp really does feel different from the trade road. Encounters
come in eight kinds — ambush, treasure, find, resource, traveller, hazard,
shrine, scenery.

Two rules are enforced by tests, both aimed squarely at what players complain
about in this genre:

1. **No hollow rewards.** An encounter's message and its payload are produced
   together, and the reward line is *generated from the payload*. Text can
   therefore never promise loot it does not hand over — and scenery, which
   genuinely gives nothing, is labelled as scenery rather than dressed up as a
   near-miss. `encounter_test.dart` asserts this across every zone.
2. **No dead ends.** Resource nodes are drawn only from the set the player can
   actually harvest, so you never repeatedly meet a node you are too low-level
   to use.

Fights and resource nodes block the next step until resolved, so walking is a
sequence of small decisions (fight or flee, harvest or move on) rather than a
mindless tap-through. Hazards cost *steps* rather than HP — deliberately, since
there is no persistent current-HP yet and an HP number you never feel would be
exactly the kind of hollow feedback rule 1 exists to prevent.

### Items and loot

Equipment is **generated**, not hand-written. `ItemCatalog` builds 1,020 items
from base types × 10 tiers:

| Category | Bases × tiers | Items |
| --- | --- | --- |
| One-handed melee | 20 × 10 | 200 |
| Two-handed melee | 20 × 10 | 200 |
| Ranged | 12 × 10 | 120 |
| Arcane (wizard) | 12 × 10 | 120 |
| Linen armor | 10 × 10 | 100 |
| Leather armor | 10 × 10 | 100 |
| Heavy armor | 10 × 10 | 100 |
| Shields | 8 × 10 | 80 |

Writing these as literals would be unmaintainable and impossible to keep
balanced. Deriving them from one stat formula means the entire curve retunes in
a single place, and `item_catalog_test.dart` asserts properties across *every*
item — unique ids and names, monotonic stats per tier, and genuinely distinct
archetype profiles (two-handers trade speed for damage; heavy armor out-tanks
linen but slows you; ranged is the speed archetype).

Ids are deterministic (`<archetype>_<base>_t<tier>`), so saved inventories keep
resolving across builds as long as base lists only grow.

**Loot is rolled, not tabled.** `LootGenerator` picks an archetype by weight,
then a tier that lands *near* the dungeon's tier with a real chance of a
downgrade and a smaller chance of an upgrade. Bosses skew upward and always pay
out 2–4 items; trash usually drops nothing, which is what makes a drop feel like
one. Hand-authored uniques (Emberfang, potions) layer on top via
`Dungeon.guaranteedLoot`.

Two-handed weapons occupy both hands: equipping one puts away your sword *and*
shield, and equipping either hand puts the two-hander away. That rule lives on
`Item.displaces` and is applied in a single Isar transaction, so a crash
mid-swap cannot leave two weapons equipped.

### Where state lives

| Concern | Owner | Why |
| --- | --- | --- |
| Player, inventory, gathering timers | **Isar**, synced to Supabase | Instant launch; playable offline |
| Guilds, leaderboards, accounts | **Supabase** | Inherently shared; relational queries |
| PvP turn resolution | **Socket.io combat server** | Supabase broadcasts row changes but cannot *validate* a move |

Isar is the cache and offline buffer, never the source of truth. Writes go local
first (optimistic), then to the server; a failed sync is queued in
`PendingAction` and replayed on reconnect rather than lost.

### Anti-cheat posture

PvE is resolved client-side on purpose — the stakes are low and the server
revalidates rewards. Anything *contested* is not:

- `pvp_rating` and `gems` are rejected outright by a Postgres trigger if a
  client tries to write them.
- `power` is recomputed server-side from base stats on every update, so it
  cannot be set directly.
- PvP results are written by the combat server using the service-role key.
  There is deliberately no client-facing insert policy on `pvp_matches`.
- Guild join/leave/create go through `SECURITY DEFINER` functions so membership
  and member counts cannot half-apply.

## Backend setup

1. Create a Supabase project.
2. Run `supabase/schema.sql` in the SQL editor. It creates the tables, RLS
   policies, the progression-guard trigger, the guild RPCs, and a trigger that
   auto-creates a `players` row on signup.
3. Pass the URL and publishable key via `--dart-define` as above.

Ranked PvP additionally needs a Socket.io server implementing `match:queue`,
`match:cancel`, `battle:action` inbound and `match:found`, `battle:event`,
`match:result` outbound. It should verify the Supabase JWT sent in `auth.token`,
run the same rules as `CombatEngine`, and write results back with the
service-role key. That server is not included here.

## Tests

```bash
flutter test
```

111 tests. The game-logic tests (combat, levelling, energy and step regen,
content integrity, item catalog, loot generation, encounters) run anywhere.

`step_accounting_test.dart` pins down that a walk of N steps costs exactly N —
including that a lagging UI snapshot cannot be replayed to drain the bar, and
that travelling never touches energy. The integration suite in
`test/game_loop_integration_test.dart` exercises a **real Isar database** —
dungeon loot actually landing in the inventory, equipment swapping correctly
within a slot, gathering timers gating claims, sign-out clearing local state,
and a full fight → loot → equip → level-up loop.

`test/balance_test.dart` is the difficulty guard rail. Combat has variance, so
each case simulates 50–200 seeded runs and asserts on the *win rate*: a fresh
level-1 character must clear the starter dungeon >75% of the time, the hardest
dungeon must stay unwinnable at level 1, and each dungeon must be harder than
the last. These caught a real defect — the original tuning made the starter
dungeon a 0% win rate, i.e. every new player would lose their first fight.

Those need the native Isar binary in the project root:

```bash
curl -o libisar.dll https://binaries.isar-community.dev/3.3.2/isar_windows_x64.dll
```

(`isar_linux_x64.so` / `isar_macos.dylib` for other hosts, saved as
`libisar.so` / `libisar.dylib`.)

## Roadmap

Positioned against SimpleMMO, the reference point for this genre. What it has
that we do not, roughly in build order:

| Feature | Status |
| --- | --- |
| Step travel with encounters | **Done** — and with the no-hollow-rewards rule its players ask for |
| Dungeons with real risk | **Done** — their most-requested missing feature |
| Procedural loot & deep item pool | **Done** — 1,020 items, rolled not tabled |
| Player market / auction house | Not started |
| Quests & daily objectives | Not started |
| Jobs (guard, thief, chef, blacksmith) | Not started — gathering exists, jobs do not |
| World bosses (co-op) | Not started |
| Global & guild chat | Not started |
| Guild battles | Guild CRUD exists; battles do not |
| Character customisation | Not started |
| Persistent current-HP + healing | Not started — would make hazards and potions bite |

Two of their reviewers' complaints are worth keeping in the design brief:
combat that is "too easy, no risk", and nothing that genuinely rewards grouping
up. Dungeons and the flee/fight decision address the first; the second needs
world bosses and parties.

## Known constraints

- **No web build.** Isar 3.x emits 64-bit schema hashes that JavaScript cannot
  represent exactly, so `flutter build web` fails. Android and iOS are the
  supported targets. Swapping Isar for Hive or Drift would restore web.
- **`isar_community`, not `isar`.** The official package has been unmaintained
  since 2023 and pins an `analyzer` version that no longer resolves alongside
  current `supabase_flutter`. The community fork is API-identical.
- **No `riverpod_generator`.** Its `analyzer` constraint collides with Isar's
  generator. Providers are written by hand — same capability, no `@riverpod`
  shorthand.
- **No art or audio.** `assets/audio/README.md` lists the filenames the game
  looks for. Missing files are handled gracefully, not fatally.
- **Game balance is roughed in, not polished.** `balance_test.dart` enforces
  that the curve is *sane* (starter beatable, endgame gated, monotonic
  difficulty). It does not claim the pacing is *good* — mid-game tuning, drop
  rates, and the gold economy still want real playtesting.
- **Ranked PvP is unverified end to end.** The client, protocol, and UI states
  are written, but with no combat server to talk to, only the offline path has
  actually been exercised on a device.
#   a a a s s s s  
 #   a a a s s s s  
 