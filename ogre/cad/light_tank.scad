// Baseless Light Tank (LT: 2/2 D2 M3, 0.5 AU) — 8x8 Wheeled Stryker MGS Edition
// Deliberately distinct from tracked Heavy & Superheavy Tanks: 8x8 rugged wheeled armored
// gun carrier (~15.7 x 25.5 x 11.6 mm post-scale) inspired by the Stryker M1128 MGS / Centauro.
// Features 4 oversized chunky weighted tires per side protruding ~1.5 mm past the sleek narrow
// gold boat-nose hull, recessed wheel hubs, and a low-profile rear-mid MGS gun turret
// with rear autoloader bustle and chunky octagonal light railgun.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Gold Stryker armored hull + flared fenders + MGS turret & gun (z=0)
//   - "split_wheels" : Gray 8x8 chunky tires & hubs joined by flat under-hull axle cradle (z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray wheels)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_wheels" | "assembled" | "exploded" | "print_plate"

// Shared 8x8 Wheeled Light Tank dimensions (pre-scale)
LT_HULL_LEN     = 24.4;
LT_HULL_CHINE_X = 6.55;  // Sleek narrow gold chassis chine half-width (~12.6 mm wide post-scale)
LT_WHEEL_R      = 2.85;  // Ø5.70 mm pre-scale (~Ø5.42 mm post-scale oversized chunky off-road tires)
LT_WHEEL_W      = 3.25;  // Beefy wide tire tread (~3.09 mm post-scale)
LT_WHEEL_X      = 6.65;  // Wheel centerline X -> outer width 16.55 mm (~15.72 mm post-scale; sticks out ~1.5 mm/side!)
LT_WHEEL_ZC     = 2.55;  // Center Z slightly < R for realistic flat weighted contact patch on z=0
LT_WHEEL_YS     = [-9.60, -3.20, 3.20, 9.60]; // 4 evenly spaced axles (6.40 mm pitch -> crisp gaps!)
LT_DECK_Z       = 6.85;  // Upper hull deck height clearing enlarged 5.40 mm tires

// Split-assembly tolerances (pre-scale so post-scale is exact)
LT_FIT_CLEAR    = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY clearance per side
LT_Z_CLEAR      = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside cradle ceiling
LT_SPLIT_X      = 4.65;               // Inner vertical clearance plane between hull belly and tires
LT_CRADLE_Y1    = -10.50;             // Rear edge of flat under-hull 8x8 axle cradle
LT_CRADLE_Y2    =  10.50;             // Front edge of flat under-hull 8x8 axle cradle
LT_CRADLE_H     =  1.85;              // Flat cradle thickness on z=0 (~1.76 mm post-scale)

// Single chunky military tire with recessed hub rim & central lug cap (flat-bottomed on z=0)
module lt_wheel(side = 1) {
    intersection() {
        translate([side * LT_WHEEL_X, 0, LT_WHEEL_ZC])
            rotate([0, 90, 0]) {
                difference() {
                    // Beveled heavy off-road tire body
                    union() {
                        cylinder(h = LT_WHEEL_W - 0.64, r = LT_WHEEL_R, center = true, $fn = 30);
                        translate([0, 0, (LT_WHEEL_W - 0.64)/2])
                            cylinder(h = 0.32, r1 = LT_WHEEL_R, r2 = LT_WHEEL_R - 0.32, $fn = 30);
                        translate([0, 0, -(LT_WHEEL_W - 0.64)/2 - 0.32])
                            cylinder(h = 0.32, r1 = LT_WHEEL_R - 0.32, r2 = LT_WHEEL_R, $fn = 30);
                    }
                    // Recessed wheel rim dish on outer face so tires read unmistakably as wheels!
                    translate([0, 0, side * (LT_WHEEL_W / 2 - 0.35)])
                        cylinder(h = 0.80, r = 1.65, center = true, $fn = 22);
                }
                // Central armored axle hub boss inside the rim dish
                translate([0, 0, side * (LT_WHEEL_W / 2 - 0.42)])
                    cylinder(h = 0.72, r1 = 0.88, r2 = 0.70, center = true, $fn = 18);
            }
        // Trim cleanly at z = 0 for a flat weighted tire contact patch (great bed adhesion!)
        translate([side * LT_WHEEL_X, 0, 5.0])
            cube([LT_WHEEL_W + 2.0, LT_WHEEL_R * 2 + 2.0, 10.0], center = true);
    }
}

// All 8 wheels + solid axle stubs (without under-hull bridge)
module lt_all_wheels_raw(include_axles = true) {
    for (iy = LT_WHEEL_YS) {
        translate([0, iy, 0]) {
            lt_wheel(-1);
            lt_wheel(1);
            if (include_axles) {
                // Sturdy transverse axle beam spanning both wheels
                translate([0, 0, 2.0])
                    cube([LT_WHEEL_X * 2, 2.2, 2.4], center = true);
            }
        }
    }
}

