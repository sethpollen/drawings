// OGRE — Broad, Hulking Super-Assault MechWarrior Juggernaut (45.0 x 37.1 x 48.6 mm)
// Walking-stride pose, reinforced 20.4 mm wide armored waist core, fused enlarged
// chest-cannon muzzle brakes, and compact 29.6 x 26.6 mm ground foot stance inside
// a single 44.45 mm Heroscape hex.
// Sculpted loadout:
//   - 2x Main Batteries (TWIN colossal horizontal arm-mounted railgun pods)
//   - 8x Secondary Batteries (twin 4-tube continuous-arc chest salvo banks)
//   - 6x External Missiles (TWIN cantilevered 3-missile shoulder racks)

$fn = 32;

// 45-deg chamfered armored box (all 12 edges beveled, preserves exact bounding box s)
module chamfer_box(s, c = 0.9) {
    hull() {
        cube([s[0] - 2*c, s[1] - 2*c, s[2]], center = true);
        cube([s[0] - 2*c, s[1], s[2] - 2*c], center = true);
        cube([s[0], s[1] - 2*c, s[2] - 2*c], center = true);
    }
}

// Flat-bottom chamfered armored foot box (flat on z = -s[2]/2 for full bed contact; vertical & top edges beveled!)
module chamfer_foot_box(s, c = 0.8) {
    hull() {
        translate([0, 0, -c/2]) cube([s[0] - 2*c, s[1], s[2] - c], center = true);
        translate([0, 0, -c/2]) cube([s[0], s[1] - 2*c, s[2] - c], center = true);
        cube([s[0] - 2*c, s[1] - 2*c, s[2]], center = true);
    }
}

module mk5_barrel(r = 2.2, len = 12.0, muzzle = true, muzzle_scale = 1.28) {
    rotate([-90, 0, 0]) {
        rotate([0, 0, 22.5])
            cylinder(h = len, r1 = r, r2 = r * 0.92, $fn = 8);
        if (muzzle) {
            translate([0, 0, len - 2.4])
                rotate([0, 0, 22.5])
                    cylinder(h = 2.6, r1 = r * muzzle_scale, r2 = r * (muzzle_scale - 0.08), $fn = 8);
        }
    }
}

// Heavy Main Battery barrel with crenellated flash hider & shallow bore (solid barrel-to-muzzle core)
module mk5_main_barrel(r = 2.45, len = 12.2) {
    m_r1 = r * 1.30; // ~3.19 mm outer radius (~6.3 mm across!)
    m_r2 = r * 1.24; // ~3.04 mm
    m_len = 3.4;     // Compact flared flash hider sleeve

    rotate([-90, 0, 0]) {
        difference() {
            union() {
                // Main octagonal railgun barrel shaft (overlaps cleanly into solid rear half of flash hider)
                rotate([0, 0, 22.5])
                    cylinder(h = len - m_len + 1.0, r1 = r, r2 = r * 0.92, $fn = 8);
                // Stepped cooling collar ring behind flash hider
                translate([0, 0, len - m_len - 0.4])
                    rotate([0, 0, 22.5])
                        cylinder(h = 0.9, r = r * 1.12, $fn = 8);
                // Flared octagonal flash hider body
                translate([0, 0, len - m_len])
                    rotate([0, 0, 22.5])
                        cylinder(h = m_len, r1 = m_r1, r2 = m_r2, $fn = 8);
            }

            // Shallow recessed gun bore (1.9 mm deep, leaving 1.5 mm solid core at barrel-to-muzzle joint)
            translate([0, 0, len - 1.9])
                cylinder(h = 2.4, r = 1.50, $fn = 16);

            // 4 Bold crenellated crown notches around the muzzle tip (at 0, 90, 180, 270 deg)
            for (a = [0, 90]) {
                rotate([0, 0, a])
                    translate([0, 0, len - 0.55])
                        cube([m_r1 * 2.4, 1.45, 1.40], center = true);
            }
        }
    }
}

// Heavy reverse-joint OGRE leg with walking-stride articulation
module mk5_squat_leg(side = 1, stride_y = 0.0) {
    dx = -0.5;                 // -1.0 mm inward per side -> feet 29.6 mm wide!
    knee_dy = stride_y * 0.55;

