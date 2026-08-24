# Audio assets

`AudioService` looks for these filenames. They are **not** shipped — drop your
own in here and they play automatically. Until then the game runs silently:
a missing file is caught and logged, never thrown.

| File | Played when |
| --- | --- |
| `hit.mp3` | a normal attack lands |
| `crit.mp3` | a critical hit lands |
| `victory.mp3` | a dungeon is cleared |
| `defeat.mp3` | the player is driven back |
| `level_up.mp3` | a level is gained |
| `loot.mp3` | gathering rewards are claimed |
| `ui_tap.mp3` | UI interaction |

Keep SFX short (under ~1s) — several can overlap during fast combat, and the
player pool is 4 deep.