// Sleek Stryker-style boat-nose hull + narrow flared fenders (leaving enlarged wheels exposed) + M1128 MGS turret
module lt_stryker_body_raw(trim_wheel_wells = false) {
    hull_len = LT_HULL_LEN;
    deck_z   = LT_DECK_Z;
    belly_x  = trim_wheel_wells ? (LT_SPLIT_X - LT_FIT_CLEAR) : (LT_SPLIT_X + 0.35);

    union() {
        // 1. Central Stryker Armored V-Hull Chassis (narrow lower boat-belly clearing all 8 tires,
        //    flaring outward above tire tops at ~45 deg while staying inboard of outer tire shoulders!)
        hull() {
            // Lower central keel / front & rear boat skids (flat on z=0 at front/rear tips!)
            translate([0,  0.05, 0.4])
                cube([belly_x * 2, hull_len - 0.1, 0.8], center = true);
            // Mid narrow armored side walls cleanly inboard of the 8 tires (z = 2.0..3.6)
            translate([0,  0.25, 2.8])
                cube([belly_x * 2, hull_len + 1.0, 1.8], center = true);
            // Sharp Stryker wedge prow & angled stern chine flaring out above wheels (z = 5.85)
            translate([0,  0.35, 5.85])
                cube([LT_HULL_CHINE_X * 2, hull_len + 1.4, 1.1], center = true);
            // Sloped upper armored roof deck (z = deck_z = 6.85 mm)
            translate([0, -0.45, deck_z - 0.45])
                cube([LT_HULL_CHINE_X * 2 - 2.0, hull_len - 3.6, 0.9], center = true);
        }

        // Crisp narrow armored fender eyebrow strips (tucked inboard so outer half of tires protrudes!)
        for (side = [-1, 1]) {
            hull() {
                translate([side * (LT_HULL_CHINE_X - 0.65), 0.25, 5.90])
                    cube([1.5, hull_len - 0.8, 0.85], center = true);
                translate([side * (LT_HULL_CHINE_X - 1.15), -0.15, deck_z - 0.40])
                    cube([1.3, hull_len - 3.0, 0.85], center = true);
            }
        }

        // Stryker-signature front-left armored driver's periscope hatch & front-right engine louver hood
        translate([-2.2, 7.4, deck_z + 0.15])
            hull() {
                cube([3.4, 4.2, 1.6], center = true);
                translate([0, -0.3, 1.0]) cube([2.5, 2.8, 0.8], center = true);
            }
        translate([2.2, 7.2, deck_z - 0.1])
            for (dy = [-1.4, 0.2, 1.8])
                translate([0, dy, 0])
                    cube([3.2, 1.0, 1.6], center = true);

        // Rear armored squad/maintenance hatch & twin stowage bins on stern transom
        translate([0, -hull_len/2 + 0.9, 5.0])
            cube([6.2, 1.8, 2.6], center = true);

        // 2. Sleek Low-Profile Stryker M1128 MGS Overhead Gun Turret (compact, modern, recon!)
        translate([0, -1.5, deck_z - 0.25]) {
            // Low wide armored turret ring collar seated solidly into deck
            cylinder(h = 1.0, r = 4.2);

            translate([0, 0, 0.85]) {
                // Sleek narrow angular MGS turret base + offset commander/gunner cupola shoulder
                hull() {
                    translate([0, -0.6, 0.65]) cube([8.4, 7.4, 1.3], center = true);
                    translate([0,  3.2, 1.0])  cube([4.8, 2.8, 1.8], center = true);
                    translate([0, -0.6, 3.1])  cube([5.8, 6.8, 1.3], center = true);
                    translate([0,  2.6, 2.9])  cube([3.8, 2.4, 1.1], center = true);
                }
                // Sleek overhanging rear MGS autoloader ammo drum bustle (signature Stryker MGS silhouette!)
                hull() {
                    translate([0, -3.4, 0.1]) cube([5.0, 2.2, 0.8], center = true);
                    translate([0, -5.2, 2.2]) cube([5.4, 3.8, 2.5], center = true);
                    translate([0, -7.2, 2.5]) cube([4.4, 1.8, 2.0], center = true);
                }
                // Compact low commander hatch & panoramic CITV recon optics pod
                translate([-1.5, -1.2, 3.4])
                    cylinder(h = 1.4, r1 = 1.50, r2 = 1.25, $fn = 20);
                translate([1.7, 0.6, 3.6])
                    cube([1.6, 2.0, 1.4], center = true);

                // 3. Overhead MGS Gun Pod & Punchy Octagonal 105mm-Style Light Railgun (Ø >= 2.4 mm!)
                //    Breech block seated cleanly down into hull deck (zero trapped gap!)
                translate([0, 3.6, 1.1])
                    cube([3.6, 3.2, 3.8], center = true);
                hull() {
                    translate([0, 4.0, 1.0])  cube([3.0, 2.6, 3.2], center = true);
                    translate([0, 7.6, 1.2])  cube([2.0, 3.0, 1.2], center = true);
                    translate([0, 5.4, -0.4]) cube([2.6, 3.8, 0.8], center = true);
                }
                translate([0, 4.6, 2.05])
                    rotate([-90, 0, 0])
                        rotate([0, 0, 22.5]) {
                            difference() {
                                union() {
                                    // Reinforced thermal sleeve barrel base
                                    cylinder(h = 4.8, r1 = 1.52, r2 = 1.38, $fn = 8);
                                    // Long crisp 105mm-style light cannon tube
                                    translate([0, 0, 4.6])
                                        cylinder(h = 5.6, r1 = 1.28, r2 = 1.20, $fn = 8);
                                    // Chunky pepperpot / octagonal muzzle brake
                                    translate([0, 0, 9.4])
                                        cylinder(h = 1.8, r1 = 1.65, r2 = 1.55, $fn = 8);
                                }
                                // Shallow muzzle bore
                                translate([0, 0, 10.3])
                                    cylinder(h = 1.1, r = 0.72, $fn = 18);
                            }
                        }
            }
        }
    }
}

