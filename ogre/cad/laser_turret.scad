// Baseless Laser Turret (Section 12 — 15 SP, Range 30, intercepts Ogre missiles on 10+)
// Low fortified octagonal armored emplacement (~27.0 x 27.0 x 19.8 mm post-scale) topped by
// a faceted armored hemispherical energy emitter dome, twin ribbed capacitor pods, and an
// elevated 32-deg hexagonal laser focusing shroud with a concave emitter dish & central lens
// cone (instantly distinct from the circular ballistic Howitzer!).
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"          : Original one-piece model (default)
//   - "split_base"    : Gray octagonal armored bunker emplacement with chamfered D-keyed
//                       center alignment peg (100% support-free on z=0)
//   - "split_emitter" : Gold faceted laser emitter dome + capacitor pods + angled focusing
//                       barrel with self-supporting D-keyed underside socket (flat on z=0;
//                       interchangeable with laser_tower.scad!)
//   - "assembled"     : Two-color assembled preview (gold emitter + gray base)
//   - "exploded"      : Two-color exploded assembly preview
//   - "print_plate"   : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 48;

PART = "full"; // "full" | "split_base" | "split_emitter" | "assembled" | "exploded" | "print_plate"

// Shared Laser Turret / Tower interface constants (pre-scale)
LSR_PAD_R        = 14.2;  // 28.4 mm point-to-point pre-scale (~27.0 mm post-scale)
LSR_BASE_H       = 6.4;   // Emplacement plinth top height (pre-scale)
LSR_FIT_CLEAR    = 0.20 / ARMOR_SCALE;
LSR_PEG_R        = 3.8;   // D-keyed center alignment peg radius
LSR_PEG_H        = 2.2;   // D-keyed peg height above base top
LSR_PEG_FLAT_Y   = 2.9;   // Front (+Y) flat on D-key peg for unambiguous forward facing
LSR_ELEV_DEG     = 32;    // Anti-missile skyward emitter elevation

// 2D D-keyed peg cross-section (flat front +Y face locks emitter facing forward)
module laser_peg_profile_2d(r = LSR_PEG_R, flat_y = LSR_PEG_FLAT_Y) {
    intersection() {
        circle(r = r);
        translate([0, flat_y - r - 1])
            square([r * 2 + 2, (r + 1) * 2], center = true);
    }
}

// Octagonal armored bunker emplacement base (pre-scale, top deck at z = LSR_BASE_H)
module laser_turret_base_raw() {
    pad_r = LSR_PAD_R;
    pad_h = LSR_BASE_H;

    union() {
        difference() {
            // Sloped octagonal bunker plinth
            rotate([0, 0, 22.5])
                cylinder(h = pad_h, r1 = pad_r, r2 = pad_r - 2.0, $fn = 8);

            // Recessed cooling vent louver niches on all 4 cardinal flanks
            for (a = [0 : 90 : 270]) {
                rotate([0, 0, a])
                    translate([0, pad_r - 1.3, pad_h * 0.48])
                        cube([6.6, 2.4, 2.4], center = true);
            }

            // Crisp concentric deck recess ring around emitter turntable
            translate([0, 0, pad_h - 0.7])
                difference() {
                    cylinder(h = 0.9, r = 10.6, $fn = 36);
                    cylinder(h = 0.9, r = 9.4, $fn = 36);
                }
        }

        // 4 chunky diagonal corner armored buttresses (at 45, 135, 225, 315 deg)
        for (a = [45 : 90 : 315]) {
            rotate([0, 0, a])
                hull() {
                    translate([0, pad_r - 1.2, 1.0])
                        cube([3.6, 3.0, 2.0], center = true);
                    translate([0, pad_r - 2.6, pad_h - 0.8])
                        cube([2.8, 2.4, 1.6], center = true);
                }
        }
    }
}

// Reusable armored laser emitter dome + twin capacitor pods + 32-deg focusing emitter lens
// Seated with flat bottom plane at local z = 0!
module laser_emitter_turret_raw() {
    union() {
        // 1. Low Turntable Collar & Armored Emitter Base Ring
        cylinder(h = 1.6, r1 = 8.4, r2 = 8.0, $fn = 36);

        // 2. Faceted Armored Hemispherical Energy Dome
        translate([0, -0.4, 1.4]) {
            // Lower octagonal armored turret skirt
            rotate([0, 0, 22.5])
                cylinder(h = 4.4, r1 = 7.6, r2 = 6.8, $fn = 8);
            // Upper faceted dome crown
            translate([0, 0, 4.3])
                rotate([0, 0, 22.5])
                    cylinder(h = 3.2, r1 = 6.8, r2 = 3.8, $fn = 8);
            // Top sensor / target-acquisition cupola dome
            translate([0, -1.0, 7.3])
                cylinder(h = 1.3, r1 = 2.6, r2 = 1.8, $fn = 16);
        }

        // 3. Twin Side Capacitor / Heat-Sink Pods flanking the dome
        for (sx = [-7.2, 7.2]) {
            hull() {
                translate([sx * 0.86, -0.8, 1.2]) cube([2.8, 8.2, 2.4], center = true);
                translate([sx, -1.0, 3.8])        cube([3.2, 8.8, 3.8], center = true);
                translate([sx * 0.90, -1.2, 6.2]) cube([2.4, 7.0, 1.4], center = true);
            }
            // Crisp vertical heat-sink ribs along outer pod flank
            for (iy = [-3.6, -1.2, 1.2]) {
                translate([sx + (sx > 0 ? 1.4 : -1.4), iy, 3.8])
                    cube([0.9, 1.2, 3.4], center = true);
            }
        }

