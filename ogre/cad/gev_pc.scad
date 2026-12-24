// Baseless GEV-PC — 3-Squad Hover Personnel Carrier (1/2 D2 M3-2, carries 3 Infantry, 1 AU)
// Compact LCAC-style armored hover-barge (~28.6 x 29.9 x 9.6 mm) engineered to PHYSICALLY CARRY
// ALL THREE 9.0 x 9.0 x 9.0 mm infantry_cube.stl tokens simultaneously in dedicated recessed
// square troop pockets (floor at z = 3.0 mm, 9.8 x 9.8 mm per pocket = 0.40 mm clearance/side)
// while fitting completely inside the 38.65 mm raised Heroscape hex plateau at any rotation!
//
// 3-Cube Troop Bay Layout (2 + 1 triangle deck, direct 1:1 mm):
//   - Front-Left bay  : (-5.40, +4.50) — 9.8 x 9.8 mm pocket (x: -10.30..-0.50, y: -0.40..+9.40)
//   - Front-Right bay : (+5.40, +4.50) — 9.8 x 9.8 mm pocket (x:  +0.50..+10.30, y: -0.40..+9.40)
//   - Rear-Center bay : ( 0.00, -6.30) — 9.8 x 9.8 mm pocket (x:  -4.90..+4.90,  y: -11.20..-1.40)
//   - Internal 1.0 mm T-divider (top z = 4.80 mm) retains cubes individually even when partially loaded.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"           : Unified one-piece model (default)
//   - "split_body"     : GOLD bottom chassis — full unbroken 1.4 mm flat bottom hull on z = 0,
//                        front fender + offset control cab + squat hex turret, rear outer fan decks
//                        with ducted lift-fans & merged tail fins, and wrap-around stern fender
//   - "split_sponsons" : GRAY top/side insert — lateral hover-skirt sponsons on z = 0 + uniform
//                        1.4 mm recessed troop bay floor (z = 1.6..3.0), flush perimeter fences,
//                        and internal T-divider; drops straight down onto the flat gold bottom!
//   - "assembled"      : Two-color assembled preview (gold chassis + gray troop bay & sponsons)
//   - "exploded"       : Two-color exploded assembly preview (gray lifted straight up off gold)
//   - "print_plate"    : Both split parts in print orientation on z = 0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_sponsons" | "assembled" | "exploded" | "print_plate"
CAB_STYLE = "turret"; // "turret" (offset cab + squat side defense turret) | "wide" (clean full-width cab)

// Direct 1:1 mm dimensions engineered for 3x 9.0 mm infantry_cube.stl tokens (9.8 x 9.8 mm pockets)
GEVPC_CUBE_SIZE    = 9.00;  // Reference infantry_cube.stl size (mm)
GEVPC_POCKET_W     = 9.80;  // 9.80 x 9.80 mm pocket -> 0.40 mm clearance per side
GEVPC_WALL_T       = 1.00;  // 1.00 mm uniform retaining fence & internal divider thickness

GEVPC_DECK_W       = 23.00; // Central hull width (|x| <= 11.50; inner front well = 20.60 mm!)
GEVPC_DECK_Z       = 4.60;  // Outer hull deck & cab/fan mounting height (z = 4.60 mm)
GEVPC_BAY_DROP     = 1.60;  // Recessed troop well drop so cubes ride 1.60 mm below outer deck rim
GEVPC_BAY_Z        = GEVPC_DECK_Z - GEVPC_BAY_DROP; // Sunken troop bay floor height (z = 3.00 mm)
GEVPC_FENCE_TOP_Z  = 5.95;  // Perimeter retaining fence top (2.95 mm above bay floor)
GEVPC_DIV_TOP_Z    = 4.80;  // Internal T-divider top (1.80 mm above bay floor -> crisp 3-pocket retention)

GEVPC_GOLD_BASE_H  = 1.40;  // 1.40 mm (7-layer) solid gold full-hull bottom plate on z = 0
GEVPC_FIT_CLEAR    = 0.20;  // 0.20 mm exact XY glue clearance between gold and gray pieces
GEVPC_Z_CLEAR      = 0.20;  // 0.20 mm exact Z clearance (leaves 1.40 mm / 7-layer solid gray bay floor!)
GEVPC_SPONSON_IN_X = 11.70; // Inner clearance plane along gold hull flanks (|x| = 11.50 -> 0.20 mm gap)