    // 1. Huge heavy triple-toe chamfered armored slab foot (elongated +1.0 mm, heightened +0.5 mm, flat on z=0)
    //    with 2 parallel open-bottom sole channels per foot for 1/8" (3.18 mm) steel weight rods
    difference() {
        union() {
            hull() {
                translate([side * (9.4 + dx), -5.65 + stride_y, 2.2]) chamfer_foot_box([10.4, 8.3, 4.4], c = 0.85);
                translate([side * (9.8 + dx),  5.45 + stride_y, 2.1]) chamfer_foot_box([11.0, 8.9, 4.2], c = 0.85);
                translate([side * (9.6 + dx), -0.4  + stride_y, 5.4]) chamfer_box([8.4, 10.8, 2.4], c = 0.85);
            }
            for (tx = [-3.2, 0.0, 3.2]) {
                translate([side * (9.8 + dx) + tx, 8.9 + stride_y, 2.15])
                    chamfer_foot_box([2.6, 4.2, 4.3], c = 0.55);
            }
        }

        // Two parallel 3.5 mm wide x 4.2 mm deep x 15.6 mm long sole channels (support-free 3.5 mm bridge!)
        // Leaves ~1.0 mm clearance from floor for 3.1-3.18 mm rods and >= 0.8 mm PLA roof at tips
        for (rx = [-2.25, 2.25]) {
            translate([side * 9.0 + rx, -0.25 + stride_y, 2.05])
                cube([3.5, 15.6, 4.3], center = true); // z = -0.1..+4.2 mm
        }
    }

    // 2. Massive reverse-angled chamfered armored greave connecting ankle -> knee (base at z=4.6, clear of rod channel)
    hull() {
        translate([side * (9.6 + dx), -0.4 + stride_y, 5.6]) chamfer_box([7.8, 8.6, 2.0], c = 0.85);
        translate([side * (9.8 + dx), -3.6 + knee_dy, 12.8]) chamfer_box([9.0, 9.6, 3.6], c = 1.0);
    }
    translate([side * (9.8 + dx), -3.0 + knee_dy, 13.2])
        rotate([0, 90, 0])
            cylinder(h = 9.6, r = 3.6, center = true, $fn = 16);
    hull() {
        translate([side * (9.8 + dx), 2.2 + knee_dy, 13.4]) chamfer_box([8.4, 4.2, 5.6], c = 0.9);
        translate([side * (9.8 + dx), 4.6 + knee_dy, 15.2]) chamfer_box([6.6, 2.4, 4.2], c = 0.75);
    }

    // 3. Thick chamfered armored thigh connecting knee -> fixed hip joint (y = 0.4, z = 20.0)
    hull() {
        translate([side * (9.8 + dx), -2.6 + knee_dy, 13.8]) chamfer_box([8.6, 8.8, 3.8], c = 1.0);
        translate([side * (9.2 + dx),  0.4,           20.0]) chamfer_box([9.4, 10.0, 4.8], c = 1.0);
    }
    // Heavy outer hip reactive-armor skirt plate (beveled edges!)
    translate([side * (14.0 + dx), -0.2 + knee_dy * 0.25, 18.6])
        chamfer_box([2.6, 8.6, 7.2], c = 0.7);
}

// Faceted Missile-Tank-style shoulder missile turret (tilted +20 deg, tucked tightly at ±12.4 mm!)
module mk5_triple_missile_ear(side = 1) {
    pod_x = side * 12.4; // Moved 3.0 mm inward per side (15.4 -> 12.4 mm) for a tight, cohesive silhouette!

    // Sturdy beveled pedestal seated cleanly on the upper torso shoulder roof (lowered 1.2 mm!)
    hull() {
        translate([side * 11.8, -1.2, 39.2]) cube([7.6, 9.6, 2.8], center = true);
        translate([pod_x,       -1.0, 41.4]) cube([10.4, 9.6, 2.0], center = true);
    }

    // Internal tucked-in wedge filler bridging rear underside of +20-deg turret to pedestal (no hidden void!)
    hull() {
        translate([pod_x, -2.4, 41.6]) cube([10.4, 6.8, 1.8], center = true);
        translate([pod_x, -1.0, 44.2])
            rotate([20, 0, 0])
                translate([0, -1.6, -1.4])
                    cube([10.8, 6.8, 2.0], center = true);
    }

