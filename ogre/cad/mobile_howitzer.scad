// Baseless Mobile Howitzer (MHWZ: 6/6 D2 M1, 2 AU) — Schwerer Gustav Quad-Pod Carriage Edition
// Mounts the upper heavy siege gun turret from stationary howitzer.scad directly onto a low-slung
// WWII railroad-gun inspired solid-deck steel box-girder carriage (Schwerer Gustav style) carried
// by FOUR widely spaced, independent corner armored tread pods (~23.9 x 32.7 x 21.8 mm post-scale).
//
// Two-color split mode (-D 'PART="..."') — matches howitzer.scad 1-for-1:
//   - "full"        : Original one-piece model (default)
//   - "split_base"  : Gray 4-pod rolling Schwerer Gustav girder carriage (solid top deck, zero
//                     through-holes from above!) with chamfered D-keyed center alignment peg (z=0)
//   - "split_gun"   : Gold upper stationary-howitzer siege turret & 30-deg barrel seated directly
//                     flat on z=0 with self-supporting D-keyed underside alignment socket
//   - "assembled"   : Two-color assembled preview (gray quad-pod carriage + gold howitzer gun)
//   - "exploded"    : Two-color exploded assembly preview
//   - "print_plate" : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 48;

PART = "full"; // "full" | "split_base" | "split_gun" | "assembled" | "exploded" | "print_plate"

// Shared Quad-Pod Schwerer Gustav Carriage dimensions (pre-scale)
MHWZ_POD_X       = 10.2;  // Wide X offset of 4 corner tread pods (outer width 25.2 mm -> 23.9 mm post-scale)
MHWZ_POD_Y       = 10.4;  // Wide Y offset of front/rear pods (10.4 mm open side bay between front & rear pods!)
MHWZ_POD_W       =  4.8;  // Width of each individual corner track pod
MHWZ_POD_LEN     = 10.4;  // Length of each individual corner track pod
MHWZ_POD_H       =  5.4;  // Height of each corner track pod
MHWZ_DECK_Z      =  7.4;  // Top height of solid central Gustav girder carriage deck
MHWZ_GUN_ELEV    = 30;    // Matches howitzer.scad split gun elevation (30 deg)

// D-keyed alignment interface centered under the upper breech housing (y = -1.0, width = 8.6 mm)
MHWZ_FIT_CLEAR   = 0.20 / ARMOR_SCALE;
MHWZ_PEG_Y       = -1.0;  // Center Y of alignment peg directly beneath breech core
MHWZ_PEG_R       = 2.6;   // Compact sturdy peg radius (leaves >= 1.5 mm walls inside 8.6 mm breech!)
MHWZ_PEG_H       = 1.8;   // Peg height above deck
MHWZ_PEG_FLAT_Y  = 2.0;   // Front (+Y) flat on D-key peg for unambiguous forward alignment

// 2D D-keyed peg cross-section (round with flat front +Y face so gun always points forward)
module mhwz_peg_profile_2d(r = MHWZ_PEG_R, flat_y = MHWZ_PEG_FLAT_Y) {
    intersection() {
        circle(r = r);
        translate([0, flat_y - r - 1])
            square([r * 2 + 2, (r + 1) * 2], center = true);
    }
}

// Single standalone corner armored crawler tread pod (centered in XY, flat on z = 0)
module mhwz_tread_pod(sx = 1, sy = 1) {
    w   = MHWZ_POD_W;
    len = MHWZ_POD_LEN;
    h   = MHWZ_POD_H;

    difference() {
        union() {
            // Chunky beveled standalone tracked bogie hull
            hull() {
                translate([0, 0, 0.45])
                    cube([w - 0.7, len - 3.6, 0.9], center = true);
                translate([0, 0, 2.6])
                    cube([w, len, 1.9], center = true);
                translate([0, 0, h - 0.5])
                    cube([w - 1.0, len - 1.8, 1.0], center = true);
            }
            // Armored bogie top fender ribs
            for (iy = [-2.8, 0, 2.8]) {
                translate([0, iy, h + 0.08])
                    cube([w - 1.4, 1.2, 0.8], center = true);
            }
            // Heavy cylindrical suspension swivel turret atop pod connecting into gantry outrigger
            translate([0, 0, h - 0.2])
                cylinder(h = 1.4, r1 = 2.0, r2 = 1.75, $fn = 24);
        }

        // Twin crisp recessed road-wheel bogie pockets on outer flank
        for (iy = [-2.2, 2.2]) {
            translate([sx * (w/2 - 0.15), iy, 2.5])
                cube([1.3, 2.6, 1.8], center = true);
        }
    }
}