GEVPC_FAN_X        = 8.75;  // Rear lift-fan center X (outer rim 6.15..11.35 clears gray fence 5.90 by 0.25 mm!)
GEVPC_FAN_Y        = -4.60; // Rear lift-fan center Y (outer rim -7.20..-2.00 clears front bay wall -1.40 by 0.60 mm!)
GEVPC_FAN_R        = 2.60;  // Rear lift-fan outer shroud radius

// Derived exact bay coordinates
GEVPC_FRONT_X      = GEVPC_WALL_T / 2 + GEVPC_POCKET_W;          // 10.30 mm (inner front well half-width)
GEVPC_REAR_X       = GEVPC_POCKET_W / 2;                         //  4.90 mm (inner rear well half-width)
GEVPC_FRONT_Y_MAX  = 9.40;                                       // Front bulkhead inner face (gold wall)
GEVPC_FRONT_Y_MIN  = GEVPC_FRONT_Y_MAX - GEVPC_POCKET_W;         // -0.40 mm (rear edge of front pockets)
GEVPC_REAR_Y_MAX   = GEVPC_FRONT_Y_MIN - GEVPC_WALL_T;           // -1.40 mm (front edge of rear pocket)
GEVPC_REAR_Y_MIN   = GEVPC_REAR_Y_MAX  - GEVPC_POCKET_W;         // -11.20 mm (rear bulkhead inner face)

module gevpc_side_pontoon(side = 1, include_junction = true) {
    // Sleek compact LCAC lateral hover-skirt pontoon (|x| = 11.70..14.30 -> 28.60 mm total width!)
    // Tapered fore & aft (y = -10.40..+9.20) so all 4 corners stay inside the 38.65 mm Heroscape plateau!
    hull() {
        translate([side * 12.90, -0.60, 0.45]) cube([2.40, 17.20, 0.90], center = true);
        translate([side * 13.00, -0.60, 2.40]) cube([2.60, 19.60, 2.00], center = true);
        translate([side * 12.90, -0.60, 4.15]) cube([2.20, 17.80, 1.00], center = true);
    }
    if (include_junction) {
        // Bridges pontoon into outer hull wall (|x| = 10.70..12.50) without protruding into recessed bay
        translate([side * 11.60, -0.60, 2.30])
            cube([1.80, 16.40, 2.60], center = true);
    }
    // Crisp low hover-skirt bumper ribs
    for (iy = [-7.20, -2.80, 1.60, 6.00]) {
        translate([side * 12.90, iy, 4.85])
            cube([1.80, 1.40, 0.65], center = true);
    }
}

module gevpc_rear_fan(side = 1) {
    // Twin rear ducted lift-fan shrouds positioned cleanly on the gold rear decks
    // (|x| = 8.75, y = -4.60 -> outer rim x = 6.15..11.35, y = -7.20..-2.00),
    // with swept tail fins whose leading edges merge seamlessly into the aft fan casings
    // while keeping the circular duct 100% open!
    difference() {
        union() {
            translate([side * GEVPC_FAN_X, GEVPC_FAN_Y, GEVPC_DECK_Z - 0.10])
                cylinder(h = 2.40, r1 = 2.50, r2 = GEVPC_FAN_R);
            // Swept-back outboard hover-rudder tail fin (base y = -12.0..-6.0, top y = -12.4..-9.2)
            hull() {
                translate([side * 10.45, -9.00, GEVPC_DECK_Z + 0.95]) cube([1.60, 6.00, 1.90], center = true);
                translate([side * 10.45, -10.80, GEVPC_DECK_Z + 3.85]) cube([1.45, 3.20, 1.25], center = true);
            }
        }
        // Keep the open circular fan duct (r = 1.75) cleanly unobstructed
        translate([side * GEVPC_FAN_X, GEVPC_FAN_Y, GEVPC_DECK_Z + 0.75])
            cylinder(h = 2.40, r = 1.75);
    }
    translate([side * GEVPC_FAN_X, GEVPC_FAN_Y, GEVPC_DECK_Z - 0.10]) {
        cylinder(h = 1.85, r = 0.78);
        for (a = [0, 60, 120]) {
            rotate([0, 0, a])
                translate([0, 0, 1.30])
                    cube([3.60, 0.68, 1.20], center = true);
        }
    }
}

