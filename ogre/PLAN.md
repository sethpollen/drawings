# Project Plan: 3D-Printed OGRE on Heroscape Terrain

> **Goal:** Design and 3D print a durable, tabletop-ready set of *OGRE* game components in **PLA (FDM)** scaled for a **Heroscape hex grid**, featuring a chunky **MechWarrior-inspired OGRE**, silhouette-driven armor units, and **stackable color-coded base rings** that put game state right on the board.

Reference rules: [OGRE 6th Edition rules.pdf](OGRE%206th%20Edition%20rules.pdf)

---

## 1. Core Design Pillars

1. **Heroscape-First Scale (with Ridge Clearance):** Every miniature and status ring fits cleanly inside a standard Heroscape hex (**1.75" / 44.45 mm** flat-to-flat) while leaving a generous perimeter gap so future **ridge tokens** can sit neatly along shared hex edges without bumping pieces.
2. **Board-Visible Game State:** Use **stackable colored rings** under miniature bases to eliminate memory errors for disabled/stuck states, and **directional facing** for moved/fired tracking. Static unit stats live on a clean side reference table so miniatures stay bold and uncluttered.
3. **Chunky, Durable PLA FDM Engineering:** No fragile micro-antennas or pencil-thin barrels. Every piece is sculpted with bold silhouettes, thick walls/barrels (≥ 2.0–2.4 mm), and stable low-center-of-gravity bases.
4. **The OGRE Is a Heavy Mech:** Instead of a 2-hex tracked supertank, the OGRE is a **massive, single-hex, MechWarrior-style walking war machine** — blocky armored plates, heavy planted legs, unmistakable weapon pods, and built to survive rough handling in PLA. Occupying a single hex also matches the official rule that an OGRE only ever occupies one hex (`3.04`).

---

## 2. Dimensional Standard & Clearance Budget

All designs target a standard **0.4 mm FDM nozzle** (`0.20 mm` standard layer height; `0.12–0.16 mm` optional for the OGRE):

| Element | Dimension (Flat-to-Flat) | Notes |
| :--- | :---: | :--- |
| **Heroscape Hex Pitch** | **44.45 mm** (1.75") | Point-to-point: 51.3 mm (2.02") |
| **Ridge Token Allowance (later)** | **~6–8 mm** across seam | ~3–4 mm intrusion into each adjacent hex |
| **Standard Unit Base** | **30 mm** hex (or Ø30 mm) | Clear front chevron/notch for facing |
| **Stackable Status Ring (OD)** | **35 mm** | Leaves **4.7 mm per side** (**9.45 mm** across seam) for ridges |
| **OGRE Mech Base** | **36 mm** hex | Commanding footprint; still leaves **8.45 mm** seam clearance |
| **Infantry Squad Token** | **11.6 mm** cube | True `11.6 × 11.6 × 11.6 mm` cube; 3 fit neatly inside **34.4 mm** (2 mm gaps) |
| **Ring Stack Height** | **2.5–3.0 mm** per ring | Interlocking male/female lip (`0.25–0.30 mm` radial tolerance) |

*Result:* Even when two adjacent hexes both hold ringed miniatures, a **6–8 mm** ridge token drops cleanly between them with zero collision.

---

## 3. On-Board Game State System

### A. Stackable Colored Status Rings (One Shared CAD Geometry)

Using a single ring profile printed in distinct PLA colors:

| State | Rules Ref | Ring Color & Stacking Mechanic |
| :--- | :---: | :--- |
| **Combat-Disabled (Enemy Turn)** | `4.02`, `7.11` | Stack **2 Yellow rings** under the unit. At the start of every friendly Recovery phase, **remove 1 Yellow ring** from each combat-disabled unit (`2 → 1 → recovered`). |
| **Combat-Disabled (Own Ram)** | `6.07.1`, `11.04.3` | Place **1 Yellow ring** under the unit — automatically removed on your next Recovery phase (`1 → recovered`). |
| **Terrain-Disabled** *(G.E.V.)* | `5.08.2`, `5.08.4` | **1 Green ring** — do not auto-remove; roll each Recovery phase to clear. |
| **Stuck in Swamp** *(G.E.V.)* | `5.08.3` | **1 Brown ring** — permanent; unit can still fire normally, cannot move. |
| **Optional / Future States** | `3.05.2`, `12.07` | **Red** (Damaged Laser), **Blue/Gray** (`D1–D3` Hardened CP), or **White** (Special/Target). |

> **Why stacking 2 Yellow rings works so well:** You never have to remember *when* a unit was disabled. Stack height literally equals turns remaining until recovery, and every ring uses the exact same nestable male/female geometry.

### B. Other On-Board State
- **Moved / Fired Tracking (`5.07.1`, `7.13.3`):** Every miniature and base has a bold **front direction** (gun barrel, nose, and base chevron). Rotate units 180° (or 60°) as they act.
- **Infantry Squads (`3.02`, `5.02.3`):** Individual **`11.6 mm` true cubes** (1 cube = 1 squad; up to 3 fit comfortably on a single Heroscape hex with room for ridges). Textured with chunky sci-fi greebling and fitted with a **contrasting-color PLA facing feature glued onto the top** for moved/fired tracking. Infantry never need status rings (`5.08.1`, `7.11`) — taking a `D` hit simply removes a cube.
- **Command Post (`3.05`):** Binary alive/destroyed in the classic orange-map scenarios (`D0`, no health tracking needed).
- **Static Unit Stats:** Kept off the miniatures on a **clean side reference table** (Unit Stats, CRT, Terrain Effects). Miniatures rely on unmistakable silhouettes instead of tiny embossed text.
- **OGRE Damage & Treads (`3.04.1`):** Tracked off-board on a record sheet or a future **3D-printed OGRE pegboard/slider dashboard** (especially useful for 45–60 tread units).

---

## 4. The Chunky MechWarrior OGRE Concept

- **Visual Identity:** Heavy, utilitarian walking tank — think classic *BattleTech/MechWarrior* assault mech (broad armored chest, heavy reverse-joint or pillar legs, massive shoulder/arm gun pods, chunky missile rack box) adapted to unmistakable *OGRE* silhouettes.
- **Mark III vs. Mark V Distinction:**
  - **Mark III:** Single prominent central/arm Main Battery cannon, 4 Secondary Battery turrets/pods, twin shoulder/dorsal Missile launchers, heavy quad-toed or armored slab feet on a **36 mm** hex base.
  - **Mark V (Phase 2):** Wider, bulkier assault chassis with **twin Main Battery cannons**, heavier armor plating, and larger missile racks.
- **FDM Printability Strategy:**
  - Target height: ~**55–70 mm** (towering over ~15–22 mm armor units so the OGRE dominates the table visually).

---

## 5. Phased Build Roadmap

### Phase 1 — Core Foundation & Calibration
- [ ] **Standard Base, Ring & Infantry Calibration Print:** CAD and test-print 1× `30 mm` base + 3× `35 mm` interlocking status rings + 1× `36 mm` OGRE base + 3× `11.6 mm` infantry cubes (with glued contrasting top facing inserts) to dial in PLA fit/tolerances on a real Heroscape hex.
- [ ] **Side Reference Card:** Clean printable 1-page Unit Stat Table + CRT for the Mark III / Mark V starting scenarios.

### Phase 2 — Classic *Mark III Attack* Playable Set (Orange Map)
Build everything needed to play a full classic game on a 15 × 22 Heroscape board:
- [ ] **1× OGRE Mark III** (chunky MechWarrior-style centerpiece).
- [ ] **1× Command Post** (distinctive radar/bunker structure, `D0`).
- [ ] **4 Core Defender Armor Silhouettes** (recommended starter print counts for flexible 12-unit setups):
  - **Heavy Tank** (`4/2 D3 M3`) — ×6 (low, wide, heavy single main turret)
  - **Missile Tank** (`3/4 D2 M2`) — ×5 (tracked hull with angled box missile launcher)
  - **GEV** (`2/2 D2 M4-3`) — ×6 (sleek rounded hover-skirt + light turret)
  - **Howitzer** (`6/8 D1 M0`) — ×3 (anchored outrigger platform + massive elevated artillery barrel)
- [ ] **Infantry Squads** (`1/1` per squad, 20 squads total): **20× `11.6 mm` true cubes** with sci-fi greebling and glued contrasting-color PLA top facing features.
- [ ] **Status Rings:** ~12–16 **Yellow** combat-disabled rings.

### Phase 3 — Terrain Tokens & Board Polish
- [ ] **Ridge Tokens:** Inter-hex ridge barriers sized to fit cleanly inside the **8–9 mm** seam channel between ringed Heroscape hexes.
- [ ] **Crater / Map Aids:** Optional Heroscape-compatible crater caps or overlays (or use Heroscape lava/water/elevated tiles directly) + boundary markers for the North / Central / South setup lines (`1.05`).
- [ ] **OGRE Damage Dashboard:** 3D-printed pegboard or dial tray to replace dry-erase OGRE record sheets.

### Phase 4 — Expansion (*Mark V Attack* & *G.E.V.*)
- [ ] **OGRE Mark V** (heavier twin-cannon assault mech) + extra infantry (up to 30 squads) & armor (up to 20 units).
- [ ] **Additional Armor Units:** Light Tank, Light GEV, Superheavy Tank, Mobile Howitzer, GEV-PC (capable of carrying 3 infantry cubes), Missile Crawler (with removable Cruise Missile), Truck/Hovertruck.
- [ ] **G.E.V. Rings & Structures:** Green Terrain-Disabled rings, Brown Stuck rings, Buildings (Admin, Strongpoint, Reactor, Laser, Laser Tower), Train, and Damaged/Rubble/Bridge-Out markers.

---

## 6. Open Decisions to Finalize Before Modeling
1. **CAD Tooling:** OpenSCAD (parametric & easy to tweak tolerances), CadQuery/Python, or Blender?
2. **Base Shape:** **Hexagonal** (`30 mm` flat-to-flat — locks naturally to 60° facing) vs. **Circular** (`Ø30 mm` — omnidirectional drop-in)?
3. **OGRE Assembly:** Single-piece print vs. modular peg-and-glue sub-assemblies (easier to print cleanly in PLA and optionally multi-color)?
4. **Faction Colors:** Single filament color per side (e.g., Combine Red vs. Paneurope Blue) with contrasting status rings (Yellow / Green / Brown).
