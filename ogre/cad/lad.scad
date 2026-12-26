// Baseless Light Artillery Drone — LAD "Tri-Petal Lotus" (2/8 D1 M0, 1 AU, Size 1)
// Compact hexagonal stealth-canister pop-up artillery emplacement (~24.7 x 27.6 x 16.9 mm
// post-scale) with 3 flared armored hatch doors reinforced externally by central hydraulic-ram
// buttress keys running all the way down to z=0 for bulletproof PLA FDM durability.
// Gold autonomous turret sits on a +1.0 mm cylindrical bearing collar inside the silo well,
// featuring a beveled 30-deg pivoting armored box mantlet + side axle pins, 30-deg main cannon
// with a plain cylindrical coaxial sighting rifle fused continuously along its upper-left flank,
// low notched hexagonal roof sensor puck, right optical rangefinder blister, left autoloader
// cheek, and rear powerpack cooling louvers.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"        : Single-piece manifold model on z=0 (default)
//   - "split_base"  : Gray hexagonal canister + 3 hydraulic-ram reinforced hatch doors +
//                     chamfered D-keyed center alignment peg (100% support-free on z=0)
//   - "split_gun"   : Gold turret on +1.0 mm cylindrical collar + armored box mantlet +
//                     fused sighting rifle + hex sensor puck, flat on z=0 with D-keyed socket
//   - "assembled"   : Two-color assembled preview (gold turret + gray canister)
//   - "exploded"    : Two-color exploded assembly preview
//   - "print_plate" : Both split parts flat on z=0 in print orientation

include <dimensions.scad>

$fn = 48;

PART = "full"; // "full" | "split_base" | "split_gun" | "assembled" | "exploded" | "print_plate"

// --- LAD Scale & Interface Constants (pre-scale) ---
LAD_SCALE      = ARMOR_SCALE * 1.10; // 1.045 (+10% over baseline ARMOR_SCALE -> ~24.7 x 27.6 x 16.9 mm)
LAD_CAN_R_BOT  = 11.4;               // Hex canister lower circumradius
LAD_CAN_R_TOP  = 10.2;               // Hex canister upper circumradius
LAD_BASE_H     = 4.6;                // Hex canister rim height
LAD_WELL_Z     = 3.8;                // Recessed turret well floor height
LAD_WELL_R     = 7.35;               // Recessed turret well radius
LAD_COLLAR_H   = 1.0 / LAD_SCALE;    // Exact +1.0 mm post-scale cylindrical collar beneath dome
LAD_FIT_CLEAR  = 0.20 / LAD_SCALE;   // 0.20 mm post-scale per-side glue clearance
LAD_PEG_R      = 3.4;                // D-keyed center alignment peg radius (Ø7.11 mm post-scale)
LAD_PEG_H      = 2.0;                // D-keyed center alignment peg height above well floor
LAD_PEG_FLAT_Y = 2.5;                // Front (+Y) D-key flat on peg for automatic forward alignment
LAD_GUN_ELEV   = 30;                 // Elevated light artillery barrel angle (deg)

// 2D D-keyed peg cross-section (flat front +Y face locks turret facing open +Y firing lane)
module lad_peg_profile_2d(r = LAD_PEG_R, flat_y = LAD_PEG_FLAT_Y) {
    intersection() {
        circle(r = r);
        translate([0, flat_y - r - 1])
            square([r * 2 + 2, (r + 1) * 2], center = true);
    }
}

// Paired main artillery barrel (with 0.6 mm shallow recessed bore) + plain cylindrical coaxial
// sighting rifle fused continuously along its upper-left flank (~2/3 main barrel length, no bore).
module lad_barrel_raw(len = 11.6, r_base = 1.85, r_tip = 1.38) {
    bore_d = 0.6 / LAD_SCALE; // Exact 0.60 mm post-scale muzzle bore depth
    rotate([-90, 0, 0])
        union() {
            // Main artillery barrel with shallow 0.6 mm recessed bore
            difference() {
                union() {
                    // Breech collar
                    cylinder(h = 3.2, r1 = r_base + 0.40, r2 = r_base + 0.15);
                    // Main tapered barrel tube
                    translate([0, 0, 2.8])
                        cylinder(h = len - 2.8, r1 = r_base, r2 = r_tip);
                    // Chunky octagonal muzzle brake (FDM-safe wall thickness)
                    translate([0, 0, len - 2.4])
                        cylinder(h = 2.6, r = r_tip + 0.52, $fn = 8);
                }
                // Shallow 0.60 mm (post-scale) recessed cannon bore from muzzle face (len + 0.2)
                translate([0, 0, len + 0.2 - bore_d])
                    cylinder(h = bore_d + 0.5, r = r_tip - 0.52);
            }