module gevpc_hull_outer() {
    deck_z = GEVPC_DECK_Z;
    // Compact beveled LCAC main hull envelope (|x| <= 11.50, y = -13.80..+14.60, z = 0..4.60 mm)
    hull() {
        // Lower hover-skirt belly footprint on z = 0
        translate([0,  -1.30, 0.45]) cube([21.60, 21.00, 0.90], center = true);
        translate([0,  12.60, 0.45]) cube([16.20,  2.80, 0.90], center = true);
        translate([0, -12.50, 0.45]) cube([16.80,  2.00, 0.90], center = true);
        // Mid widest armored chine (|x| = 11.50, y = -13.80..+14.60)
        translate([0,  -1.30, 2.40]) cube([GEVPC_DECK_W, 22.00, 2.00], center = true);
        translate([0,  13.20, 2.40]) cube([17.00,  2.80, 2.00], center = true);
        translate([0, -12.80, 2.40]) cube([17.60,  2.00, 2.00], center = true);
        // Flat armored outer deck rim top at z = deck_z (4.60 mm; full width y = -12.20..+9.60)
        translate([0,  -1.30, deck_z - 0.50]) cube([22.80, 21.80, 1.00], center = true);
        translate([0,  13.00, deck_z - 0.50]) cube([16.60,  2.60, 1.00], center = true);
        translate([0, -12.60, deck_z - 0.50]) cube([17.20,  2.00, 1.00], center = true);
    }
}

module gevpc_cab() {
    deck_z = GEVPC_DECK_Z;
    if (CAB_STYLE == "turret") {
        // Asymmetric Bridge: offset command cab on port (-X) + squat 1/2 defense turret on starboard (+X)
        // 1. Offset command cabin (x = -8.20..+2.00, y = +9.70..+13.90, top z = 8.70 mm)
        difference() {
            hull() {
                translate([-3.10, 11.75, deck_z + 0.95]) cube([10.20, 4.20, 2.10], center = true);
                translate([-3.10, 12.00, deck_z + 3.35]) cube([ 8.20, 3.20, 1.50], center = true);
            }
            // Recessed forward armored windshield visor slit (+Y prow!)
            translate([-3.10, 13.65, deck_z + 2.40])
                cube([5.80, 1.60, 1.30], center = true);
        }
        // Center windshield armored mullion
        translate([-3.10, 13.20, deck_z + 2.40])
            cube([0.85, 1.20, 1.50], center = true);
        // Low commander hatch cupola offset to port side of cab roof (top z = 9.60 mm)
        translate([-5.40, 11.95, deck_z + 3.85])
            cylinder(h = 1.15, r1 = 1.45, r2 = 1.20, $fn = 18);

        // 2. Squat, substantial armored 1/2 defense turret on starboard front deck (x = +4.95, y = +11.85)
        //    Hexagonal profile with flat armor faces aligned with front (+Y) and back (-Y) of hull!
        translate([4.95, 11.85, deck_z - 0.10]) {
            // Low, wide turret ring seated snug on the gold front fender
            scale([1.10, 1.0, 1.0])
                cylinder(h = 0.50, r = 2.35, $fn = 24);
            // Squat, wide sloped hexagonal armored turret (flat edges at +Y/-Y, top z = 7.00 mm)
            hull() {
                translate([0, 0, 0.35])
                    scale([1.12, 1.0, 1.0])
                        cylinder(h = 1.30, r = 2.48, $fn = 6);
                translate([0, -0.05, 1.85])
                    scale([1.12, 1.0, 1.0])
                        cylinder(h = 0.60, r = 2.00, $fn = 6);
            }
            // Low wide armored turret hatch disc (top z = 7.40 mm)
            translate([0, -0.10, 2.40])
                cylinder(h = 0.45, r1 = 1.05, r2 = 0.88, $fn = 18);
            // Wide armored gun mantlet + 30-deg elevated chunky octagonal 1/2 autocannon barrel
            difference() {
                union() {
                    translate([0, 1.75, 1.45])
                        cube([2.70, 1.70, 1.75], center = true);
                    translate([0, 1.70, 1.35])
                        rotate([30, 0, 0]) {
                            translate([0, -0.30, 0])
                                rotate([-90, 0, 0])
                                    rotate([0, 0, 22.5])
                                        cylinder(h = 2.95, r1 = 1.15, r2 = 1.04, $fn = 8);
                            // Chunky muzzle collar (Ø ~2.44 mm)
                            translate([0, 2.35, 0])
                                rotate([-90, 0, 0])
                                    rotate([0, 0, 22.5])
                                        cylinder(h = 0.80, r1 = 1.24, r2 = 1.18, $fn = 8);
                        }
                }
                // Coaxial concave muzzle bore dimple at 30-deg elevation
                translate([0, 1.70, 1.35])
                    rotate([30, 0, 0])
                        translate([0, 2.75, 0])
                            rotate([-90, 0, 0])
                                cylinder(h = 0.50, r1 = 0.26, r2 = 0.64, $fn = 16);
            }
        }
    } else {
        // Clean Full-Width Forward Armored Command Bridge Cab
        difference() {
            hull() {
                translate([0, 11.75, deck_z + 0.95]) cube([16.00, 4.20, 2.10], center = true);
                translate([0, 12.00, deck_z + 3.35]) cube([13.00, 3.20, 1.50], center = true);
            }
            translate([0, 13.65, deck_z + 2.40])
                cube([9.00, 1.60, 1.30], center = true);
        }
        translate([0, 13.20, deck_z + 2.40])
            cube([1.00, 1.20, 1.50], center = true);
        translate([-3.40, 11.90, deck_z + 3.85])
            cylinder(h = 1.15, r1 = 1.50, r2 = 1.25, $fn = 18);
    }
}

