# Project Plan: 3D-Printed OGRE on Heroscape Terrain

> **Goal:** Design and 3D print a durable, tabletop-ready set of *OGRE* game components in **PLA (FDM)** scaled for a **Heroscape hex grid**, featuring a chunky **MechWarrior-inspired OGRE**, silhouette-driven baseless armor units, chunky spider-bot **infantry bots**, and **plain stackable colored status disks** that put game state right on the board.

Reference rules: [OGRE 6th Edition rules.pdf](OGRE%206th%20Edition%20rules.pdf)

---

## 1. Core Design Pillars

1. **Heroscape-First Scale (with Ridge Clearance):** Every miniature fits cleanly inside a standard Heroscape hex (**1.75" / 44.45 mm** flat-to-flat) while leaving a generous perimeter gap so future **ridge tokens** can sit neatly along shared hex edges without bumping pieces.
2. **Board-Visible Game State:** Use **plain stackable colored disks** placed under miniatures to eliminate memory errors for disabled/stuck states, **directional facing** for moved/fired tracking, and **individual infantry bots** for infantry squads. Static unit stats live on a clean side reference table so miniatures stay bold and uncluttered.
3. **Chunky, Durable PLA FDM Engineering:** No fragile micro-antennas or pencil-thin barrels. Every piece sits flat on `z = 0` with bold silhouettes, thick walls/barrels (≥ 2.0–2.4 mm), reinforced joints, and stable low-center-of-gravity footprints (no explicit unit bases).
4. **The OGRE Is a Heavy Mech:** Instead of a 2-hex tracked supertank, a **single unified OGRE miniature** (`ogre.stl`) serves as a **massive, single-hex, MechWarrior-style walking war machine** — blocky armored plates, heavy striding legs, unmistakable weapon pods, and built to survive rough handling in PLA. Occupying a single hex also matches the official rule that an OGRE only ever occupies one hex (`3.04`).

---

## 2. Dimensional Standard & Final Model Footprints

All designs target a standard **0.4 mm FDM nozzle** (`0.20 mm` standard layer height; `0.12–0.16 mm` optional for the OGRE):

| Element | Dimensions (`W × D × H`) | Notes |
| :--- | :---: | :--- |
| **Heroscape Hex Pitch** | **44.45 mm** (1.75") flat-to-flat | Point-to-point: 51.3 mm (2.02") |
| **Rubble Ridge** | `20.6 × 8.6 × 7.5 mm` | Custom textured triangular-prism ridge ([rubble.scad](rubble.scad), `side = 5.86 mm`, `channel_depth = 1.6 mm`) |
| **Disabled Disk** | `Ø32.1 × 2.4 mm` | Custom two-color black/yellow hazard-striped stackable disk ([disk.scad](disk.scad)) |
| **CRT Die** | `16.0 × 16.0 × 16.0 mm` | Single-piece d6 encoding the OGRE CRT via dot rows, `½` semicircle, and `X` ([crt_die.scad](cad/crt_die.scad)); `0.64 mm` 45° edge chamfers + deeper hexagonal corner chamfers, rounded concave pips (`1.42 mm` deep; `1.24 mm` on `3 & 4`, `1.25 mm` on `X`), sum-to-7 layout (`1`-dot on top, `1 & 2` on bed, detailed faces on sides), **3 walls, 96% infill** (~4.6 g PLA) |
| **Infantry Bot** | `12.7 × 11.7 × 11.0 mm` | Single-piece support-free spider-bot drone with twin shoulder guns & front visor; 3 fit neatly on one hex |
| **Heavy Tank** | `19.3 × 32.7 × 15.6 mm` | Flat-deck hull, seated breech block, lowered turret |
| **Missile Tank** | `21.0 × 27.0 × 14.7 mm` | Lowered treads + snug low armored 3-missile turret |
| **GEV** | `22.4 × 31.2 × 11.7 mm` | Twin-gun StuG-style casemate, compact rear rudders, all 4 sponsons flat on `z = 0` |
| **Howitzer** | `31.0 × 35.4 × 23.2 mm` | `Ø31 mm` clean circular pad, lowered turret, 21° siege barrel |
| **Command Post** | `33.1 × 30.3 × 22.9 mm` | Hexagonal bunker with roof-seated gimbal radar dish |
| **OGRE Mech** | `45.0 × 37.1 × 48.6 mm` | Ground walking-stride foot stance: **`29.6 × 26.6 mm`** (generous ridge clearance) |

*Result:* Every unit's ground footprint sits well inside the **44.45 mm** Heroscape hex, leaving ample room for a **6–8 mm** ridge token along shared seams.

---

## 3. On-Board Game State System

### A. Stackable Disabled Disks ([disk.scad](disk.scad))

Two-color black/yellow hazard-striped disks (`Ø32.1 × 2.4 mm`) placed directly under baseless miniatures to track combat-disabled turns:

| State | Rules Ref | Stacking Mechanic |
| :--- | :---: | :--- |
| **Combat-Disabled (Enemy Turn)** | `4.02`, `7.11` | Stack **2 disks** under the unit. At the start of every friendly Recovery phase, **remove 1 disk** from each combat-disabled unit (`2 → 1 → recovered`). |
| **Combat-Disabled (Own Ram)** | `6.07.1`, `11.04.3` | Place **1 disk** under the unit — automatically removed on your next Recovery phase (`1 → recovered`). |

> **Why stacking 2 disks works so well:** You never have to remember *when* a unit was disabled — stack height literally equals turns remaining until recovery.

### B. Other On-Board State
- **Moved / Fired Tracking (`5.07.1`, `7.13.3`):** Every miniature has an unmistakable **front direction** (gun barrels, hover prow, bunker door, mech stride/cannons). Rotate units 180° (or 60°) as they act.
- **Infantry Squads (`3.02`, `5.02.3`):** Individual chunky spider-bot **infantry bots** (`12.7 × 11.7 × 11.0 mm`, 1 bot = 1 squad; up to 3 fit comfortably on a single Heroscape hex with room for ridges). Single-piece support-free PLA prints with twin forward shoulder guns and a recessed front visor for unambiguous moved/fired facing. Infantry never need status disks (`5.08.1`, `7.11`) — taking a `D` hit simply removes a bot.
- **Command Post (`3.05`):** Binary alive/destroyed in the classic orange-map scenarios (`D0`, no health tracking needed).
- **Static Unit Stats & CRT Die:** Static unit stats live on a **clean side reference card** (`ogre_reference_card.pdf`), while combat rolls can be resolved directly with the custom **CRT Die** ([crt_die.stl](stl/crt_die.stl)) — each face encodes the `D` odds as rows of rounded pips (`3 & 4` angled 45°, `2 & 3`, `1 & 2`, `1`, `½` semicircle) plus a rounded-trough `X` on roll 6 (better odds = `X`, worse = `NE`). Print single-piece at `16 mm` with **3 walls and 96% infill** (~4.6 g PLA), sum-to-7 opposite faces (`1`-dot on top `+Z`, `1 & 2` on bed `-Z`, detailed faces on vertical sides), and paint the recesses black.
- **OGRE Damage & Treads (`3.04.1`):** Tracked off-board on a record sheet or a future **3D-printed OGRE pegboard/slider dashboard** (especially useful for 45–60 tread units).

---

## 4. The Chunky MechWarrior OGRE Concept

- **Visual Identity:** One unified super-assault *BattleTech/MechWarrior*-inspired walking war machine ([ogre.stl](stl/ogre.stl)) used for both Mark III and Mark V scenarios — featuring a jutting armored cockpit prow, reverse-joint heavy legs in a balanced walking stride, twin colossal horizontal Main Battery arm cannons, 6 Secondary Batteries (4 fused-muzzle chest guns + 2 dorsal roof guns), and twin cantilevered 3-missile shoulder racks.
- **FDM Printability Strategy:**
  - Single-piece PLA print with tree supports (~**48.6 mm** tall, `45.0 × 37.1 mm` overall, `29.6 × 26.6 mm` walking foot stance, center of mass dead-centered over the feet).
  - Reinforced **`20.4 mm` wide armored waist**, fused chest-cannon muzzle brakes (no sliver gaps), and rear Main Battery breeches widened slightly (`1.4 mm`) to touch and brace against the torso flanks.