// Wheel-well clearance cutters (carves crisp arched wheel pockets in split_body so all 8 tires fit smoothly!)
module lt_wheel_well_cutters() {
    clr_r = LT_WHEEL_R + LT_FIT_CLEAR + 0.14;
    clr_w = LT_WHEEL_W + 2 * LT_FIT_CLEAR + 0.60;
    for (iy = LT_WHEEL_YS) {
        for (side = [-1, 1]) {
            // Cylindrical wheel-arch cutout + vertical drop-in entry clearance below wheel center!
            translate([side * LT_WHEEL_X, iy, LT_WHEEL_ZC])
                rotate([0, 90, 0])
                    cylinder(h = clr_w, r = clr_r, center = true, $fn = 24);
            translate([side * LT_WHEEL_X, iy, LT_WHEEL_ZC / 2 - 0.2])
                cube([clr_w, clr_r * 2, LT_WHEEL_ZC + 0.4], center = true);
        }
    }
}

module light_tank() {
    scale(ARMOR_SCALE)
    union() {
        lt_stryker_body_raw(trim_wheel_wells = false);
        lt_all_wheels_raw(include_axles = true);
    }
}

// Split Body: gold Stryker hull + arched wheel fenders + MGS turret (drops cleanly onto gray 8x8 wheel cradle!)
module lt_split_body() {
    slot_yc  = (LT_CRADLE_Y1 + LT_CRADLE_Y2) / 2;
    slot_len = (LT_CRADLE_Y2 - LT_CRADLE_Y1) + 2 * LT_FIT_CLEAR;
    slot_h   = LT_CRADLE_H + LT_Z_CLEAR;
    entry_c  = 0.25;

    scale(ARMOR_SCALE)
    difference() {
        lt_stryker_body_raw(trim_wheel_wells = true);

        // Crisp arched wheel-well clearance pockets for all 8 tires
        lt_wheel_well_cutters();

        // Recessed under-hull channel accepting the flat 8x8 axle cradle plate
        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([20, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([20, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([20, slot_len, 0.02], center = true);
            }
        }
    }
}

// Split Wheels: all 8 gray rugged tires & hubs joined by a flat bed-seated under-hull axle cradle (support-free on z=0!)
module lt_split_wheels() {
    cradle_yc  = (LT_CRADLE_Y1 + LT_CRADLE_Y2) / 2;
    cradle_len = LT_CRADLE_Y2 - LT_CRADLE_Y1;
    chamfer    = 0.30;

    scale(ARMOR_SCALE)
    union() {
        // All 8 chunky tires with recessed hubs
        lt_all_wheels_raw(include_axles = false);

        // 4 sturdy low axle bars tying each left/right wheel pair to the central flat cradle
        for (iy = LT_WHEEL_YS) {
            hull() {
                translate([0, iy, (LT_CRADLE_H - chamfer) / 2])
                    cube([LT_WHEEL_X * 2, 1.8, LT_CRADLE_H - chamfer], center = true);
                translate([0, iy, LT_CRADLE_H - 0.01])
                    cube([LT_WHEEL_X * 2, 1.8 - 2 * chamfer, 0.02], center = true);
            }
        }

        // Central longitudinal flat-on-z=0 chassis spine linking all 4 axles into 1 rigid piece
        hull() {
            translate([0, cradle_yc, (LT_CRADLE_H - chamfer) / 2])
                cube([LT_SPLIT_X * 2 - 0.4, cradle_len, LT_CRADLE_H - chamfer], center = true);
            translate([0, cradle_yc, LT_CRADLE_H - 0.01])
                cube([LT_SPLIT_X * 2 - 0.4, cradle_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    light_tank();
} else if (PART == "split_body") {
    lt_split_body();
} else if (PART == "split_wheels") {
    lt_split_wheels();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) render() lt_split_body();
    color(PREVIEW_GRAY) render() lt_split_wheels();
} else if (PART == "exploded") {
    translate([0, 0, 8])
        color(PREVIEW_GOLD) lt_split_body();
    color(PREVIEW_GRAY) lt_split_wheels();
} else if (PART == "print_plate") {
    translate([-11, 0, 0])
        color(PREVIEW_GOLD) lt_split_body();
    translate([11, 0, 0])
        color(PREVIEW_GRAY) lt_split_wheels();
}
