// Baseless GEV-PC — 3-Squad Hover Personnel Carrier (1/2 D2 M3-2, carries 3 Infantry, 1 AU)
// Wide LCAC-style armored hover-barge (~34.7 x 33.7 x 9.9 mm) engineered to PHYSICALLY CARRY
// ALL THREE actual infantry_bot.stl spider-bots (11.52 x 11.52 mm leg stance, 12.74 x 11.70 mm
// overall) simultaneously in a recessed troop well (floor at z = 2.2 mm) while fitting cleanly
// inside a 44.45 mm Heroscape hex (38.65 mm raised plateau) with clearance for ridge tokens!
//
// 3-Bot Troop Bay Layout (2 + 1 triangle deck, direct 1:1 mm):
//   - Front-Left bay  : (-6.9, +5.4)  — seated at z = 2.2 mm inside armored retaining fences
//   - Front-Right bay : (+6.9, +5.4)  — separated by taller center divider (top z = 4.35 mm)
//   - Rear-Center bay : ( 0.0, -7.2)  — nestled cleanly between twin rear ducted lift-fans!
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"           : Unified one-piece model (default)
//   - "split_body"     : GOLD bottom chassis — full unbroken 1.4 mm flat bottom hull on z = 0,
//                        front fender + offset control cab + squat hex turret, rear outer fan decks
//                        with ducted lift-fans & merged tail fins, and wrap-around stern fender
//   - "split_sponsons" : GRAY top/side insert — lateral hover-skirt sponsons on z = 0 + uniform
//                        1.4 mm recessed troop bay floor (z = 1.6..3.0), flush perimeter fences,
//                        and center divider; drops straight down onto the flat gold bottom!
//   - "assembled"      : Two-color assembled preview (gold chassis + gray troop bay & sponsons)
//   - "exploded"       : Two-color exploded assembly preview (gray lifted straight up off gold)
//   - "print_plate"    : Both split parts in print orientation on z = 0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_sponsons" | "assembled" | "exploded" | "print_plate"
CAB_STYLE = "turret"; // "turret" (offset cab + squat side defense turret) | "wide" (clean full-width cab)

// Direct 1:1 mm dimensions so the 3 infantry_bot.stl bays have exact real-world clearances!
GEVPC_DECK_W       = 27.6;  // Central hull width (|x| <= 13.8; inner clear front well = 25.9 mm!)
GEVPC_DECK_Z       = 4.6;   // Outer hull deck & cab/fan mounting height (z = 4.6 mm)
GEVPC_BAY_DROP     = 1.6;   // Recessed troop well drop so bots ride 1.6 mm below outer deck rim
GEVPC_BAY_Z        = GEVPC_DECK_Z - GEVPC_BAY_DROP; // Sunken troop bay floor height (z = 3.0 mm)
GEVPC_GOLD_BASE_H  = 1.4;   // 1.4 mm (7-layer) solid gold full-hull bottom plate on z = 0
GEVPC_FIT_CLEAR    = 0.20;  // 0.20 mm exact XY glue clearance between gold and gray pieces
GEVPC_Z_CLEAR      = 0.20;  // 0.20 mm exact Z clearance (leaves 1.40 mm / 7-layer solid gray bay floor!)
GEVPC_SPONSON_IN_X = 14.00; // Inner clearance plane along gold rear decks (|x| = 13.80 -> 0.20 mm gap)
GEVPC_FAN_X        = 10.50; // Rear lift-fan center X (outer rim 7.30..13.70 clears gray fence 7.05 by 0.25 mm!)
GEVPC_FAN_Y        = -5.85; // Rear lift-fan center Y (forward on gold rear deck, clear of diagonal fence & tail fin!)
GEVPC_FAN_R        = 3.20;  // Rear lift-fan outer shroud radius

module gevpc_side_pontoon(side = 1, include_junction = true) {
    // Sleek compact LCAC lateral hover-skirt pontoon (x = 14.0..17.3 -> 34.7 mm total width!)
    // Tapered fore & aft (y = -12.5..+11.9) so all 4 corners stay well inside Heroscape hex!
    hull() {
        translate([side * 15.5, -0.3, 0.45]) cube([2.9, 21.4, 0.9], center = true);
        translate([side * 15.7, -0.3, 2.4])  cube([3.3, 24.4, 2.0], center = true);
        translate([side * 15.5, -0.3, 4.2])  cube([2.7, 22.2, 1.0], center = true);
    }
    if (include_junction) {
        // Bridges pontoon into outer hull wall (|x| = 13.05..15.05) without protruding into recessed bay (|x| <= 12.95)
        translate([side * 14.05, -0.3, 2.3])
            cube([2.0, 20.6, 2.6], center = true);
    }
    // Low hover-skirt bumper ribs (kept below z=5.25 so front infantry shoulder guns float clear!)
    for (iy = [-8.4, -2.8, 2.8, 8.4]) {
        translate([side * 15.5, iy, 4.9])
            cube([2.2, 1.6, 0.65], center = true);
    }
}

