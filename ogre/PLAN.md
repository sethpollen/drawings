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
| **Rubble Ridge** | `24.6 × 5.2 × 5.0 mm` | Clean geometric prism + rectangular channel keel (`5.2 mm` in `5.8 mm` trough) + 120° mitred ends |
| **Status Disks (later)** | **Plain colored disks** | Simple flat disks placed under minis for disabled/stuck states |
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

### A. Plain Stackable Colored Status Disks (To Be Modeled Later)

Simple flat colored PLA disks placed directly under baseless miniatures:

| State | Rules Ref | Disk Color & Stacking Mechanic |
| :--- | :---: | :--- |
| **Combat-Disabled (Enemy Turn)** | `4.02`, `7.11` | Stack **2 Yellow disks** under the unit. At the start of every friendly Recovery phase, **remove 1 Yellow disk** from each combat-disabled unit (`2 → 1 → recovered`). |
| **Combat-Disabled (Own Ram)** | `6.07.1`, `11.04.3` | Place **1 Yellow disk** under the unit — automatically removed on your next Recovery phase (`1 → recovered`). |
| **Terrain-Disabled** *(G.E.V.)* | `5.08.2`, `5.08.4` | **1 Green disk** — do not auto-remove; roll each Recovery phase to clear. |
| **Stuck in Swamp** *(G.E.V.)* | `5.08.3` | **1 Brown disk** — permanent; unit can still fire normally, cannot move. |
| **Optional / Future States** | `3.05.2`, `12.07` | **Red** (Damaged Laser), **Blue/Gray** (`D1–D3` Hardened CP), or **White** (Special/Target). |

> **Why stacking 2 Yellow disks works so well:** You never have to remember *when* a unit was disabled — stack height literally equals turns remaining until recovery, and every disk is a quick, plain flat print.

### B. Other On-Board State
- **Moved / Fired Tracking (`5.07.1`, `7.13.3`):** Every miniature has an unmistakable **front direction** (gun barrels, hover prow, bunker door, mech stride/cannons). Rotate units 180° (or 60°) as they act.
- **Infantry Squads (`3.02`, `5.02.3`):** Individual chunky spider-bot **infantry bots** (`12.7 × 11.7 × 11.0 mm`, 1 bot = 1 squad; up to 3 fit comfortably on a single Heroscape hex with room for ridges). Single-piece support-free PLA prints with twin forward shoulder guns and a recessed front visor for unambiguous moved/fired facing. Infantry never need status disks (`5.08.1`, `7.11`) — taking a `D` hit simply removes a bot.
- **Command Post (`3.05`):** Binary alive/destroyed in the classic orange-map scenarios (`D0`, no health tracking needed).
- **Static Unit Stats:** Kept off the miniatures on a **clean side reference table** (Unit Stats, CRT, Terrain Effects). Miniatures rely on unmistakable silhouettes instead of tiny embossed text.
- **OGRE Damage & Treads (`3.04.1`):** Tracked off-board on a record sheet or a future **3D-printed OGRE pegboard/slider dashboard** (especially useful for 45–60 tread units).

---

## 4. The Chunky MechWarrior OGRE Concept

- **Visual Identity:** One unified super-assault *BattleTech/MechWarrior*-inspired walking war machine ([ogre.stl](stl/ogre.stl)) used for both Mark III and Mark V scenarios — featuring a jutting armored cockpit prow, reverse-joint heavy legs in a balanced walking stride, twin colossal horizontal Main Battery arm cannons, 6 Secondary Batteries (4 fused-muzzle chest guns + 2 dorsal roof guns), and twin cantilevered 3-missile shoulder racks.
- **FDM Printability Strategy:**
  - Single-piece PLA print with tree supports (~**48.6 mm** tall, `45.0 × 37.1 mm` overall, `29.6 × 26.6 mm` walking foot stance, center of mass dead-centered over the feet).
  - Reinforced **`20.4 mm` wide armored waist**, fused chest-cannon muzzle brakes (no sliver gaps), and rear Main Battery breeches widened slightly (`1.4 mm`) to touch and brace against the torso flanks.

---

## 5. Phased Build Roadmap