            // Plain cylindrical sighting rifle: above (+Z -> local -Y after rotate([-90,0,0]))
            // and slightly left (-X), fused along ~2/3 of the main barrel (clears muzzle brake)
            translate([-1.40, -1.55, 0.0])
                cylinder(h = 8.50, r = 0.98, $fn = 24);
        }
}

// Reinforced flared armor hatch door + external central hydraulic-ram buttress key
// Local frame: +Y is outward normal of the hex flat face, z=0 is build plate.
module lad_reinforced_door_raw() {
    w_base = 8.2;
    w_tip  = 5.6;
    len    = 4.2;
    thick  = 2.3;
    tilt   = 28; // Gentle 28-deg flare -> 100% support-free in PLA

    union() {
        // 1. Thick beveled armor door plate rooted deeply into the canister upper rim
        translate([0, 8.65, LAD_BASE_H - 0.35]) {
            // Beefy hinge knuckle bar spanning the rim seam
            rotate([0, 90, 0])
                cylinder(h = w_base * 0.78, r = 1.25, center = true, $fn = 16);

            // Solid flared hatch petal
            rotate([-tilt, 0, 0])
                hull() {
                    translate([0, -0.1, 0.5])
                        cube([w_base, thick, 1.4], center = true);
                    translate([0, 0, len * 0.58])
                        cube([w_base * 0.88, thick * 0.94, 1.4], center = true);
                    translate([0, -0.15, len])
                        cube([w_tip, thick * 0.78, 1.0], center = true);
                }
        }

        // 2. External central hydraulic-ram actuator key / buttress (z=0 -> door back!)
        // Lower armored actuator foot & cylinder housing seated flat on z=0
        hull() {
            translate([0, 10.4, 0.7])
                cube([3.2, 3.2, 1.4], center = true);
            translate([0, 10.2, 3.4])
                cube([2.8, 2.8, 1.6], center = true);
            // Embedded into canister wall so there is zero gap
            translate([0, 8.6, 2.1])
                cube([3.2, 1.8, 4.2], center = true);
        }

        // Cylindrical hydraulic actuator collar detail at mid-height
        translate([0, 10.75, 4.0])
            rotate([14, 0, 0])
                cylinder(h = 1.2, r = 1.35, center = true, $fn = 16);

        // Stepped upper hydraulic piston ram + clevis key biting solidly into the door back
        hull() {
            translate([0, 10.1, 4.1])
                cube([2.2, 2.6, 1.4], center = true);
            translate([0, 10.4, 6.7])
                cube([2.4, 2.0, 1.4], center = true);
            translate([0, 9.6, 5.7])
                cube([2.2, 1.6, 2.4], center = true);
        }

        // Crisp upper clevis cap / key lug on the outside back of the door
        translate([0, 11.15, 6.65])
            rotate([-tilt, 0, 0])
                cube([2.8, 1.1, 1.7], center = true);
    }
}

// Complete gray hexagonal canister base + 3 hydraulic-ram reinforced doors (pre-scale)
module lad_base_raw() {
    union() {
        difference() {
            union() {
                // Main tapered hexagonal armored canister
                cylinder(h = LAD_BASE_H, r1 = LAD_CAN_R_BOT, r2 = LAD_CAN_R_TOP, $fn = 6);
                // Crisp stepped bottom plinth rim flat on z=0
                cylinder(h = 1.0, r = LAD_CAN_R_BOT + 0.4, $fn = 6);
            }
            // Central recessed turret well (floor at z = LAD_WELL_Z)
            translate([0, 0, LAD_WELL_Z])
                cylinder(h = LAD_BASE_H - LAD_WELL_Z + 0.6, r = LAD_WELL_R);

            // Recessed cargo/tie-down vent niches on the 3 non-door hex faces (0, 120, 240 deg)
            for (a = [0, 120, 240]) {
                rotate([0, 0, a])
                    translate([0, (LAD_CAN_R_BOT + LAD_CAN_R_TOP) / 2 * 0.866 - 0.55, LAD_BASE_H * 0.50])
                        cube([4.8, 1.5, 2.0], center = true);
            }
        }

        // 3 hydraulic-ram reinforced hatch doors at 60, 180, 300 deg (leaving +Y front lane open!)
        for (a = [60, 180, 300]) {
            rotate([0, 0, a])
                lad_reinforced_door_raw();
        }
    }
}