module gevpc_rear_fan(side = 1) {
    // Twin rear ducted lift-fan shrouds positioned outward & forward on the gold rear decks
    // (|x| = 10.50, y = -5.85 -> outer rim x = 7.30..13.70, cleanly clear of the gray bay fence
    // at x = 7.05 and diagonal step-in fence), with swept tail fins whose leading edges merge
    // seamlessly into the aft wall of the fan casings while keeping the circular duct 100% open!
    difference() {
        union() {
            translate([side * GEVPC_FAN_X, GEVPC_FAN_Y, GEVPC_DECK_Z - 0.1])
                cylinder(h = 2.6, r1 = 3.1, r2 = GEVPC_FAN_R);
            // Swept-back outboard hover-rudder tail fin extended forward (base y = -14.1..-7.5,
            // top y = -14.6..-11.0) so its leading edge flows straight out of the fan casing!
            hull() {
                translate([side * 12.6, -10.8, GEVPC_DECK_Z + 1.0]) cube([1.8, 6.6, 2.0], center = true);
                translate([side * 12.6, -12.8, GEVPC_DECK_Z + 4.2]) cube([1.6, 3.6, 1.3], center = true);
            }
        }
        // Keep the open circular fan duct (r = 2.20) cleanly unobstructed
        translate([side * GEVPC_FAN_X, GEVPC_FAN_Y, GEVPC_DECK_Z + 0.8])
            cylinder(h = 2.5, r = 2.2);
    }
    translate([side * GEVPC_FAN_X, GEVPC_FAN_Y, GEVPC_DECK_Z - 0.1]) {
        cylinder(h = 2.0, r = 0.95);
        for (a = [0, 60, 120]) {
            rotate([0, 0, a])
                translate([0, 0, 1.45])
                    cube([4.4, 0.72, 1.3], center = true);
        }
    }
}

module gevpc_hull_outer() {
    deck_z = GEVPC_DECK_Z;
    // Wide beveled LCAC main hull envelope (|x| <= 13.8, y = -15.4..+17.6, z = 0..4.6 mm)
    hull() {
        // Lower hover-skirt belly footprint on z=0
        translate([0,  0.4, 0.45]) cube([26.0, 28.4, 0.9], center = true);
        translate([0, 15.0, 0.45]) cube([17.6,  3.2, 0.9], center = true);
        translate([0, -14.6, 0.45]) cube([18.6, 2.2, 0.9], center = true);
        // Mid widest armored chine (|x| = 13.8)
        translate([0,  0.4, 2.4])  cube([27.6, 30.0, 2.0], center = true);
        translate([0, 16.0, 2.4])  cube([18.4,  3.2, 2.0], center = true);
        translate([0, -15.0, 2.4]) cube([19.4, 2.2, 2.0], center = true);
        // Flat armored outer deck rim top at z = deck_z (4.6 mm)
        translate([0,  0.4, deck_z - 0.5]) cube([27.4, 29.2, 1.0], center = true);
        translate([0, 15.6, deck_z - 0.5]) cube([17.8,  3.0, 1.0], center = true);
        translate([0, -14.7, deck_z - 0.5]) cube([18.6, 2.2, 1.0], center = true);
    }
}