    // Faceted, beveled Missile-Tank-style launcher turret tilted +20 deg (lowered 1.2 mm!)
    translate([pod_x, -1.0, 44.2])
        rotate([20, 0, 0]) {
            difference() {
                hull() {
                    translate([0,  0.0, 0.0]) cube([11.2, 10.6, 5.0], center = true);
                    translate([0, -0.8, 2.8]) cube([9.6,   8.8, 1.6], center = true);
                }
                // Deep recessed front missile bay mouth
                translate([0, 4.4, 0.2])
                    cube([9.2, 3.2, 3.5], center = true);
            }

            // Faceted armored side turret cheek plates
            for (cx = [-5.7, 5.7]) {
                translate([cx, -0.4, -0.2])
                    cube([1.2, 7.8, 3.6], center = true);
            }
            // Top armored turret hatch / fire-control radar block
            translate([0, -1.1, 3.8])
                cube([5.8, 4.8, 1.2], center = true);

            // 3 bold pointed nuclear warheads emerging cleanly at +20 deg (3.05 mm pitch > 2*1.38 mm!)
            for (mx = [-3.05, 0.0, 3.05]) {
                translate([mx, 2.0, 0.2])
                    rotate([-90, 0, 0]) {
                        cylinder(h = 5.0, r = 1.38, $fn = 16);
                        translate([0, 0, 5.0])
                            cylinder(h = 3.4, r1 = 1.38, r2 = 0.45, $fn = 16);
                    }
            }
        }
}

// Colossal separated Main Battery arm (brought in 1.0 mm per side -> 45.0 mm overall width!)
module mk5_main_arm(side = 1) {
    dx = 1.5;
    translate([side * (13.6 + dx), 0.0, 36.2])
        rotate([0, 90, 0])
            cylinder(h = 5.2, r = 3.2, center = true, $fn = 16);
    // Enlarged (+10%) chamfered armored pauldrons extending all the way down to touch the main gun tops (z=31.4)
    hull() {
        translate([side * (16.1 + dx), 0.0, 39.4]) chamfer_box([8.2, 12.6, 4.6], c = 1.2);
        translate([side * (17.5 + dx), 0.0, 36.2]) chamfer_box([8.4, 13.0, 4.4], c = 1.2);
        translate([side * (17.5 + dx), 0.0, 33.4]) chamfer_box([8.4, 13.0, 4.8], c = 1.1); // bottom at z=31.0 -> seats into z=31.4 gun top!
    }
    translate([side * (17.2 + dx), -0.4, 31.7])
        chamfer_box([5.0, 6.6, 7.0], c = 0.8);
    translate([side * (17.2 + dx), -0.2, 28.2])
        rotate([0, 90, 0])
            cylinder(h = 6.2, r = 3.2, center = true, $fn = 16);

    // Colossal DEAD-LEVEL HORIZONTAL Main Battery Railgun Pod!
    // Back half widened inward by just 1.4 mm (6.8 -> 8.2 mm, inner face at 14.1 mm)
    // so its upper inner corner just barely touches & fuses into the torso flank (14.9 mm),
    // with vertical radiator cooling vents along the sides & crenellated flash hider!
    translate([side * (17.4 + dx), 4.6, 28.2]) {
        difference() {
            hull() {
                // Rear breech widened inward by 1.4 mm (outer face flush at 22.3 mm, inner face at 14.1 mm)
                translate([-side * 0.7, -2.6, 0]) cube([8.2, 6.8, 6.4], center = true);
                // Mid & front gun housing stays 6.8 mm wide
                translate([0, 2.2, 0]) cube([6.8, 7.6, 6.4], center = true);
                translate([0, 6.2, 0]) cube([6.0, 2.6, 5.4], center = true);
            }

            // 4 crisp vertical radiator cooling vent slots along outer side of rectangular gun breech
            for (vy = [-4.2, -2.2, -0.2, 1.8]) {
                translate([side * 3.3, vy, 0.0])
                    cube([1.6, 1.0, 3.6], center = true);
            }

            // 4 matching vertical cooling vents along inner side of rectangular gun breech
            // (rear inner face at -side * 4.8; vy=1.8 tapers to -side * 4.53)
            for (vy = [-4.2, -2.2, -0.2]) {
                translate([-side * 4.7, vy, 0.0])
                    cube([1.6, 1.0, 3.6], center = true);
            }
            translate([-side * 4.45, 1.8, 0.0])
                cube([1.6, 1.0, 3.6], center = true);
        }
        translate([0, 5.8, 0.2])
            mk5_main_barrel(r = 2.45, len = 12.2);
    }
}

module ogre_mk5() {
    union() {
        // --- 1. WALKING-STRIDE LEGS & PELVIS (stride reduced ~40%, elongated feet!) ---
        mk5_squat_leg(-1, stride_y =  2.2);
        mk5_squat_leg( 1, stride_y = -1.9);

        translate([0, 0.2, 20.2])
            rotate([0, 90, 0])
                cylinder(h = 17.8, r = 3.8, center = true, $fn = 16);

