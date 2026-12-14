// Baseless Howitzer (6/8 D1 M0) — Supports-Unlocked Heroic Edition
// Increased circular armored emplacement diameter (+2 mm -> 31.0 mm diameter!),
// taller pedestal & overhanging armored gun shield, menacing ~25-deg FREE-FLOATING
// heavy siege artillery barrel with twin hydraulic recoil cylinders underneath!
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"        : Original one-piece model (default, unchanged)
//   - "split_base"  : Unbroken circular emplacement base ring + continuous rear half-ring
//                     blast shield with D-keyed center alignment peg (100% support-free)
//   - "split_gun"   : Core gun piece (pedestal + original-profile feet truncated cleanly
//                     inside the unbroken rear half-ring + turret + 30-deg siege barrel),
//                     flat on z=0 with self-supporting D-keyed underside alignment socket
//   - "assembled"   : Two-color assembled preview (gold gun + gray base)
//   - "exploded"    : Two-color exploded assembly preview
//   - "print_plate" : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 48;

PART = "full"; // "full" | "split_base" | "split_gun" | "assembled" | "exploded" | "print_plate"

HWZ_PAD_R        = 15.5;  // 31.0 mm diameter (pre-scale)
HWZ_PAD_H        = 4.2;   // Emplacement base height (pre-scale)
HWZ_FIT_CLEAR    = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale per-side glue clearance
HWZ_PEG_R        = 3.6;   // Center alignment peg radius (pre-scale -> Ø6.84 mm post-scale)
HWZ_PEG_H        = 2.0;   // Center alignment peg height above base top (pre-scale)
HWZ_PEG_FLAT_Y   = 2.8;   // Front (+Y) D-key flat on center peg for automatic forward alignment
HWZ_SPLIT_ELEV   = 30;    // Split gun elevation (+5 deg steeper than 25-deg one-piece model)

// Circular emplacement base pad only (pre-scale)
module howitzer_pad_raw() {
    pad_r = HWZ_PAD_R;
    pad_h = HWZ_PAD_H;

    // 1. Monumental 31 mm Circular Armored Emplacement Base
    difference() {
        cylinder(h = pad_h, r1 = pad_r, r2 = pad_r - 1.2);

        // Clean concentric armor ring groove
        translate([0, 0, pad_h - 0.8])
            difference() {
                cylinder(h = 1.0, r = 11.0);
                cylinder(h = 1.0, r = 9.8);
            }
    }
}

// Tall stepped armored rear blast shield apron / half-ring (pre-scale)
module howitzer_rear_shield_raw() {
    pad_r = HWZ_PAD_R;
    pad_h = HWZ_PAD_H;

    intersection() {
        translate([0, 0, pad_h - 0.1])
            difference() {
                cylinder(h = 3.0, r1 = pad_r - 1.2, r2 = pad_r - 2.0);
                cylinder(h = 3.4, r = 10.4);
            }
        rotate([0, 0, 180])
            translate([0, 6.4, pad_h + 1.4])
                cube([27.0, 19.0, 6.4], center = true);
    }
}

// Emplacement circular base + rear half-ring blast shield (pre-scale)
module howitzer_base_raw() {
    union() {
        howitzer_pad_raw();
        howitzer_rear_shield_raw();
    }
}

// 2D D-keyed peg cross-section (round with flat front +Y face so gun always points forward)
module howitzer_peg_profile_2d(r = HWZ_PEG_R, flat_y = HWZ_PEG_FLAT_Y) {
    intersection() {
        circle(r = r);
        translate([0, flat_y - r - 1])
            square([r * 2 + 2, (r + 1) * 2], center = true);
    }
}

// Core gun assembly: pedestal + 4 buttresses + overhanging turret + siege barrel (pre-scale)
module howitzer_gun_raw(flat_buttresses = false, foot_x = 10.6, foot_len = 2.8, gun_elev = 25) {
    pad_h = HWZ_PAD_H;

