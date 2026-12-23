// Baseless Light Tank (LT: 2/2 D2 M3, 0.5 AU) — 6x6 Wheeled Armored Gun Carrier Edition
// Deliberately distinct from tracked Heavy & Superheavy Tanks: compact 6x6 rugged wheeled armored
// gun carrier (~16.3 x 23.5 x 11.7 mm post-scale) inspired by the AMX-10 RC / ERC-90 / Stryker MGS.
// Features 3 oversized weighted tires per side (~Ø5.97 mm, protruding ~1.8 mm past the sleek narrow
// gold boat-nose hull), recessed wheel hubs, and a low-profile rear-mid MGS gun turret
// with rear autoloader bustle and chunky octagonal light railgun.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Gold armored hull + narrow fenders + MGS turret & gun (z=0)
//   - "split_wheels" : Gray 6x6 chunky tires & hubs joined by flat under-hull axle cradle (z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray wheels)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_wheels" | "assembled" | "exploded" | "print_plate"

// Shared 6x6 Wheeled Light Tank dimensions (pre-scale)
LT_HULL_LEN     = 21.1;
LT_HULL_CHINE_X = 6.55;  // Sleek narrow gold chassis chine half-width (~12.6 mm wide post-scale)
LT_WHEEL_R      = 3.14;  // Ø6.28 mm pre-scale (~Ø5.97 mm post-scale oversized off-road tires, +10%)
LT_WHEEL_W      = 3.55;  // Beefy wide tire tread (~3.37 mm post-scale)
LT_WHEEL_X      = 6.80;  // Wheel centerline X -> outer width 17.15 mm (~16.29 mm post-scale; sticks out ~1.83 mm/side!)
LT_WHEEL_ZC     = 2.40;  // Dipped deeper into z=0 (flat bottomed weighted tire stance + rock-solid bed adhesion!)
LT_WHEEL_YS     = [-7.05, 0.00, 7.05]; // 3 evenly spaced axles (6x6, 7.05 mm pitch -> crisp 0.73 mm gaps!)
LT_DECK_Z       = 6.95;  // Upper hull deck height clearing enlarged Ø6.28 mm tires

// Split-assembly tolerances (pre-scale so post-scale is exact)
LT_FIT_CLEAR    = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY clearance per side
LT_Z_CLEAR      = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside cradle ceiling
LT_SPLIT_X      = 4.65;               // Inner vertical clearance plane between hull belly and tires
LT_CRADLE_Y1    = -6.70;              // Rear edge of flat under-hull 6x6 axle cradle (12.73 mm post-scale -> wide ~1.9 mm gold feet!)
LT_CRADLE_Y2    =  6.70;              // Front edge of flat under-hull 6x6 axle cradle
LT_CRADLE_H     =  2.69;              // Flat cradle thickness on z=0 (~2.56 mm post-scale, +0.40 mm thicker!)

// Single chunky military tire with beveled recessed rim dish & ~40-deg beveled hubcap (zero floating islands!)
module lt_wheel(side = 1) {
    dish_d = 0.76; // Recessed wheel dish depth
    z_out  = LT_WHEEL_W / 2;
    z_back = z_out - dish_d;

