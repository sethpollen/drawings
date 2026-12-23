// Baseless Laser Turret — "The All-Seeing Lens" (Section 12 — 15-40 SP, Range 30)
// Imposing fortified octagonal armored emplacement (~32.9 x 33.0 x 24.7 mm post-scale) topped by
// a giant gimbaled spherical focusing orb ("eyeball" lens with stepped concentric iris & pupil),
// faceted octagonal rear armor cradle, and 3 thickened articulated mechanical claw-baffles
// holding a chunky beveled focusing monocle ring out in front (+Y) over a sloped underside keel.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"          : Original one-piece model (default)
//   - "split_base"    : Gray octagonal armored bunker emplacement with chamfered D-keyed
//                       center alignment peg (100% support-free on z=0)
//   - "split_emitter" : Gold All-Seeing Lens emitter orb + faceted cradle + thickened 3-claw
//                       monocle assembly with self-supporting D-keyed underside socket (flat on z=0)
//   - "assembled"     : Two-color assembled preview (gold emitter + gray base)
//   - "exploded"      : Two-color exploded assembly preview
//   - "print_plate"   : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 48;

PART = "full"; // "full" | "split_base" | "split_emitter" | "assembled" | "exploded" | "print_plate"

// Laser Turret dimensions & interface constants (pre-scale)
LSR_SCALE        = 1.254; // Heroic emplacement scale (-5% from 1.32; 32.9 mm FTF / 35.6 mm diag inside 38.65 mm plateau)
LSR_PAD_R        = 14.2;  // 28.4 mm point-to-point pre-scale (~32.9 mm flat-to-flat / 35.6 mm diag post-scale)
LSR_BASE_H       = 7.2;   // Fortified bunker plinth top height (pre-scale -> ~9.0 mm post-scale)
LSR_FIT_CLEAR    = 0.20 / LSR_SCALE;
LSR_PEG_R        = 3.8;   // D-keyed center alignment peg radius
LSR_PEG_H        = 2.2;   // D-keyed peg height above base top
LSR_PEG_FLAT_Y   = 2.9;   // Front (+Y) flat on D-key peg for unambiguous forward facing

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
            rotate([0, 0, 22.5])
                cylinder(h = pad_h, r1 = pad_r, r2 = pad_r - 2.2, $fn = 8);

            // Recessed cooling vent louver niches on all 4 cardinal flanks
            for (a = [0 : 90 : 270]) {
                rotate([0, 0, a])
                    translate([0, pad_r - 1.3, pad_h * 0.48])
                        cube([6.6, 2.4, 2.8], center = true);
            }

            // Crisp concentric deck recess ring around emitter turntable
            translate([0, 0, pad_h - 0.7])
                difference() {
                    cylinder(h = 0.9, r = 10.4, $fn = 36);
                    cylinder(h = 0.9, r = 9.2, $fn = 36);
                }
        }

        // 4 chunky diagonal corner armored buttresses (at 45, 135, 225, 315 deg)
        for (a = [45 : 90 : 315]) {
            rotate([0, 0, a])
                hull() {
                    translate([0, pad_r - 1.2, 1.0])
                        cube([3.6, 3.0, 2.0], center = true);
                    translate([0, pad_r - 2.8, pad_h - 0.8])
                        cube([2.8, 2.4, 1.6], center = true);
                }
        }
    }
}

// Stepped concentric iris collar & protruding pupil lens dome (at orb local origin)
module laser_lens_pupil_raw(r_orb = 6.2) {
    translate([0, r_orb - 1.8, 0])
        rotate([-90, 0, 0]) {
            // Outer stepped iris bezel ring
            difference() {
                cylinder(h = 1.6, r1 = 3.6, r2 = 3.2);
                translate([0, 0, 0.5])
                    cylinder(h = 1.4, r1 = 2.4, r2 = 2.75);
            }
            // Inner protruding pupil collar + domed optical lens
            cylinder(h = 2.2, r1 = 2.2, r2 = 1.6);
            translate([0, 0, 2.0])
                scale([1, 1, 0.68])
                    sphere(r = 1.75);
        }
}

// "The All-Seeing Lens" emitter assembly: giant gimbaled spherical focusing orb,
// faceted rear armor cradle, and 3 thickened FDM-durable mechanical claw-baffles
// gripping a beveled forward monocle focusing ring. Flat bottom at local z = 0!
module laser_emitter_turret_raw() {
    orb_y = 0.8;
    orb_z = 6.5;
    orb_r = 6.2;