module gevpc_cab() {
    deck_z = GEVPC_DECK_Z;
    if (CAB_STYLE == "turret") {
        // Experimental Asymmetric Bridge: narrowed command cab on left (-X) + compact 1/2 defense turret on right (+X)
        // 1. Offset command cabin extended rightward to kiss the turret base (x = -9.2..+3.1, top z = 9.0 mm)
        difference() {
            hull() {
                translate([-3.05, 14.5, deck_z + 1.0]) cube([12.3, 4.6, 2.2], center = true);
                translate([-3.05, 14.8, deck_z + 3.6]) cube([ 9.9, 3.6, 1.6], center = true);
            }
            // Recessed forward armored windshield visor slit (+Y prow!)
            translate([-3.05, 16.6, deck_z + 2.6])
                cube([7.2, 1.8, 1.4], center = true);
        }
        // Center windshield armored mullion
        translate([-3.05, 16.1, deck_z + 2.6])
            cube([0.9, 1.3, 1.6], center = true);
        // Low commander hatch cupola offset to the port (left) side of the cab roof (top z = 9.9 mm)
        translate([-5.80, 14.7, deck_z + 4.1])
            cylinder(h = 1.2, r1 = 1.65, r2 = 1.35, $fn = 18);

        // 2. Squat, substantial armored 1/2 defense turret on starboard front deck (x = +6.1, y = +14.6)
        //    Hexagonal profile with flat armor faces aligned with front (+Y) and back (-Y) of hull!
        translate([6.1, 14.6, deck_z - 0.1]) {
            // Low, wide turret ring seated snug on the gold front fender
            scale([1.10, 1.0, 1.0])
                cylinder(h = 0.55, r = 2.65, $fn = 24);
            // Squat, wide sloped hexagonal armored turret (flat edges at +Y/-Y, base 6.55 x 4.94 mm, top z = 7.10 mm)
            hull() {
                translate([0, 0, 0.35])
                    scale([1.15, 1.0, 1.0])
                        cylinder(h = 1.35, r = 2.85, $fn = 6);
                translate([0, -0.05, 1.95])
                    scale([1.15, 1.0, 1.0])
                        cylinder(h = 0.65, r = 2.30, $fn = 6);
            }
            // Low wide armored turret hatch disc (top z = 7.55 mm)
            translate([0, -0.15, 2.55])
                cylinder(h = 0.50, r1 = 1.20, r2 = 1.00, $fn = 18);
            // Wide armored gun mantlet + 30-deg elevated chunky octagonal 1/2 autocannon barrel
            difference() {
                union() {
                    translate([0, 2.0, 1.55])
                        cube([3.0, 1.9, 1.85], center = true);
                    translate([0, 1.95, 1.45])
                        rotate([30, 0, 0]) {
                            translate([0, -0.3, 0])
                                rotate([-90, 0, 0])
                                    rotate([0, 0, 22.5])
                                        cylinder(h = 3.2, r1 = 1.25, r2 = 1.12, $fn = 8);
                            // Chunky muzzle collar
                            translate([0, 2.55, 0])
                                rotate([-90, 0, 0])
                                    rotate([0, 0, 22.5])
                                        cylinder(h = 0.85, r1 = 1.32, r2 = 1.26, $fn = 8);
                        }
                }
                // Coaxial concave muzzle bore dimple at 30-deg elevation
                translate([0, 1.95, 1.45])
                    rotate([30, 0, 0])
                        translate([0, 3.00, 0])
                            rotate([-90, 0, 0])
                                cylinder(h = 0.55, r1 = 0.28, r2 = 0.70, $fn = 16);
            }
        }
    } else {
        // Compact Forward Armored Command Bridge Cab (y = +12.2..+17.2, clears front bots at +11.34!)
        difference() {
            hull() {
                translate([0, 14.5, deck_z + 1.0]) cube([18.8, 4.6, 2.2], center = true);
                translate([0, 14.8, deck_z + 3.6]) cube([15.2, 3.6, 1.6], center = true);
            }
            // Recessed forward armored windshield visor slit (+Y prow!)
            translate([0, 16.6, deck_z + 2.6])
                cube([10.6, 1.8, 1.4], center = true);
        }
        // Center windshield armored mullion
        translate([0, 16.1, deck_z + 2.6])
            cube([1.1, 1.3, 1.6], center = true);
        // Low commander hatch cupola on left side of cab roof
        translate([-3.8, 14.5, deck_z + 4.1])
            cylinder(h = 1.2, r1 = 1.75, r2 = 1.45, $fn = 18);
    }
}

module gevpc_bay_well_cutout() {
    // Stepped T-shaped 3-bot recessed troop well carved cleanly down to z = GEVPC_BAY_Z (2.2 mm),
    // flush with the inner faces of the perimeter retaining fences & front fender bulkhead (y = +12.00)!
    //   - Front 2-bot bay  : x = -12.95..+12.95, y = -0.70..+12.00
    //   - Angled step-in   : (±12.95, -0.70) -> (±6.05, -1.90)
    //   - Rear-Center bay  : x = -6.05..+6.05,  y = -13.25..-1.90
    translate([0, 0, GEVPC_BAY_Z])
        linear_extrude(height = GEVPC_DECK_Z - GEVPC_BAY_Z + 1.0, convexity = 6)
            polygon(points = [
                [-12.95,  12.00],
                [ 12.95,  12.00],
                [ 12.95,  -0.70],
                [  6.05,  -1.90],
                [  6.05, -13.25],
                [ -6.05, -13.25],
                [ -6.05,  -1.90],
                [-12.95,  -0.70]
            ]);
}

module gevpc_center_divider() {
    // Center divider strip on sunken bay floor separating Front-Left and Front-Right bots (top z = 4.35 mm)
    translate([0, 5.4, GEVPC_BAY_Z + 1.05])
        cube([1.1, 11.4, 2.2], center = true);
}

module gevpc_bay_fences_and_ramp() {
    deck_z = GEVPC_DECK_Z;