module gevpc_bay_well_cutout() {
    // Crisp stepped T-shaped 3-cube recessed troop well carved cleanly down to z = GEVPC_BAY_Z (3.00 mm),
    // flush with the inner faces of all perimeter fences and the gold front bulkhead (y = +9.40)!
    //   - Front 2-cube bay : x = -10.30..+10.30, y = -0.40..+9.40
    //   - Mid transition   : x =  -4.90..+4.90,  y = -1.40..-0.40 (filled to z = 4.80 by internal T-divider!)
    //   - Rear-Center bay  : x =  -4.90..+4.90,  y = -11.20..-1.40
    translate([0, 0, GEVPC_BAY_Z])
        linear_extrude(height = GEVPC_FENCE_TOP_Z - GEVPC_BAY_Z + 1.0, convexity = 6)
            polygon(points = [
                [-GEVPC_FRONT_X, GEVPC_FRONT_Y_MAX],
                [ GEVPC_FRONT_X, GEVPC_FRONT_Y_MAX],
                [ GEVPC_FRONT_X, GEVPC_FRONT_Y_MIN],
                [ GEVPC_REAR_X,  GEVPC_FRONT_Y_MIN],
                [ GEVPC_REAR_X,  GEVPC_REAR_Y_MIN],
                [-GEVPC_REAR_X,  GEVPC_REAR_Y_MIN],
                [-GEVPC_REAR_X,  GEVPC_FRONT_Y_MIN],
                [-GEVPC_FRONT_X, GEVPC_FRONT_Y_MIN]
            ]);
}

module gevpc_internal_dividers(unified = false) {
    // Crisp 1.00 mm internal T-divider seated on the sunken bay floor (z = 3.00..4.80 mm),
    // giving each of the 3 cubes its own dedicated 9.80 x 9.80 mm square retaining pocket!
    div_h = GEVPC_DIV_TOP_Z - GEVPC_BAY_Z; // 1.80 mm above bay floor
    div_z = GEVPC_BAY_Z + div_h / 2 - 0.05;
    front_y_end = unified ? (GEVPC_FRONT_Y_MAX + 0.20) : (GEVPC_FRONT_Y_MAX - GEVPC_FIT_CLEAR);

    // 1. Longitudinal center divider between Front-Left & Front-Right cubes (x = -0.50..+0.50)
    //    (Starts 0.10 mm into transverse divider at -0.50; ends flush at front_y_end with exact 0.20 mm split gap!)
    y_start = GEVPC_FRONT_Y_MIN - 0.10;
    translate([0, (y_start + front_y_end) / 2, div_z])
        cube([GEVPC_WALL_T, front_y_end - y_start, div_h + 0.10], center = true);

    // 2. Transverse divider between Front bays and Rear-Center cube (y = -1.40..-0.40, spanning full mid gap)
    translate([0, (GEVPC_FRONT_Y_MIN + GEVPC_REAR_Y_MAX) / 2, div_z])
        cube([GEVPC_REAR_X * 2 + 0.20, GEVPC_WALL_T, div_h + 0.10], center = true);
}