// Heavy Schwerer Gustav solid-deck twin-girder rolling carriage frame supported by 4 corner pods
// (zero through-holes when viewed from above!)
module mhwz_gustav_frame_raw(include_groove = true) {
    deck_z = MHWZ_DECK_Z;
    gx     = 5.8;   // Longitudinal main box-girder X centerline
    glen   = 26.8;  // Longitudinal girder span from front pod to rear pod

    union() {
        // 1. FOUR Widely Spaced Corner Armored Tread Pods (flat on z = 0)
        for (sx = [-1, 1]) {
            for (sy = [-1, 1]) {
                translate([sx * MHWZ_POD_X, sy * MHWZ_POD_Y, 0])
                    mhwz_tread_pod(sx = sx, sy = sy);
            }
        }

        // 2. Four Solid Gusseted Bogie Outrigger Arms tying each corner pod seamlessly to main girder
        //    (broadened slightly in Y so zero sliver holes appear between pod & girder from above!)
        for (sx = [-1, 1]) {
            for (sy = [-1, 1]) {
                hull() {
                    translate([sx * MHWZ_POD_X, sy * MHWZ_POD_Y, MHWZ_POD_H + 0.45])
                        cylinder(h = 1.6, r = 2.2, center = true, $fn = 24);
                    translate([sx * gx, sy * (MHWZ_POD_Y - 0.6), 5.0])
                        cube([3.0, 6.4, 4.2], center = true);
                }
                // Heavy structural underside gusset brace from pod inner wall into thickened girder
                hull() {
                    translate([sx * (MHWZ_POD_X - MHWZ_POD_W/2 + 0.3), sy * MHWZ_POD_Y, 2.5])
                        cube([1.2, 4.6, 1.8], center = true);
                    translate([sx * gx, sy * (MHWZ_POD_Y - 0.4), 3.9])
                        cube([2.6, 5.6, 2.8], center = true);
                }
            }
        }

        // 3. Twin Massive Longitudinal Schwerer Gustav Box-Girders (thickened 1.4 mm downward!)
        for (sx = [-1, 1]) {
            difference() {
                union() {
                    translate([sx * gx, 0, 4.70])
                        cube([2.2, glen, 4.90], center = true);
                    // Bold top & bottom I-beam flange rails (top unchanged below deck_z; bottom lowered 1.4 mm post-scale!)
                    translate([sx * gx, 0, 6.95])
                        cube([3.0, glen + 0.6, 0.85], center = true);
                    translate([sx * gx, 0, 2.426])
                        cube([3.0, glen + 0.6, 0.85], center = true);
                    // Vertical riveted girder stiffener ribs along outer web
                    for (iy = [-9.6, -4.8, 0, 4.8, 9.6]) {
                        translate([sx * (gx + 1.15), iy, 4.70])
                            cube([0.75, 1.3, 4.50], center = true);
                    }
                }
                // Crisp recessed structural lightening bays in outer girder web (blind pockets, not holes!)
                for (iy = [-7.2, -2.4, 2.4, 7.2]) {
                    translate([sx * (gx + 1.05), iy, 4.70])
                        cube([1.1, 2.8, 2.40], center = true);
                }
            }
        }