        translate([0, 0.4, 21.2])
            cube([11.2, 11.4, 6.0], center = true);
        hull() {
            translate([0, 6.2, 21.8]) cube([8.2, 3.0, 5.2], center = true);
            translate([0, 7.4, 19.0]) cube([5.8, 2.2, 3.0], center = true);
        }

        // --- 2. REINFORCED WAIST CORE (lowered into hip tops z=22.4 -> z=22.0 to close hip crevice!) ---
        translate([0, 0.0, 22.0])
            hull() {
                translate([-3.0, 0, 0]) rotate([0, 0, 22.5]) cylinder(h = 6.2, r = 7.2, $fn = 8);
                translate([ 3.0, 0, 0]) rotate([0, 0, 22.5]) cylinder(h = 6.2, r = 7.2, $fn = 8);
            }

        // --- 3. SUPER-ASSAULT TORSO & COCKPIT PROW (narrowed 2 mm) ---
        difference() {
            union() {
                hull() {
                    translate([0, 0.0, 27.8]) cube([21.0, 14.6, 2.6], center = true);
                    translate([0, 1.8, 34.4]) cube([29.8, 19.0, 8.8], center = true);
                    translate([0, -0.4, 40.6]) cube([26.6, 16.0, 3.4], center = true);
                }

                // JUTTING OVERHANGING ARMORED COCKPIT PROW (narrowed 2 mm)
                hull() {
                    translate([0, 8.6, 35.8]) cube([13.2, 7.0, 7.0], center = true);
                    translate([0, 12.8, 34.0]) cube([10.0, 3.8, 5.0], center = true);
                    translate([0, 11.2, 38.8]) cube([9.2, 4.4, 2.2], center = true);
                }
            }

            // Deep shadowed cybernetic visor slit (narrowed 2 mm)
            translate([0, 13.6, 36.0])
                cube([9.2, 3.6, 2.4], center = true);

            // Recessed lower chest vents
            for (sx = [-9.6, 9.6]) {
                translate([sx, 10.6, 32.0])
                    cube([4.4, 2.8, 2.6], center = true);
            }
        }

        // Clean low-profile armored dorsal deck plate between the two missile pods (no turret)
        hull() {
            translate([0, -0.4, 41.6]) cube([11.0, 13.6, 1.4], center = true);
            translate([0, -0.4, 43.0]) cube([8.6,  11.0, 1.2], center = true);
        }

        // Massive twin chamfered rear fusion reactor backpack sponsons + chamfered central spine
        for (sx = [-8.0, 8.0]) {
            hull() {
                translate([sx, -8.0, 29.2]) chamfer_box([6.2, 5.0, 3.4], c = 0.36);
                translate([sx, -11.4, 34.8]) chamfer_box([6.8, 6.6, 9.6], c = 0.46);
                translate([sx, -9.8, 40.6]) chamfer_box([5.8, 5.2, 3.0], c = 0.36);
            }
            translate([sx, -9.8, 41.2])
                cylinder(h = 3.0, r1 = 2.2, r2 = 1.7, $fn = 8);
        }
        translate([0, -10.2, 35.0])
            chamfer_box([11.0, 5.6, 10.6], c = 0.36);

        // --- 4. CHEST FLANK SECONDARY BATTERIES (4-gun continuous circular arc hugging chest bevel!) ---
        for (sx = [-10.8, 10.8]) {
            // Radial arc centered inside torso at (y=4.6, z=34.8) with R_tip=9.5 mm so upper muzzles
            // step smoothly backward along a continuous arc (0, 15, 30, 45 deg) with zero overhang!
            // Tiny 0.03 mm alternating radius stagger avoids Steinmetz coplanar tangency between barrels.
            translate([sx, 4.6, 34.8]) {
                for (cfg = [[0, 0.00], [15, 0.03], [30, 0.00], [45, 0.03]]) {
                    rotate([cfg[0], 0, 0])
                        rotate([-90, 0, 0])
                            translate([0, 0, 4.5])
                                rotate([0, 0, 22.5])
                                    cylinder(h = 5.0, r1 = 1.50 + cfg[1], r2 = 1.44 + cfg[1], $fn = 8);
                }
            }
        }

        // --- 5. TWIN COLOSSAL HORIZONTAL MAIN BATTERY ARMS ---
        mk5_main_arm(-1);
        mk5_main_arm(1);

        // --- 6. TWIN CANTILEVERED 3-MISSILE SHOULDER EARS ---
        mk5_triple_missile_ear(-1);
        mk5_triple_missile_ear(1);
    }
}

ogre_mk5();