    intersection() {
        union() {
            // 1. Low Turntable Collar & Armored Emitter Base Ring
            cylinder(h = 1.8, r1 = 8.4, r2 = 8.0, $fn = 36);

            // 2. Faceted Octagonal Rear Armor Cradle hugging the giant focusing orb
            hull() {
                translate([0, -1.8, 1.8])
                    rotate([0, 0, 22.5])
                        cylinder(h = 2.4, r = 7.7, $fn = 8);
                translate([0, -4.8, 6.2])
                    cube([10.8, 5.4, 5.4], center = true);
                translate([0, -4.2, 9.4])
                    cube([7.8, 4.0, 1.6], center = true);
            }

            // 3. Giant Spherical Focusing Orb + Stepped Iris/Pupil + Thickened 3-Claw Monocle
            translate([0, orb_y, orb_z]) {
                // Main spherical orb with recessed forward iris socket
                difference() {
                    sphere(r = orb_r);
                    translate([0, orb_r - 1.3, 0])
                        rotate([-90, 0, 0])
                            cylinder(h = 2.6, r1 = 3.4, r2 = 4.0);
                }
                laser_lens_pupil_raw(orb_r);

                // Thickened beveled forward focusing monocle ring (2.2 mm radial wall, 2.9 mm depth pre-scale)
                translate([0, 9.5, 0])
                    rotate([-90, 0, 0])
                        difference() {
                            union() {
                                cylinder(h = 0.75, r1 = 4.6, r2 = 5.2);
                                translate([0, 0, 0.75])
                                    cylinder(h = 1.4, r = 5.2);
                                translate([0, 0, 2.15])
                                    cylinder(h = 0.75, r1 = 5.2, r2 = 4.65);
                            }
                            translate([0, 0, -0.4])
                                cylinder(h = 3.7, r = 3.0);
                        }

                // 3 thickened articulated mechanical claw-baffles (two upper shoulders + bottom brace)
                // Minimum cross-section >= 2.6 mm pre-scale (~2.5 mm post-scale -> rock-solid in PLA!)
                for (a = [90, 210, 330]) {
                    rotate([0, a, 0]) {
                        // Heavy rear shoulder housing anchored into orb & rear armor cradle
                        hull() {
                            translate([5.6, -1.8, 0]) cube([3.2, 5.8, 3.2], center = true);
                            translate([6.4,  4.2, 0]) cube([2.9, 5.0, 2.9], center = true);
                        }
                        // Thickened forward forearm gripping deep into the monocle ring bezel
                        hull() {
                            translate([6.4,  4.2, 0]) cube([2.9, 3.8, 2.9], center = true);
                            translate([4.4, 10.9, 0]) cube([2.6, 3.0, 2.6], center = true);
                        }
                    }
                }
            }

            // 4. Reinforced Sloped Underside Keel Strut (flat on z=0, bridges solidly into monocle underside!)
            hull() {
                translate([0,  4.8, 0.9]) cube([5.6, 4.8, 1.8], center = true);
                translate([0, 10.8, 2.4]) cube([4.2, 4.4, 2.4], center = true);
            }
        }

        // Guarantee strictly flat bottom contact plane at z = 0 (clips bottom claw cleanly flush!)
        translate([0, 0, 25])
            cube([60, 60, 50], center = true);
    }
}

module laser_turret() {
    scale(LSR_SCALE)
    union() {
        laser_turret_base_raw();
        translate([0, 0, LSR_BASE_H - 0.2])
            laser_emitter_turret_raw();
    }
}

module laser_turret_split_base() {
    pad_h   = LSR_BASE_H;
    chamfer = 0.5;

    scale(LSR_SCALE)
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

module laser_split_emitter_print() {
    hole_r  = LSR_PEG_R + LSR_FIT_CLEAR;
    hole_fy = LSR_PEG_FLAT_Y + LSR_FIT_CLEAR;
    hole_h  = LSR_PEG_H + 0.35;
    entry_c = 0.35;

    scale(LSR_SCALE)
    difference() {
        laser_emitter_turret_raw();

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
    translate([0, 0, LSR_BASE_H * LSR_SCALE + 0.02])
        color(PREVIEW_GOLD) laser_split_emitter_print();
} else if (PART == "exploded") {
    color(PREVIEW_GRAY) laser_turret_split_base();
    translate([0, 0, LSR_BASE_H * LSR_SCALE + 10])
        color(PREVIEW_GOLD) laser_split_emitter_print();
} else if (PART == "print_plate") {
    translate([-21, 0, 0])
        color(PREVIEW_GRAY) laser_turret_split_base();
    translate([21, 0, 0])
        color(PREVIEW_GOLD) laser_split_emitter_print();
}