        // 4. Continuous Solid Full-Length Armored Carriage Deck (thickened 1.4 mm downward, ZERO top holes!)
        //    Spans continuously between both girders from front buffer beam (+13.4) to rear beam (-13.4)
        difference() {
            union() {
                // Solid steel carriage deck slab (z = 2.526..7.40 -> 2.40 mm post-scale ground clearance!)
                translate([0, 0, 4.963])
                    cube([gx * 2 + 0.4, glen - 0.4, 4.874], center = true);

                // Heavy front & rear end buffer cross-beams (z = 2.376..7.15 -> 2.26 mm post-scale clearance!)
                translate([0,  12.4, 4.763])
                    cube([gx * 2 + 2.4, 2.4, 4.774], center = true);
                translate([0, -12.4, 4.763])
                    cube([gx * 2 + 2.4, 2.4, 4.774], center = true);

                // Low forward armored driver/fire-director cupola on front prow (unmistakable +Y front!)
                translate([0, 11.4, deck_z + 0.45])
                    hull() {
                        cube([6.4, 3.4, 1.2], center = true);
                        translate([0, -0.3, 0.95]) cube([4.8, 2.4, 0.85], center = true);
                    }

                // Twin Gustav-style rear stabilizer bumper jacks on stern beam (flush with girder bottom = 1.90 mm!)
                for (sx = [-3.6, 3.6]) {
                    hull() {
                        translate([sx, -13.5, 4.75]) cube([2.2, 2.2, 4.0], center = true);
                        translate([sx, -14.8, 4.05]) cube([2.0, 1.6, 4.1], center = true);
                    }
                }

                // Crisp recessed-feeling cross-deck steel grating ribs fore & aft of the gun mount
                for (iy = [-10.2, -8.4, 7.2, 9.0]) {
                    translate([0, iy, deck_z + 0.15])
                        cube([8.8, 0.9, 0.5], center = true);
                }
            }

            // Subtle concentric gun-ring groove centered under upper gun turret (split_base only -> zero internal cavity in full STL!)
            if (include_groove) {
                translate([0, MHWZ_PEG_Y, deck_z - 0.45])
                    difference() {
                        cylinder(h = 0.7, r = 5.6, $fn = 48);
                        translate([0, 0, -0.1])
                            cylinder(h = 0.9, r = 4.8, $fn = 48);
                    }
            }
        }
    }
}

// Upper Stationary Howitzer Gun Turret ONLY (no tall circular pedestal, no 4 legs!)
// Exact overhanging armored breech + wide gun-shield wings + 30-deg siege barrel from howitzer.scad,
// seated directly flat on local z = 0 so it hugs the Gustav rolling carriage low and mean!
module mhwz_howitzer_turret_raw(gun_elev = MHWZ_GUN_ELEV) {
    union() {
        // 1. Exact Overhanging Armored Siege Breech & Gun-Shield Turret Housing (howitzer.scad!)
        //    Seated directly at local z = 0 (zero tall pedestal underneath!)
        translate([0, -1.0, 0]) {
            // Heavy armored breech housing with rear counterweight overhang (flat bottom at z = 0)
            hull() {
                translate([0, -0.8, 2.6]) cube([8.6, 9.6, 5.2], center = true);
                translate([0, -1.4, 5.8]) cube([7.0, 7.8, 2.2], center = true);
                translate([0, -6.8, 3.4]) cube([6.8, 3.6, 4.2], center = true);
            }
            // Wide sloped overhanging armored front gun-shield wings (flat bottom flush at z = 0!)
            for (sx = [-5.0, 5.0]) {
                hull() {
                    translate([sx, 1.8, 3.3])        cube([2.2, 5.8, 6.6], center = true);
                    translate([sx * 1.15, 3.8, 4.1]) cube([1.8, 2.4, 5.6], center = true);
                }
            }
        }

        // 2. Exact Menacing FREE-FLOATING Siege Artillery Barrel + Twin Recoil Cylinders (howitzer.scad!)
        translate([0, -0.4, 3.8]) {
            rotate([gun_elev, 0, 0]) {
                rotate([-90, 0, 0]) {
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
                            // Shallow gun muzzle bore
                            translate([0, 0, 19.6])
                                cylinder(h = 1.4, r = 1.15, $fn = 24);
                        }
                    }
                    // Twin exposed hydraulic recoil cylinders slung underneath barrel
                    for (rx = [-1.45, 1.45]) {
                        translate([rx, 2.1, 1.0])
                            cylinder(h = 11.4, r = 0.85, $fn = 10);
                    }
                }
            }
        }
    }
}