    // Retaining perimeter coaming fences — all corners meet dead-flush in X, Y, and Z (top z = 5.95 mm)
    for (side = [-1, 1]) {
        // Outer side retaining fences along front 2-bot bay (y = -1.20..+11.80, flush up to gold front fender!)
        translate([side * 13.45, 5.30, deck_z + 0.60])
            cube([1.0, 13.0, 1.5], center = true);
        // Diagonal armored step-in rail cleanly behind front bot feet (y = -1.2 -> -2.4)
        hull() {
            translate([side * 13.45, -1.2, deck_z + 0.60]) cube([1.0, 1.0, 1.5], center = true);
            translate([side *  6.55, -2.4, deck_z + 0.60]) cube([1.0, 1.0, 1.5], center = true);
        }
        // Rear-center bay side retaining fences (|x| = 6.05..7.05, y = -14.25..-1.90, flush at both ends!)
        translate([side * 6.55, -8.075, deck_z + 0.60])
            cube([1.0, 12.35, 1.5], center = true);
    }
    // Rear stern retaining fence (x = -7.05..+7.05, y = -14.25..-13.25, exact flush 90-deg corners & height!)
    translate([0, -13.75, deck_z + 0.60])
        cube([14.1, 1.0, 1.5], center = true);
}

// 2D plan footprint of the GRAY troop bay + perimeter fences (gold wraps around front fender, rear decks & rear fender!)
module gevpc_gray_bay_2d() {
    // Front 2-bot bay + side fences + diagonal step-in + rear bay ending cleanly at rear fence back face (y = -14.25)
    polygon(points = [
        [-14.20,  11.80],
        [ 14.20,  11.80],
        [ 14.20,  -1.70],
        [  7.05,  -2.90],
        [  7.05, -14.25],
        [ -7.05, -14.25],
        [ -7.05,  -2.90],
        [-14.20,  -1.70]
    ]);
}

module gev_pc() {
    // Unified one-piece model (identical exterior & recessed bay clearances to the 2-piece split)
    union() {
        difference() {
            gevpc_hull_outer();
            gevpc_bay_well_cutout();
        }
        gevpc_cab();
        gevpc_bay_fences_and_ramp();
        gevpc_center_divider();
        gevpc_rear_fan(-1);
        gevpc_rear_fan(1);
        gevpc_side_pontoon(1, include_junction = true);
        gevpc_side_pontoon(-1, include_junction = true);
    }
}

module gevpc_split_body() {
    // GOLD PIECE (bottom chassis, entire hull belly flat on z = 0):
    //   - Full continuous 1.4 mm solid gold hull bottom (z = 0..1.4) from front prow to stern fender!
    //   - Front fender/prow (y >= +12.00) + offset control cabin + squat hex turret
    //   - Rear outer decks outside the troop bay fences + ducted lift-fans & merged tail fins
    //   - Full wrap-around gold stern fender (y <= -14.45)
    union() {
        difference() {
            gevpc_hull_outer();

            // Above the 1.4 mm full gold bottom (z >= 1.4 mm): carve clean drop-in pocket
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
    //   - Uniform 1.4 mm thick recessed 3-bot troop bay floor (z = 1.6..3.0 mm across all 3 bays)
    //   - Unbroken straight troop bay perimeter fences (flush 90-deg corners) + taller center divider
    //   - Lateral hover-skirt sponsons on z = 0 fused directly into the front bay side walls!
    gray_floor_z0 = GEVPC_GOLD_BASE_H + GEVPC_Z_CLEAR; // 1.60 mm (0.20 mm Z clearance over 1.4 mm gold bottom)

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
                gevpc_bay_fences_and_ramp();
            }

            // Carve recessed 3-bot troop well down to z = 3.00 mm
            gevpc_bay_well_cutout();
        }

        // Center divider between the two front bots (added after bay well cutout!)
        gevpc_center_divider();

        // 2. Lateral hover-skirt sponsons (clear of gold rear outer decks at |x| = 14.00,
        //    solidly fused into the gray front bay outer walls along y = -1.1..+11.5!)
        difference() {
            union() {
                gevpc_side_pontoon(1, include_junction = false);
                gevpc_side_pontoon(-1, include_junction = false);
            }
            // Keep 0.20 mm XY clearance outside the gold hull flanks (front fender & rear fan decks)
            translate([0, -0.3, 3.5])
                cube([GEVPC_SPONSON_IN_X * 2, 28.0, 9.0], center = true);
        }

        // Sturdy side fusion webs joining left & right sponsons seamlessly into the gray front bay walls
        for (side = [-1, 1]) {
            translate([side * 14.05, 5.2, (gray_floor_z0 + GEVPC_DECK_Z) / 2])
                cube([2.0, 12.6, GEVPC_DECK_Z - gray_floor_z0], center = true);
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
    translate([-20, 0, 0])
        color(PREVIEW_GOLD) gevpc_split_body();
    translate([20, 0, 0])
        color(PREVIEW_GRAY) gevpc_split_sponsons();
}