        // Rear armored power-capacitor bustle counterbalancing the lens shroud
        hull() {
            translate([0, -5.8, 1.2]) cube([7.6, 3.6, 2.4], center = true);
            translate([0, -7.8, 4.0]) cube([7.2, 4.0, 4.2], center = true);
            translate([0, -6.6, 6.4]) cube([5.8, 3.2, 1.6], center = true);
        }

        // 4. Elevated 32-Deg Hexagonal Focusing Laser Emitter Barrel + Recessed Parabolic Dish
        translate([0, 1.8, 5.2]) {
            rotate([LSR_ELEV_DEG, 0, 0]) {
                rotate([-90, 0, 0]) {
                    // Heavy armored elevation collar
                    rotate([0, 0, 30])
                        cylinder(h = 5.4, r1 = 3.6, r2 = 3.2, $fn = 6);

                    // Stepped heat-radiator cooling rings along focusing tube
                    for (rz = [5.2, 7.6, 10.0]) {
                        translate([0, 0, rz])
                            rotate([0, 0, 30])
                                cylinder(h = 1.3, r = 3.15, $fn = 6);
                    }
                    // Inner focusing barrel tube
                    translate([0, 0, 5.0])
                        cylinder(h = 7.4, r = 2.45, $fn = 24);

                    // Flared Hexagonal Emitter Lens Shroud with Concave Dish & Focusing Emitter Cone!
                    translate([0, 0, 11.4]) {
                        difference() {
                            rotate([0, 0, 30])
                                cylinder(h = 3.2, r1 = 2.8, r2 = 3.6, $fn = 6);
                            // Deep concave parabolic emitter dish
                            translate([0, 0, 1.3])
                                cylinder(h = 2.2, r1 = 1.4, r2 = 2.75, $fn = 24);
                        }
                        // Chunky central laser emitter focusing crystal cone inside dish!
                        translate([0, 0, 1.1])
                            cylinder(h = 2.2, r1 = 1.15, r2 = 0.55, $fn = 12);
                    }
                }
            }
        }
    }
}

module laser_turret() {
    scale(ARMOR_SCALE)
    union() {
        laser_turret_base_raw();
        translate([0, 0, LSR_BASE_H - 0.2])
            laser_emitter_turret_raw();
    }
}

// Split Base: gray octagonal bunker emplacement + chamfered D-keyed alignment peg (support-free!)
module laser_turret_split_base() {
    pad_h   = LSR_BASE_H;
    chamfer = 0.5;

    scale(ARMOR_SCALE)
    union() {
        laser_turret_base_raw();

        translate([0, 0, pad_h - 0.5])
            linear_extrude(height = LSR_PEG_H + 0.5 - chamfer)
                laser_peg_profile_2d(r = LSR_PEG_R, flat_y = LSR_PEG_FLAT_Y);
        hull() {
            translate([0, 0, pad_h + LSR_PEG_H - chamfer - 0.01])
                linear_extrude(height = 0.02)
                    laser_peg_profile_2d(r = LSR_PEG_R, flat_y = LSR_PEG_FLAT_Y);
            translate([0, 0, pad_h + LSR_PEG_H - 0.01])
                linear_extrude(height = 0.02)
                    laser_peg_profile_2d(r = LSR_PEG_R - chamfer, flat_y = LSR_PEG_FLAT_Y - chamfer);
        }
    }
}

// Split Emitter seated flat on z=0 with self-supporting 45-deg tapered D-keyed socket
module laser_split_emitter_print() {
    hole_r  = LSR_PEG_R + LSR_FIT_CLEAR;
    hole_fy = LSR_PEG_FLAT_Y + LSR_FIT_CLEAR;
    hole_h  = LSR_PEG_H + 0.35;
    entry_c = 0.35;

    scale(ARMOR_SCALE)
    difference() {
        laser_emitter_turret_raw();

        // Self-supporting D-keyed blind alignment socket (45-deg conical roof -> zero internal supports)
        union() {
            hull() {
                translate([0, 0, -0.05])
                    linear_extrude(height = 0.02)
                        laser_peg_profile_2d(r = hole_r + entry_c, flat_y = hole_fy + entry_c);
                translate([0, 0, entry_c])
                    linear_extrude(height = 0.02)
                        laser_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            }
            linear_extrude(height = hole_h)
                laser_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            hull() {
                translate([0, 0, hole_h - 0.01])
                    linear_extrude(height = 0.02)
                        laser_peg_profile_2d(r = hole_r, flat_y = hole_fy);
                translate([0, 0, hole_h + hole_r])
                    cylinder(h = 0.02, r = 0.05);
            }
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    laser_turret();
} else if (PART == "split_base") {
    laser_turret_split_base();
} else if (PART == "split_emitter") {
    laser_split_emitter_print();
} else if (PART == "assembled") {
    color(PREVIEW_GRAY) laser_turret_split_base();
    translate([0, 0, LSR_BASE_H * ARMOR_SCALE + 0.02])
        color(PREVIEW_GOLD) laser_split_emitter_print();
} else if (PART == "exploded") {
    color(PREVIEW_GRAY) laser_turret_split_base();
    translate([0, 0, LSR_BASE_H * ARMOR_SCALE + 9])
        color(PREVIEW_GOLD) laser_split_emitter_print();
} else if (PART == "print_plate") {
    translate([-16, 0, 0])
        color(PREVIEW_GRAY) laser_turret_split_base();
    translate([16, 0, 0])
        color(PREVIEW_GOLD) laser_split_emitter_print();
}
