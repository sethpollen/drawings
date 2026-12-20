// Baseless Light Tank (LT: 2/2 D2 M3, 0.5 AU) — 8x8 Wheeled Stryker MGS Edition
// Deliberately distinct from tracked Heavy & Superheavy Tanks: 8x8 rugged wheeled armored
// gun carrier (~15.2 x 24.4 x 11.4 mm post-scale) inspired by the Stryker M1128 MGS / Centauro.
// Features 4 chunky weighted tires per side with recessed wheel hubs, sharp Stryker boat-nose
// glacis prow, flared armored wheel-arch fenders, and a sleek low-profile rear-mid MGS gun turret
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
LT_HULL_LEN    = 23.0;
LT_WHEEL_R     = 2.45;  // Ø4.90 mm pre-scale (~Ø4.66 mm post-scale chunky rugged tires)
LT_WHEEL_W     = 2.65;  // Tire tread width
LT_WHEEL_X     = 6.45;  // Wheel centerline X -> outer width 15.55 mm pre-scale (~14.8 mm post-scale)
LT_WHEEL_ZC    = 2.25;  // Center Z slightly < R for realistic flat weighted contact patch on z=0
LT_WHEEL_YS    = [-8.25, -2.75, 2.75, 8.25]; // 4 evenly spaced axles (5.5 mm pitch -> crisp gaps!)
LT_DECK_Z      = 6.40;  // Upper hull deck height

// Split-assembly tolerances (pre-scale so post-scale is exact)
LT_FIT_CLEAR   = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY clearance per side
LT_Z_CLEAR     = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside cradle ceiling
LT_SPLIT_X     = 4.90;               // Inner vertical clearance plane between hull belly and tires
LT_CRADLE_Y1   = -9.2;               // Rear edge of flat under-hull 8x8 axle cradle
LT_CRADLE_Y2   =  9.2;               // Front edge of flat under-hull 8x8 axle cradle
LT_CRADLE_H    =  1.8;               // Flat cradle thickness on z=0 (~1.71 mm post-scale)

// Single chunky military tire with recessed hub rim & central lug cap (flat-bottomed on z=0)
module lt_wheel(side = 1) {
    intersection() {
        translate([side * LT_WHEEL_X, 0, LT_WHEEL_ZC])
            rotate([0, 90, 0]) {
                difference() {
                    // Beveled heavy off-road tire body
                    union() {
                        cylinder(h = LT_WHEEL_W - 0.5, r = LT_WHEEL_R, center = true, $fn = 28);
                        translate([0, 0, (LT_WHEEL_W - 0.5)/2])
                            cylinder(h = 0.25, r1 = LT_WHEEL_R, r2 = LT_WHEEL_R - 0.25, $fn = 28);
                        translate([0, 0, -(LT_WHEEL_W - 0.5)/2 - 0.25])
                            cylinder(h = 0.25, r1 = LT_WHEEL_R - 0.25, r2 = LT_WHEEL_R, $fn = 28);
                    }
                    // Recessed wheel rim dish on outer face so tires read unmistakably as wheels!
                    translate([0, 0, side * (LT_WHEEL_W / 2 - 0.30)])
                        cylinder(h = 0.70, r = 1.38, center = true, $fn = 20);
                }
                // Central armored axle hub boss inside the rim dish
                translate([0, 0, side * (LT_WHEEL_W / 2 - 0.35)])
                    cylinder(h = 0.65, r1 = 0.72, r2 = 0.58, center = true, $fn = 16);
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
                translate([0, 0, 1.8])
                    cube([LT_WHEEL_X * 2, 2.2, 2.2], center = true);
            }
        }
    }
}

// Sleek Stryker-style boat-nose hull + flared wheel-arch fenders + M1128 MGS remote gun turret
module lt_stryker_body_raw(trim_wheel_wells = false) {
    hull_len = LT_HULL_LEN;
    deck_z   = LT_DECK_Z;
    belly_x  = trim_wheel_wells ? (LT_SPLIT_X - LT_FIT_CLEAR) : (LT_SPLIT_X + 0.3);

    union() {
        // 1. Central Stryker Armored V-Hull Chassis (narrow lower boat-belly clearing all 8 tires,
        //    flaring outward above wheel tops at ~45 deg to full armored side sponsons!)
        hull() {
            // Lower central keel / front & rear boat skids (flat on z=0 at front/rear tips!)
            translate([0,  0.0, 0.4])
                cube([belly_x * 2, hull_len - 1.8, 0.8], center = true);
            // Mid narrow armored side walls cleanly inboard of the 8 tires (z = 1.6..3.2)
            translate([0,  0.4, 2.5])
                cube([belly_x * 2, hull_len + 0.4, 1.8], center = true);
            // Sharp Stryker wedge prow & angled stern chine flaring out above wheels (z = 5.1)
            translate([0,  0.5, 5.1])
                cube([LT_WHEEL_X * 2 + 2.4, hull_len + 1.0, 1.2], center = true);
            // Sloped upper armored roof deck (z = deck_z = 6.4 mm)
            translate([0, -0.5, deck_z - 0.5])
                cube([LT_WHEEL_X * 2 - 0.4, hull_len - 4.2, 1.0], center = true);
        }