    intersection() {
        translate([side * LT_WHEEL_X, 0, LT_WHEEL_ZC])
            rotate([0, 90, 0])
                // Mirror canonical +Z outward wheel geometry for side = -1 so left & right hubcaps
                // both taper identically outward (zero inverted cones / floating slicer islands!)
                mirror([0, 0, side < 0 ? 1 : 0]) {
                    difference() {
                        // Beveled heavy off-road tire body
                        union() {
                            cylinder(h = LT_WHEEL_W - 0.70, r = LT_WHEEL_R, center = true, $fn = 32);
                            translate([0, 0, (LT_WHEEL_W - 0.70)/2])
                                cylinder(h = 0.35, r1 = LT_WHEEL_R, r2 = LT_WHEEL_R - 0.35, $fn = 32);
                            translate([0, 0, -(LT_WHEEL_W - 0.70)/2 - 0.35])
                                cylinder(h = 0.35, r1 = LT_WHEEL_R - 0.35, r2 = LT_WHEEL_R, $fn = 32);
                        }
                        // Conically beveled recessed wheel rim dish on outer (+Z) face
                        translate([0, 0, z_back])
                            cylinder(h = dish_d + 0.12, r1 = 1.55, r2 = 1.88, $fn = 24);
                    }
                    // Self-supporting ~40-deg beveled central armored hubcap (r1=1.15 -> r2=0.60 over 0.66 mm)
                    // Anchored 0.15 mm deep into solid dish wall so every slice layer connects cleanly!
                    translate([0, 0, z_back - 0.15])
                        cylinder(h = 0.15, r = 1.15, $fn = 18);
                    translate([0, 0, z_back])
                        cylinder(h = 0.66, r1 = 1.15, r2 = 0.60, $fn = 18);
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

// Compact 6x6 boat-nose hull + narrow flared fenders (leaving enlarged wheels exposed) + MGS turret
module lt_stryker_body_raw(trim_wheel_wells = false) {
    hull_len = LT_HULL_LEN;
    deck_z   = LT_DECK_Z;
    belly_x  = trim_wheel_wells ? (LT_SPLIT_X - LT_FIT_CLEAR) : (LT_SPLIT_X + 0.35);

    union() {
        // 1. Central Armored V-Hull Chassis with bold ~30-deg front prow & ~25-deg rear stern overhang tilt!
        //    Lower belly tucks inboard of front/rear tires on z=0, then angles aggressively outward
        //    over the front & rear wheels to a sharp boat-nose chine and long sloped upper glacis.
        hull() {
            // Lower central keel / front & rear boat skids (flat on z=0, tucked inside ±10.19 mm tires!)
            translate([0,  0.025, 0.25])
                cube([belly_x * 2, 18.35, 0.5], center = true);  // y = -9.15..+9.20
            // Mid narrow armored side walls following the tilted prow & stern line (z = 2.65)
            translate([0,  0.175, 2.65])
                cube([belly_x * 2, 20.85, 0.9], center = true);  // y = -10.25..+10.60
            // Sharp cantilevered wedge prow & angled stern chine overhanging front/rear wheels (z = 5.70)
            translate([0,  0.40, 5.70])
                cube([LT_HULL_CHINE_X * 2, 23.90, 0.85], center = true); // y = -11.55..+12.35
            // Sleek sloped upper armored roof deck (long sloped front glacis & rear deck!)
            translate([0, -0.55, deck_z - 0.40])
                cube([LT_HULL_CHINE_X * 2 - 2.0, 16.90, 0.80], center = true); // y = -9.00..+7.90
        }

        // Crisp narrow armored fender eyebrow strips (tucked neatly inside the sharp prow & stern!)
        for (side = [-1, 1]) {
            hull() {
                translate([side * (LT_HULL_CHINE_X - 0.65), 0.20, 5.90])
                    cube([1.5, 20.2, 0.80], center = true);
                translate([side * (LT_HULL_CHINE_X - 1.15), -0.30, deck_z - 0.40])
                    cube([1.3, 16.2, 0.80], center = true);
            }
        }

        // Front-left armored driver's periscope hatch & front-right engine louver hood
        translate([-2.2, 5.60, deck_z + 0.10])
            hull() {
                cube([3.2, 3.4, 1.5], center = true);
                translate([0, -0.25, 0.95]) cube([2.3, 2.3, 0.75], center = true);
            }
        translate([2.2, 5.50, deck_z - 0.10])
            for (dy = [-1.1, 0.1, 1.3])
                translate([0, dy, 0])
                    cube([3.0, 0.85, 1.5], center = true);

        // Rear armored squad/maintenance hatch angled flush with the tilted stern overhang
        translate([0, -10.65, 4.35])
            rotate([24, 0, 0])
                cube([5.8, 1.4, 2.4], center = true);

        // 2. Compact Low-Profile Recon Gun Turret (proportioned for 6x6 hull)
        translate([0, -1.35, deck_z - 0.25]) {
            // Low wide armored turret ring collar seated solidly into deck
            cylinder(h = 1.0, r = 4.0);

            translate([0, 0, 0.85]) {
                // Sleek narrow angular turret base + offset commander/gunner cupola shoulder
                hull() {
                    translate([0, -0.5, 0.65]) cube([8.3, 6.5, 1.3], center = true);
                    translate([0,  2.8, 1.0])  cube([4.7, 2.5, 1.8], center = true);
                    translate([0, -0.5, 3.1])  cube([5.7, 5.9, 1.3], center = true);
                    translate([0,  2.35, 2.9]) cube([3.7, 2.3, 1.1], center = true);
                }
                // Compact overhanging rear autoloader ammo bustle (balanced for 6x6 hull)
                hull() {
                    translate([0, -3.1, 0.1])  cube([4.9, 2.1, 0.8], center = true);
                    translate([0, -4.65, 2.2]) cube([5.3, 3.2, 2.4], center = true);
                    translate([0, -6.25, 2.5]) cube([4.3, 1.6, 1.9], center = true);
                }
                // Compact low commander hatch & panoramic CITV recon optics pod
                translate([-1.45, -1.0, 3.4])
                    cylinder(h = 1.4, r1 = 1.48, r2 = 1.22, $fn = 20);
                translate([1.65, 0.55, 3.6])
                    cube([1.55, 1.9, 1.4], center = true);

                // 3. Overhead Gun Pod & Punchy Octagonal Light Railgun (Ø >= 2.28 mm post-scale!)
                //    Breech block seated cleanly down into hull deck (zero trapped gap!)
                translate([0, 3.2, 1.1])
                    cube([3.5, 3.0, 3.8], center = true);
                hull() {
                    translate([0, 3.55, 1.0]) cube([2.9, 2.5, 3.2], center = true);
                    translate([0, 6.75, 1.2]) cube([2.0, 2.8, 1.2], center = true);
                    translate([0, 4.85, -0.4]) cube([2.5, 3.6, 0.8], center = true);
                }
                translate([0, 4.10, 2.05])
                    rotate([-90, 0, 0])
                        rotate([0, 0, 22.5]) {
                            difference() {
                                union() {
                                    // Reinforced thermal sleeve barrel base
                                    cylinder(h = 4.2, r1 = 1.50, r2 = 1.36, $fn = 8);
                                    // Crisp octagonal light cannon tube
                                    translate([0, 0, 4.0])
                                        cylinder(h = 4.9, r1 = 1.28, r2 = 1.20, $fn = 8);
                                    // Chunky octagonal muzzle brake
                                    translate([0, 0, 8.4])
                                        cylinder(h = 1.8, r1 = 1.65, r2 = 1.55, $fn = 8);
                                }
                                // Shallow muzzle bore
                                translate([0, 0, 9.3])
                                    cylinder(h = 1.1, r = 0.72, $fn = 18);
                            }
                        }
            }
        }
    }
}

// Wheel-well clearance cutters (carves crisp arched wheel pockets in split_body so all 6 tires fit smoothly!)
module lt_wheel_well_cutters() {
    clr_r = LT_WHEEL_R + LT_FIT_CLEAR + 0.12;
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

// Split Wheels: all 6 gray rugged tires & hubs fused solidly along the full length of a wide
// flat bed-seated under-hull chassis slab (support-free on z=0, zero skinny axle tabs!)
module lt_split_wheels() {
    cradle_yc  = (LT_CRADLE_Y1 + LT_CRADLE_Y2) / 2;
    cradle_len = LT_CRADLE_Y2 - LT_CRADLE_Y1;
    chamfer    = 0.30;
    // Extend the solid gray base slab cleanly past the inner tire bevels (±5.375 mm) into the
    // full cylindrical core of all 6 tires (±5.85 mm) while staying recessed ~2.7 mm inboard
    // of the outer tire faces so the 6 tires keep crisp visual separation gaps!
    base_half_x = LT_WHEEL_X - LT_WHEEL_W / 2 + 0.85; // 5.875 mm pre-scale

    scale(ARMOR_SCALE)
    union() {
        // All 6 chunky tires with recessed hubs
        lt_all_wheels_raw(include_axles = false);

        // Full-length solid flat-on-z=0 gray chassis slab fusing continuously with all 6 tires
        hull() {
            translate([0, cradle_yc, (LT_CRADLE_H - chamfer) / 2])
                cube([base_half_x * 2, cradle_len, LT_CRADLE_H - chamfer], center = true);
            translate([0, cradle_yc, LT_CRADLE_H - 0.01])
                cube([base_half_x * 2 - 2 * chamfer, cradle_len - 2 * chamfer, 0.02], center = true);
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