module gevpc_bay_fences(unified = false) {
    // Retaining perimeter coaming fences — all 90-deg corners meet dead-flush in X, Y, and Z (top z = 5.95 mm)
    fence_h = GEVPC_FENCE_TOP_Z - GEVPC_DECK_Z + 0.20; // Extends 0.20 mm into deck for clean union
    fence_z = GEVPC_FENCE_TOP_Z - fence_h / 2;

    front_out_x = GEVPC_FRONT_X + GEVPC_WALL_T; // 11.30 mm
    rear_out_x  = GEVPC_REAR_X  + GEVPC_WALL_T; //  5.90 mm
    front_y_end = unified ? (GEVPC_FRONT_Y_MAX + 0.20) : (GEVPC_FRONT_Y_MAX - GEVPC_FIT_CLEAR);
    rear_y_end  = GEVPC_REAR_Y_MIN  - GEVPC_WALL_T;    // -12.20 mm (back face of stern retaining fence)

    for (side = [-1, 1]) {
        // Outer side retaining fences along front 2-cube bay (|x| = 10.30..11.30)
        translate([side * (GEVPC_FRONT_X + GEVPC_WALL_T / 2), (GEVPC_REAR_Y_MAX + front_y_end) / 2, fence_z])
            cube([GEVPC_WALL_T, front_y_end - GEVPC_REAR_Y_MAX, fence_h], center = true);

        // Step-in bulkhead fences behind front pockets (|x| = 4.90..11.30, y = -1.40..-0.40)
        translate([side * (GEVPC_REAR_X + front_out_x) / 2, (GEVPC_REAR_Y_MAX + GEVPC_FRONT_Y_MIN) / 2, fence_z])
            cube([front_out_x - GEVPC_REAR_X, GEVPC_WALL_T, fence_h], center = true);

        // Rear-center bay side retaining fences (|x| = 4.90..5.90, y = -12.20..-0.40)
        translate([side * (GEVPC_REAR_X + GEVPC_WALL_T / 2), (rear_y_end + GEVPC_FRONT_Y_MIN) / 2, fence_z])
            cube([GEVPC_WALL_T, GEVPC_FRONT_Y_MIN - rear_y_end, fence_h], center = true);
    }

    // Rear stern retaining fence (x = -5.90..+5.90, y = -12.20..-11.20, dead-flush 90-deg corners!)
    translate([0, GEVPC_REAR_Y_MIN - GEVPC_WALL_T / 2, fence_z])
        cube([rear_out_x * 2, GEVPC_WALL_T, fence_h], center = true);
}

// 2D plan footprint of the GRAY troop bay + perimeter fences (gold wraps front fender, rear fan decks & stern!)
module gevpc_gray_bay_2d() {
    front_y_end = GEVPC_FRONT_Y_MAX - GEVPC_FIT_CLEAR; // +9.20 mm (offset +0.20 in split_body hits +9.40!)
    rear_out_x  = GEVPC_REAR_X  + GEVPC_WALL_T;        //  5.90 mm (offset +0.20 in split_body hits  6.10!)
    rear_y_end  = GEVPC_REAR_Y_MIN - GEVPC_WALL_T;     // -12.20 mm (offset +0.20 in split_body hits -12.40!)

    // Front section overshoots hull width (|x| = 11.90 > 11.50) so split_body opens the front flanks
    // above z = 1.40 mm, letting the gray sponsons fuse directly into the gray front bay walls!
    polygon(points = [
        [-11.90, front_y_end],
        [ 11.90, front_y_end],
        [ 11.90, GEVPC_REAR_Y_MAX],
        [ rear_out_x, GEVPC_REAR_Y_MAX],
        [ rear_out_x, rear_y_end],
        [-rear_out_x, rear_y_end],
        [-rear_out_x, GEVPC_REAR_Y_MAX],
        [-11.90, GEVPC_REAR_Y_MAX]
    ]);
}

module gev_pc() {
    // Unified one-piece model (identical exterior & recessed 3-cube bay clearances to the 2-piece split)
    union() {
        difference() {
            gevpc_hull_outer();
            gevpc_bay_well_cutout();
        }
        gevpc_cab();
        gevpc_bay_fences(unified = true);
        gevpc_internal_dividers(unified = true);
        gevpc_rear_fan(-1);
        gevpc_rear_fan(1);
        gevpc_side_pontoon(1, include_junction = true);
        gevpc_side_pontoon(-1, include_junction = true);
    }
}