### Phase 1 — Core Original-Game Unit CAD & Calibration
- [x] **All Original-Game Unit Models & Watertight STLs (`stl/`):**
  - **OGRE** — [ogre.stl](stl/ogre.stl) (×1)
  - **Command Post** (`D0`) — [command_post.stl](stl/command_post.stl) (×1; hexagonal bunker with roof-seated radar dish)
  - **Heavy Tank** (`4/2 D3 M3`) — [heavy_tank.stl](stl/heavy_tank.stl) (recommended ×6; flat-deck hull, seated breech block, lowered turret)
  - **Missile Tank** (`3/4 D2 M2`) — [missile_tank.stl](stl/missile_tank.stl) (recommended ×5; lowered treads + low armored 3-missile turret)
  - **GEV** (`2/2 D2 M4-3`) — [gev.stl](stl/gev.stl) (recommended ×6; twin-gun StuG-style casemate, compact rear rudders, bed-seated sponsons)
  - **Howitzer** (`6/8 D1 M0`) — [howitzer.stl](stl/howitzer.stl) (recommended ×3; `Ø31 mm` clean circular pad, lowered turret, 21° siege barrel)
  - **Infantry Squads** (`1/1` per squad) — [infantry_bot.stl](stl/infantry_bot.stl) (×20 for *Mark III Attack*, ×30 for *Mark V Attack*)
- [ ] **Test-Print & Fit Check:** Print 3× infantry bots + sample armor/OGRE pieces to verify PLA tolerances and scale on real Heroscape tiles.

### Phase 2 — Playable Table Aids (Original Game Ready)
- [ ] **Plain Colored Status Disks:** Simple flat stackable disks (~12–16 Yellow for combat-disabled).
- [x] **Rubble Ridge Tokens:** [rubble_ridge.stl](stl/rubble_ridge.stl) (`24.6 × 5.2 × 5.0 mm`, support-free PLA) — clean hipped prism with rectangular keel sized for the `5.8 mm` Heroscape inter-hex channel (`0.30 mm` clearance/side); chains cleanly around 120° corners & 3-way Y-junctions.
- [ ] **Side Reference Card:** Clean printable 1-page Unit Stat Table + CRT for the *Mark III* / *Mark V Attack* starting scenarios.

### Phase 3 — Board Polish & Quality-of-Life
- [ ] **Crater / Map Aids:** Optional Heroscape-compatible crater caps/overlays (or use Heroscape lava/water/elevated tiles directly) + boundary markers for the North / Central / South setup lines (`1.05`).
- [ ] **OGRE Damage Dashboard:** 3D-printed pegboard or slider tray to replace dry-erase OGRE record sheets.

### Phase 4 — Expansion (*Mark V Attack* Forces & *G.E.V.*)
- [ ] **Larger Defender Force:** Print extra infantry bots (up to 30 squads) & armor (up to 20 units) for *Mark V Attack*.
- [ ] **Additional Armor Units:** Light Tank, Light GEV, Superheavy Tank, Mobile Howitzer, GEV-PC (capable of carrying 3 infantry bots), Missile Crawler (with removable Cruise Missile), Truck/Hovertruck.
- [ ] **G.E.V. Disks & Structures:** Green Terrain-Disabled disks, Brown Stuck disks, Buildings (Admin, Strongpoint, Reactor, Laser, Laser Tower), Train, and Damaged/Rubble/Bridge-Out markers.

---

## 6. Tooling & Working Conventions
- **CAD Pipeline (OpenSCAD + `trimesh`, with Blender available if needed):**
  - **OpenSCAD (`cad/*.scad`):** All parametric models — shared constants ([dimensions.scad](cad/dimensions.scad)), baseless armor units, Command Post, unified OGRE mech, infantry bots, and future plain status disks / ridge tokens / dashboard.
  - **Validation (`trimesh`):** Automated check on every exported STL (`stl/*.stl`) confirming single-shell (`shells=1`), watertight manifold geometry, bed contact (`z = 0`), and exact millimeter dimensions.
  - **Previews (`renders/*.png`):** Multi-angle OpenSCAD inspection renders ([armor_closeups.png](renders/armor_closeups.png), [infantry_bot_preview.png](renders/infantry_bot_preview.png), [command_post_views.png](renders/command_post_views.png), [ogre_views.png](renders/ogre_views.png), [full_lineup.png](renders/full_lineup.png)).
- **Baseless Units:** All armor units, the Command Post, and the OGRE print and stand directly on `z = 0` with no explicit base (paired later with simple plain colored status disks).
- **Supports Policy:** Shallow overhangs and tree supports are fine where they improve silhouettes (e.g., OGRE arms/pelvis, Howitzer barrel), while practical printability tweaks keep supports minimal (seated Heavy Tank breech, roof-seated Command Post radar dish, bed-seated GEV sponsons).
- **Faction Colors:** Single contrasting PLA color per side (e.g., Combine Red vs. Paneurope Blue) with Yellow / Green / Brown status disks.