    union() {
        // 2. Heavy Armored Turret Pedestal & 4 Exaggerated Stabilizer Buttresses
        translate([0, 0, pad_h - 0.1]) {
            cylinder(h = 4.0, r1 = 8.2, r2 = 7.4);
            // Crisp recessed turret ring neck (shortened 1.0 mm to seat turret lower)
            translate([0, 0, 3.8])
                cylinder(h = 0.8, r = 6.2);

            // 4 chunky radial stabilizer/recoil buttresses
            for (a = [0, 90, 180, 270]) {
                rotate([0, 0, a])
                    hull() {
                        if (flat_buttresses) {
                            translate([5.6, 0, 2.35])
                                cube([3.8, 3.0, 4.5], center = true);
                        } else {
                            translate([5.6, 0, 2.4])
                                cube([3.8, 3.0, 4.4], center = true);
                        }
                        translate([foot_x, 0, 1.0])
                            cube([foot_len, 2.4, 1.8], center = true);
                    }
            }
        }

        // 3. Overhanging Armored Siege Breech & Gun-Shield Turret Housing (lowered 1.0 mm)
        translate([0, -1.0, pad_h + 4.4]) {
            // Heavy armored breech housing with rear counterweight overhang!
            hull() {
                translate([0, -1.2, 2.6]) cube([8.6, 9.6, 5.2], center = true);
                translate([0, -1.8, 5.8]) cube([7.0, 7.8, 2.2], center = true);
                translate([0, -7.2, 3.4]) cube([6.8, 3.6, 4.2], center = true);
            }
            // Wide sloped overhanging armored front gun-shield wings!
            for (sx = [-5.0, 5.0]) {
                hull() {
                    translate([sx, 1.6, 3.4]) cube([2.2, 5.8, 6.6], center = true);
                    translate([sx * 1.15, 3.6, 4.2]) cube([1.8, 2.4, 5.8], center = true);
                }
            }
        }

        // 4. Menacing FREE-FLOATING Siege Artillery Barrel + Twin Recoil Cylinders (lowered 1.0 mm)
        translate([0, -0.4, pad_h + 8.2]) {
            rotate([gun_elev, 0, 0]) {
                rotate([-90, 0, 0]) {
                    // Barrel rotated 22.5 deg (1/16 rev) around axis so octagonal muzzle brake sits flat-top/bottom!
                    rotate([0, 0, 22.5]) {
                        difference() {
                            union() {
                                // Massive armored barrel jacket (5.2 mm across!)
                                cylinder(h = 9.2, r1 = 2.6, r2 = 2.35, $fn = 12);
                                // Extended heavy siege cannon tube (3.8 mm across!)
                                translate([0, 0, 9.0])
                                    cylinder(h = 10.6, r1 = 2.0, r2 = 1.85, $fn = 12);
                                // Huge chunky octagonal muzzle brake (5.4 mm across!)
                                translate([0, 0, 18.0])
                                    cylinder(h = 2.8, r1 = 2.7, r2 = 2.5, $fn = 8);
                            }
                            // Shallow gun muzzle bore (~2.2 mm dia x 1.14 mm deep post-scale)
                            translate([0, 0, 19.6])
                                cylinder(h = 1.4, r = 1.15, $fn = 24);
                        }
                    }
                    // Twin exposed hydraulic recoil cylinders slung underneath the barrel!
                    for (rx = [-1.45, 1.45]) {
                        translate([rx, 2.1, 1.0])
                            cylinder(h = 11.4, r = 0.85, $fn = 10);
                    }
                }
            }
        }
    }
}

// Original one-piece Howitzer (unchanged geometry)
module howitzer() {
    scale(ARMOR_SCALE)
    union() {
        howitzer_base_raw();
        howitzer_gun_raw(flat_buttresses = false, foot_x = 10.6, foot_len = 2.8, gun_elev = 25);
    }
}

// Split Base: continuous unbroken circular emplacement ring + rear half-ring blast shield
// with chamfered D-keyed center alignment peg (100% support-free on z=0)
module howitzer_split_base() {
    pad_h   = HWZ_PAD_H;
    chamfer = 0.5;

    scale(ARMOR_SCALE)
    union() {
        howitzer_base_raw();

        // Chamfered D-keyed center alignment peg (locks gun facing forward, hidden inside pedestal)
        translate([0, 0, pad_h - 0.5])
            linear_extrude(height = HWZ_PEG_H + 0.5 - chamfer)
                howitzer_peg_profile_2d(r = HWZ_PEG_R, flat_y = HWZ_PEG_FLAT_Y);
        hull() {
            translate([0, 0, pad_h + HWZ_PEG_H - chamfer - 0.01])
                linear_extrude(height = 0.02)
                    howitzer_peg_profile_2d(r = HWZ_PEG_R, flat_y = HWZ_PEG_FLAT_Y);
            translate([0, 0, pad_h + HWZ_PEG_H - 0.01])
                linear_extrude(height = 0.02)
                    howitzer_peg_profile_2d(r = HWZ_PEG_R - chamfer, flat_y = HWZ_PEG_FLAT_Y - chamfer);
        }
    }
}