// Gold autonomous turret (Option B: +1.0 mm cylindrical collar + Armored Box Mantlet + Hex Sensor Puck)
// Flat underside seated at local z = 0!
module lad_turret_raw() {
    intersection() {
        union() {
            // 1. Crisp +1.0 mm post-scale cylindrical bearing collar beneath the faceted dome
            cylinder(h = LAD_COLLAR_H + 0.35, r1 = 6.35, r2 = 6.25, $fn = 48);

            // 2. Faceted 12-sided armored drone turret dome sitting atop the collar
            translate([0, 0, LAD_COLLAR_H]) {
                difference() {
                    hull() {
                        cylinder(h = 0.55, r1 = 6.35, r2 = 6.75, $fn = 12);
                        translate([0, 0, 0.55])
                            cylinder(h = 2.95, r = 6.75, $fn = 12);
                        // Flat top roof positioned aft so front mantlet bay stays cleanly separated
                        translate([0, -1.25, 4.95])
                            cylinder(h = 1.05, r = 4.85, $fn = 12);
                    }
                    // Upper front mantlet reveal pocket ONLY (floor raised to z=2.85, back at y=3.60)
                    // Keeps the lower front solid beneath the breech, mantlet, and axle pins so zero
                    // supports are needed inside the bay and >=2.2 mm wall seals off the D-keyed socket.
                    translate([-0.15, 5.90, 4.95])
                        cube([6.2, 4.6, 4.2], center = true);

                    // Unmanned powerpack cooling louvers recessed across the rear wall
                    for (rx = [-1.9, 0, 1.9]) {
                        translate([rx, -5.75, 3.25])
                            cube([0.95, 2.0, 2.2], center = true);
                    }
                }

                // 3. Right-side optical rangefinder blister with recessed dark lens (clear of doors)
                translate([5.30, 0.15, 2.75]) {
                    difference() {
                        hull() {
                            rotate([-90, 0, 0])
                                cylinder(h = 3.4, r = 1.65, center = true, $fn = 20);
                            translate([-1.2, 0, -1.65])
                                cube([2.0, 3.1, 1.0], center = true);
                        }
                        translate([0, 1.25, 0])
                            rotate([-90, 0, 0])
                                cylinder(h = 1.1, r = 1.0, $fn = 20);
                    }
                }

                // 4. Left-side compact autoloader bustle cheek (chamfered 45-deg lower underside)
                hull() {
                    translate([-5.45, -1.0, 2.35])
                        cube([2.2, 4.6, 2.8], center = true);
                    translate([-4.55, -1.0, 0.6])
                        cube([1.6, 4.0, 1.0], center = true);
                }

                // 5. Pivoting Armored Box Mantlet Bearing + Side Axle Pins + Paired Barrels (30 deg)
                translate([0.2, 3.25, 2.5])
                    rotate([LAD_GUN_ELEV, 0, 0]) {
                        // Beveled armored mantlet adapter cleanly cradling main gun & sighting rifle
                        hull() {
                            translate([-0.35, 1.3, 0.55])
                                cube([5.0, 3.2, 4.1], center = true);
                            translate([-0.35, 3.4, 0.55])
                                cube([4.2, 1.1, 3.4], center = true);
                        }
                        // Side trunnion pivot axle pins bridging cleanly into the bay walls
                        translate([-0.35, 0.8, 0.15])
                            rotate([0, 90, 0])
                                cylinder(h = 7.4, r = 1.15, center = true, $fn = 16);

                        // Main artillery cannon + fused plain-cylinder sighting rifle
                        lad_barrel_raw(len = 11.6);
                    }

                // 5b. Solid armored lower breech cradle bridging dome front up into mantlet & breech underside
                // Closes all under-breech/under-mantlet gaps cleanly at <=25 deg overhang so zero supports
                // are needed inside the turret bay and >=3.6 mm solid PLA seals off the D-keyed spindle socket.
                hull() {
                    // Lower seat anchored cleanly inside the solid lower dome front (flush with dome facets)
                    translate([-0.15, 5.05, 1.05])
                        cube([4.6, 2.2, 1.1], center = true);
                    // Rear mantlet underside lock (slightly inset 0.04 mm/side to avoid coplanar CGAL faces)
                    translate([0.2, 3.25, 2.5])
                        rotate([LAD_GUN_ELEV, 0, 0])
                            translate([-0.35, 1.3, -1.15])
                                cube([4.92, 2.8, 0.7], center = true);
                    // Breech collar underside lock (engulfs lower breech lip with zero jut-out)
                    translate([0.2, 3.25, 2.5])
                        rotate([LAD_GUN_ELEV, 0, 0])
                            translate([-0.35, 2.95, -1.45])
                                cube([4.12, 0.7, 1.15], center = true);
                    // Clean tie-in to front mantlet underside (inset to avoid coplanar CGAL faces)
                    translate([0.2, 3.25, 2.5])
                        rotate([LAD_GUN_ELEV, 0, 0])
                            translate([-0.35, 3.35, -0.85])
                                cube([4.12, 1.0, 0.5], center = true);
                }

                // 6. Simple Unmanned Top Greebly: Low Beveled Hexagonal Sensor Puck with Front Notch
                translate([0, -1.45, 5.95])
                    difference() {
                        cylinder(h = 1.15, r1 = 3.05, r2 = 2.55, $fn = 6);
                        translate([0, 2.25, 0.55])
                            cube([2.0, 1.4, 0.85], center = true);
                    }
            }
        }

        // Clean z >= 0 trim so underside is 100% flat for gluing & bed adhesion
        translate([0, 0, 25])
            cube([60, 60, 50], center = true);
    }
}