        // Bold armored wheel-arch fender eyebrow flare strips along top of both wheel banks
        for (side = [-1, 1]) {
            hull() {
                translate([side * (LT_WHEEL_X + 0.25), 0.2, 5.2])
                    cube([2.6, hull_len - 1.2, 0.9], center = true);
                translate([side * (LT_WHEEL_X - 0.35), -0.2, deck_z - 0.4])
                    cube([2.0, hull_len - 3.6, 0.9], center = true);
            }
        }

        // Stryker-signature front-left armored driver's periscope hatch & front-right engine louver hood
        translate([-2.5, 6.8, deck_z + 0.15])
            hull() {
                cube([3.8, 4.4, 1.6], center = true);
                translate([0, -0.3, 1.0]) cube([2.8, 3.0, 0.8], center = true);
            }
        translate([2.5, 6.6, deck_z - 0.1])
            for (dy = [-1.4, 0.2, 1.8])
                translate([0, dy, 0])
                    cube([3.6, 1.0, 1.6], center = true);

        // Rear armored squad/maintenance hatch & twin stowage bins on stern transom
        translate([0, -hull_len/2 + 1.2, 4.6])
            cube([6.8, 1.8, 2.6], center = true);

        // 2. Sleek Low-Profile Stryker M1128 MGS Overhead Gun Turret (compact, modern, recon!)
        translate([0, -1.8, deck_z - 0.25]) {
            // Low wide armored turret ring collar seated solidly into deck
            cylinder(h = 1.0, r = 4.4);

            translate([0, 0, 0.85]) {
                // Sleek narrow angular MGS turret base + offset commander/gunner cupola shoulder
                hull() {
                    translate([0, -0.6, 0.65]) cube([8.6, 7.4, 1.3], center = true);
                    translate([0,  3.2, 1.0])  cube([5.0, 2.8, 1.8], center = true);
                    translate([0, -0.6, 3.1])  cube([6.0, 6.8, 1.3], center = true);
                    translate([0,  2.6, 2.9])  cube([3.8, 2.4, 1.1], center = true);
                }
                // Sleek overhanging rear MGS autoloader ammo drum bustle (signature Stryker MGS silhouette!)
                hull() {
                    translate([0, -3.4, 0.1]) cube([5.2, 2.2, 0.8], center = true);
                    translate([0, -5.2, 2.2]) cube([5.6, 3.8, 2.5], center = true);
                    translate([0, -7.2, 2.5]) cube([4.6, 1.8, 2.0], center = true);
                }
                // Compact low commander hatch & panoramic CITV recon optics pod
                translate([-1.6, -1.2, 3.4])
                    cylinder(h = 1.4, r1 = 1.55, r2 = 1.30, $fn = 20);
                translate([1.8, 0.6, 3.6])
                    cube([1.6, 2.0, 1.4], center = true);

                // 3. Overhead MGS Gun Pod & Punchy Octagonal 105mm-Style Light Railgun (Ø >= 2.4 mm!)
                //    Breech block seated cleanly down into hull deck (zero trapped gap!)
                translate([0, 3.6, 1.1])
                    cube([3.6, 3.2, 3.8], center = true);
                hull() {
                    translate([0, 4.0, 1.0])  cube([3.0, 2.6, 3.2], center = true);
                    translate([0, 7.4, 1.2])  cube([2.0, 3.0, 1.2], center = true);
                    translate([0, 5.2, -0.4]) cube([2.6, 3.8, 0.8], center = true);
                }
                translate([0, 4.6, 2.05])
                    rotate([-90, 0, 0])
                        rotate([0, 0, 22.5]) {
                            difference() {
                                union() {
                                    // Reinforced thermal sleeve barrel base
                                    cylinder(h = 4.6, r1 = 1.52, r2 = 1.38, $fn = 8);
                                    // Long crisp 105mm-style light cannon tube
                                    translate([0, 0, 4.4])
                                        cylinder(h = 5.4, r1 = 1.28, r2 = 1.20, $fn = 8);
                                    // Chunky pepperpot / octagonal muzzle brake
                                    translate([0, 0, 9.0])
                                        cylinder(h = 1.8, r1 = 1.65, r2 = 1.55, $fn = 8);
                                }
                                // Shallow muzzle bore
                                translate([0, 0, 9.9])
                                    cylinder(h = 1.1, r = 0.72, $fn = 18);
                            }
                        }
            }
        }
    }
}

// Wheel-well clearance cutters (carves crisp arched wheel pockets in split_body so all 8 tires fit smoothly!)
module lt_wheel_well_cutters() {
    clr_r = LT_WHEEL_R + LT_FIT_CLEAR + 0.15;
    clr_w = LT_WHEEL_W + 2 * LT_FIT_CLEAR + 0.40;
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
    entry_c  = 0.30;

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
                    cube([LT_WHEEL_X * 2, 2.2, LT_CRADLE_H - chamfer], center = true);
                translate([0, iy, LT_CRADLE_H - 0.01])
                    cube([LT_WHEEL_X * 2, 2.2 - 2 * chamfer, 0.02], center = true);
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