// Split Core Gun Piece in assembled position (bottom plane flush at z = HWZ_PAD_H * ARMOR_SCALE)
// Original-profile feet (front full length; side/rear feet truncated concentrically inside
// the continuous r=10.4 rear half-ring); barrel elevated +5 deg (30 deg)
module howitzer_split_gun_assembled() {
    pad_h   = HWZ_PAD_H;
    hole_r  = HWZ_PEG_R + HWZ_FIT_CLEAR;
    hole_fy = HWZ_PEG_FLAT_Y + HWZ_FIT_CLEAR;
    hole_h  = HWZ_PEG_H + 0.35; // Extra vertical headroom so peg never bottoms out early
    entry_c = 0.35;             // Anti-elephant's-foot chamfer at socket mouth

    scale(ARMOR_SCALE)
    difference() {
        // Trim cleanly at z = pad_h so pedestal and all 4 feet share one flat bottom plane
        intersection() {
            howitzer_gun_raw(
                flat_buttresses = true,
                foot_x          = 10.6,
                foot_len        = 2.8,
                gun_elev        = HWZ_SPLIT_ELEV
            );
            translate([0, 0, pad_h + 25])
                cube([60, 80, 50], center = true);
        }

        // Truncate only the 3 feet (left, right, rear) cleanly inside the continuous r=10.4 rear half-ring
        intersection() {
            translate([0, 0, pad_h - 0.5])
                difference() {
                    cylinder(h = 4.5, r = HWZ_PAD_R + 1.0);
                    cylinder(h = 4.9, r = 10.4 - HWZ_FIT_CLEAR);
                }
            translate([0, (3.1 + HWZ_FIT_CLEAR) - 15.0, pad_h + 1.8])
                cube([36.0, 30.0, 5.0], center = true);
        }

        // Self-supporting D-keyed blind alignment socket (45-deg tapered roof -> zero internal supports)
        union() {
            // Entry chamfer
            hull() {
                translate([0, 0, pad_h - 0.05])
                    linear_extrude(height = 0.02)
                        howitzer_peg_profile_2d(r = hole_r + entry_c, flat_y = hole_fy + entry_c);
                translate([0, 0, pad_h + entry_c])
                    linear_extrude(height = 0.02)
                        howitzer_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            }
            // Straight D-keyed socket wall
            translate([0, 0, pad_h])
                linear_extrude(height = hole_h)
                    howitzer_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            // Self-supporting 45-deg conical/tapered ceiling
            hull() {
                translate([0, 0, pad_h + hole_h - 0.01])
                    linear_extrude(height = 0.02)
                        howitzer_peg_profile_2d(r = hole_r, flat_y = hole_fy);
                translate([0, 0, pad_h + hole_h + hole_r])
                    cylinder(h = 0.02, r = 0.05);
            }
        }
    }
}

// Split Core Gun Piece seated flat on z=0 for printing
module howitzer_split_gun_print() {
    translate([0, 0, -HWZ_PAD_H * ARMOR_SCALE])
        howitzer_split_gun_assembled();
}

// --- Scene Dispatcher ---
if (PART == "full") {
    howitzer();
} else if (PART == "split_base") {
    howitzer_split_base();
} else if (PART == "split_gun") {
    howitzer_split_gun_print();
} else if (PART == "assembled") {
    color(PREVIEW_GRAY) howitzer_split_base();
    translate([0, 0, 0.02])
        color(PREVIEW_GOLD) howitzer_split_gun_assembled();
} else if (PART == "exploded") {
    color(PREVIEW_GRAY) howitzer_split_base();
    translate([0, 0, 10])
        color(PREVIEW_GOLD) howitzer_split_gun_assembled();
} else if (PART == "print_plate") {
    translate([-18, 0, 0])
        color(PREVIEW_GRAY) howitzer_split_base();
    translate([18, 0, 0])
        color(PREVIEW_GOLD) howitzer_split_gun_print();
}