// --- Full One-Piece Model (scaled, flat on z=0) ---
module lad_full() {
    scale([LAD_SCALE, LAD_SCALE, LAD_SCALE]) {
        union() {
            lad_base_raw();
            // Seat turret 0.2 mm into well floor for guaranteed single-shell boolean union
            translate([0, 0, LAD_WELL_Z - 0.2])
                lad_turret_raw();
        }
    }
}

// --- Two-Color Split Part 1: Gray Base + Hydraulic Doors + D-Keyed Peg (support-free on z=0) ---
module lad_split_base() {
    c = 0.45; // Top lead-in chamfer on peg
    scale([LAD_SCALE, LAD_SCALE, LAD_SCALE]) {
        union() {
            lad_base_raw();
            // Straight D-keyed alignment peg rising from well floor
            translate([0, 0, LAD_WELL_Z - 0.2])
                linear_extrude(height = LAD_PEG_H - c + 0.2)
                    lad_peg_profile_2d();
            // Chamfered peg lead-in cap
            hull() {
                translate([0, 0, LAD_WELL_Z + LAD_PEG_H - c - 0.01])
                    linear_extrude(height = 0.02)
                        lad_peg_profile_2d();
                translate([0, 0, LAD_WELL_Z + LAD_PEG_H])
                    linear_extrude(height = 0.02)
                        lad_peg_profile_2d(r = LAD_PEG_R - c, flat_y = LAD_PEG_FLAT_Y - c);
            }
        }
    }
}

// --- Two-Color Split Part 2: Gold Turret + Self-Supporting D-Keyed Socket (flat on z=0) ---
module lad_split_gun_print() {
    hole_r  = LAD_PEG_R + LAD_FIT_CLEAR;
    hole_fy = LAD_PEG_FLAT_Y + LAD_FIT_CLEAR;
    hole_h  = LAD_PEG_H + 0.35 / LAD_SCALE; // Extra vertical glue clearance
    entry_c = 0.35;

    scale([LAD_SCALE, LAD_SCALE, LAD_SCALE]) {
        difference() {
            lad_turret_raw();

            // Self-supporting D-keyed blind alignment socket (45-deg peaked ceiling -> zero supports)
            union() {
                // Entry chamfer
                hull() {
                    translate([0, 0, -0.05])
                        linear_extrude(height = 0.02)
                            lad_peg_profile_2d(r = hole_r + entry_c, flat_y = hole_fy + entry_c);
                    translate([0, 0, entry_c])
                        linear_extrude(height = 0.02)
                            lad_peg_profile_2d(r = hole_r, flat_y = hole_fy);
                }
                // Straight socket wall
                linear_extrude(height = hole_h)
                    lad_peg_profile_2d(r = hole_r, flat_y = hole_fy);
                // 45-deg tapered self-supporting cone roof (peaks at ~4.92 mm << 6.96 mm dome roof)
                hull() {
                    translate([0, 0, hole_h - 0.01])
                        linear_extrude(height = 0.02)
                            lad_peg_profile_2d(r = hole_r, flat_y = hole_fy);
                    translate([0, 0, hole_h + hole_r * 0.72])
                        cylinder(h = 0.02, r = 0.05);
                }
            }
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    lad_full();
} else if (PART == "split_base") {
    lad_split_base();
} else if (PART == "split_gun") {
    lad_split_gun_print();
} else if (PART == "assembled") {
    color(PREVIEW_GRAY) lad_split_base();
    translate([0, 0, LAD_WELL_Z * LAD_SCALE + 0.02])
        color(PREVIEW_GOLD) lad_split_gun_print();
} else if (PART == "exploded") {
    color(PREVIEW_GRAY) lad_split_base();
    translate([0, 0, LAD_WELL_Z * LAD_SCALE + 9.0])
        color(PREVIEW_GOLD) lad_split_gun_print();
} else if (PART == "print_plate") {
    translate([-15, 0, 0])
        color(PREVIEW_GRAY) lad_split_base();
    translate([15, 0, 0])
        color(PREVIEW_GOLD) lad_split_gun_print();
}