module gevpc_split_body() {
    // GOLD PIECE (bottom chassis, entire hull belly flat on z = 0):
    //   - Full continuous 1.40 mm solid gold hull bottom (z = 0..1.40) from front prow to stern fender!
    //   - Front fender/prow (y >= +9.40) + offset control cabin + squat hex defense turret
    //   - Rear outer decks outside the troop bay fences + twin ducted lift-fans & merged tail fins
    //   - Full wrap-around gold stern fender (y <= -12.40)
    union() {
        difference() {
            gevpc_hull_outer();

            // Above the 1.40 mm full gold bottom (z >= 1.40 mm): carve clean drop-in pocket
            // for the gray troop bay + perimeter fences (+0.20 mm XY clearance all around)
            translate([0, 0, GEVPC_GOLD_BASE_H])
                linear_extrude(height = GEVPC_DECK_Z + 1.0, convexity = 10)
                    offset(delta = GEVPC_FIT_CLEAR) gevpc_gray_bay_2d();
        }

        gevpc_cab();
        gevpc_rear_fan(-1);
        gevpc_rear_fan(1);
    }
}

module gevpc_split_sponsons() {
    // GRAY PIECE (top/side insert, drops straight down onto the flat gold bottom!):
    //   - Uniform 1.40 mm thick recessed 3-cube troop bay floor (z = 1.60..3.00 mm across all 3 bays)
    //   - Unbroken flush troop bay perimeter fences (90-deg corners) + internal T-divider
    //   - Lateral hover-skirt sponsons on z = 0 fused directly into the front bay side walls!
    gray_floor_z0 = GEVPC_GOLD_BASE_H + GEVPC_Z_CLEAR; // 1.60 mm (0.20 mm Z clearance over 1.40 mm gold bottom)
    front_y_end   = GEVPC_FRONT_Y_MAX - GEVPC_FIT_CLEAR; // +9.20 mm

    union() {
        // 1. Gray troop bay hull body + unbroken flush fences
        difference() {
            union() {
                // Troop bay hull sitting cleanly on top of the flat gold bottom (z >= 1.60 mm)
                intersection() {
                    gevpc_hull_outer();
                    translate([0, 0, gray_floor_z0])
                        linear_extrude(height = GEVPC_DECK_Z - gray_floor_z0 + 0.1, convexity = 10)
                            gevpc_gray_bay_2d();
                }
                gevpc_bay_fences();
            }

            // Carve recessed 3-cube troop well down to z = 3.00 mm
            gevpc_bay_well_cutout();
        }

        // Internal T-divider separating all 3 cube pockets (added after bay well cutout!)
        gevpc_internal_dividers();

        // 2. Lateral hover-skirt sponsons (clear of gold rear fan decks & front fender at |x| = 11.70,
        //    solidly fused into the gray front bay outer walls along y = -1.40..+9.20!)
        difference() {
            union() {
                gevpc_side_pontoon(1, include_junction = false);
                gevpc_side_pontoon(-1, include_junction = false);
            }
            // Keep 0.20 mm XY clearance outside the gold hull flanks (front fender & rear fan decks)
            translate([0, -0.60, 3.50])
                cube([GEVPC_SPONSON_IN_X * 2, 24.00, 9.00], center = true);
        }

        // Sturdy side fusion webs joining left & right sponsons seamlessly into the gray front bay walls
        for (side = [-1, 1]) {
            translate([side * 11.75, (GEVPC_REAR_Y_MAX + front_y_end) / 2, (gray_floor_z0 + GEVPC_DECK_Z) / 2])
                cube([1.80, front_y_end - GEVPC_REAR_Y_MAX, GEVPC_DECK_Z - gray_floor_z0], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    gev_pc();
} else if (PART == "split_body") {
    gevpc_split_body();
} else if (PART == "split_sponsons") {
    gevpc_split_sponsons();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) gevpc_split_body();
    color(PREVIEW_GRAY) gevpc_split_sponsons();
} else if (PART == "exploded") {
    color(PREVIEW_GOLD) gevpc_split_body();
    translate([0, 0, 9])
        color(PREVIEW_GRAY) gevpc_split_sponsons();
} else if (PART == "print_plate") {
    translate([-18, 0, 0])
        color(PREVIEW_GOLD) gevpc_split_body();
    translate([18, 0, 0])
        color(PREVIEW_GRAY) gevpc_split_sponsons();
}