// One-piece Mobile Howitzer (solid-deck Schwerer Gustav quad-pod frame + low-seated Howitzer turret)
module mobile_howitzer() {
    scale(ARMOR_SCALE)
    union() {
        mhwz_gustav_frame_raw(include_groove = false);
        translate([0, 0, MHWZ_DECK_Z - 0.15])
            mhwz_howitzer_turret_raw(gun_elev = MHWZ_GUN_ELEV);
    }
}

// Split Base: gray solid-deck 4-pod Schwerer Gustav carriage + chamfered D-keyed alignment peg
module mhwz_split_base() {
    deck_z  = MHWZ_DECK_Z;
    chamfer = 0.45;

    scale(ARMOR_SCALE)
    union() {
        mhwz_gustav_frame_raw();

        // Chamfered D-keyed center alignment peg under breech core (y = MHWZ_PEG_Y)
        translate([0, MHWZ_PEG_Y, deck_z - 0.5])
            linear_extrude(height = MHWZ_PEG_H + 0.5 - chamfer)
                mhwz_peg_profile_2d(r = MHWZ_PEG_R, flat_y = MHWZ_PEG_FLAT_Y);
        hull() {
            translate([0, MHWZ_PEG_Y, deck_z + MHWZ_PEG_H - chamfer - 0.01])
                linear_extrude(height = 0.02)
                    mhwz_peg_profile_2d(r = MHWZ_PEG_R, flat_y = MHWZ_PEG_FLAT_Y);
            translate([0, MHWZ_PEG_Y, deck_z + MHWZ_PEG_H - 0.01])
                linear_extrude(height = 0.02)
                    mhwz_peg_profile_2d(r = MHWZ_PEG_R - chamfer, flat_y = MHWZ_PEG_FLAT_Y - chamfer);
        }
    }
}

// Split Gun: gold upper Howitzer turret seated flat on z=0 with self-supporting 45-deg D-keyed socket
module mhwz_split_gun_print() {
    hole_r  = MHWZ_PEG_R + MHWZ_FIT_CLEAR;
    hole_fy = MHWZ_PEG_FLAT_Y + MHWZ_FIT_CLEAR;
    hole_h  = MHWZ_PEG_H + 0.35;
    entry_c = 0.35;

    scale(ARMOR_SCALE)
    difference() {
        mhwz_howitzer_turret_raw(gun_elev = MHWZ_GUN_ELEV);

        // Self-supporting D-keyed blind alignment socket under breech core (y = MHWZ_PEG_Y)
        translate([0, MHWZ_PEG_Y, 0])
        union() {
            hull() {
                translate([0, 0, -0.05])
                    linear_extrude(height = 0.02)
                        mhwz_peg_profile_2d(r = hole_r + entry_c, flat_y = hole_fy + entry_c);
                translate([0, 0, entry_c])
                    linear_extrude(height = 0.02)
                        mhwz_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            }
            linear_extrude(height = hole_h)
                mhwz_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            hull() {
                translate([0, 0, hole_h - 0.01])
                    linear_extrude(height = 0.02)
                        mhwz_peg_profile_2d(r = hole_r, flat_y = hole_fy);
                translate([0, 0, hole_h + hole_r])
                    cylinder(h = 0.02, r = 0.05);
            }
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    mobile_howitzer();
} else if (PART == "split_base") {
    mhwz_split_base();
} else if (PART == "split_gun") {
    mhwz_split_gun_print();
} else if (PART == "assembled") {
    color(PREVIEW_GRAY) mhwz_split_base();
    translate([0, 0, MHWZ_DECK_Z * ARMOR_SCALE + 0.02])
        color(PREVIEW_GOLD) mhwz_split_gun_print();
} else if (PART == "exploded") {
    color(PREVIEW_GRAY) mhwz_split_base();
    translate([0, 0, MHWZ_DECK_Z * ARMOR_SCALE + 10])
        color(PREVIEW_GOLD) mhwz_split_gun_print();
} else if (PART == "print_plate") {
    translate([-17, 0, 0])
        color(PREVIEW_GRAY) mhwz_split_base();
    translate([17, 0, 0])
        color(PREVIEW_GOLD) mhwz_split_gun_print();
}
