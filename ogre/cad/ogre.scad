// OGRE — Broad, Hulking Super-Assault MechWarrior Juggernaut (45.0 x 37.1 x 48.6 mm)
// Walking-stride pose, reinforced 20.4 mm wide armored waist core, fused enlarged
// chest-cannon muzzle brakes, and compact 29.6 x 26.6 mm ground foot stance inside
// a single 44.45 mm Heroscape hex.
// Sculpted loadout:
//   - 2x Main Batteries (TWIN colossal horizontal arm-mounted railgun pods)
//   - 6x Secondary Batteries (4 fused-muzzle chest guns + 2 dorsal roof turret guns)
//   - 6x External Missiles (TWIN cantilevered 3-missile shoulder racks)

$fn = 32;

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

// Heavy reverse-joint OGRE leg with walking-stride articulation
module mk5_squat_leg(side = 1, stride_y = 0.0) {
    dx = -0.5;                 // -1.0 mm inward per side -> feet 29.6 mm wide!
    knee_dy = stride_y * 0.55;

    // 1. Huge heavy triple-toe armored slab foot (flat on z=0)
    hull() {
        translate([side * (9.4 + dx), -5.4 + stride_y, 1.7]) cube([10.4, 7.8, 3.4], center = true);
        translate([side * (9.8 + dx),  5.2 + stride_y, 1.6]) cube([11.0, 8.4, 3.2], center = true);
        translate([side * (9.6 + dx), -0.4 + stride_y, 4.8]) cube([8.4, 10.8, 2.2], center = true);
    }
    for (tx = [-3.2, 0.0, 3.2]) {
        translate([side * (9.8 + dx) + tx, 8.4 + stride_y, 1.9])
            cube([2.6, 4.2, 3.6], center = true);
    }

    // 2. Massive reverse-angled armored greave connecting ankle -> knee
    hull() {
        translate([side * (9.6 + dx), -0.4 + stride_y, 5.0]) cube([7.8, 8.6, 2.4], center = true);
        translate([side * (9.8 + dx), -3.6 + knee_dy, 12.8]) cube([9.0, 9.6, 3.6], center = true);
    }
    translate([side * (9.8 + dx), -3.0 + knee_dy, 13.2])
        rotate([0, 90, 0])
            cylinder(h = 9.6, r = 3.6, center = true, $fn = 16);
    hull() {
        translate([side * (9.8 + dx), 2.2 + knee_dy, 13.4]) cube([8.4, 4.2, 5.6], center = true);
        translate([side * (9.8 + dx), 4.6 + knee_dy, 15.2]) cube([6.6, 2.4, 4.2], center = true);
    }

    // 3. Thick armored thigh connecting knee -> fixed hip joint (y = 0.4, z = 20.0)
    hull() {
        translate([side * (9.8 + dx), -2.6 + knee_dy, 13.8]) cube([8.6, 8.8, 3.8], center = true);
        translate([side * (9.2 + dx),  0.4,           20.0]) cube([9.4, 10.0, 4.8], center = true);
    }
    // Heavy outer hip reactive-armor skirt plate
    translate([side * (14.0 + dx), -0.2 + knee_dy * 0.25, 18.6])
        cube([2.6, 8.6, 7.2], center = true);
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
    hull() {
        translate([side * (15.8 + dx), 0.0, 39.2]) cube([7.4, 11.4, 4.2], center = true);
        translate([side * (17.2 + dx), 0.0, 35.8]) cube([7.6, 11.8, 4.0], center = true);
    }
    translate([side * (17.2 + dx), -0.4, 31.4])
        cube([5.0, 6.6, 6.4], center = true);
    translate([side * (17.2 + dx), -0.2, 28.2])
        rotate([0, 90, 0])
            cylinder(h = 6.2, r = 3.2, center = true, $fn = 16);

    // Colossal DEAD-LEVEL HORIZONTAL Main Battery Railgun Pod!
    // Back half widened inward by just 1.4 mm (6.8 -> 8.2 mm, inner face at 14.1 mm)
    // so its upper inner corner just barely touches & fuses into the torso flank (14.9 mm).
    translate([side * (17.4 + dx), 4.6, 28.2]) {
        hull() {
            // Rear breech widened inward by 1.4 mm (outer face flush at 22.3 mm, inner face at 14.1 mm)
            translate([-side * 0.7, -2.6, 0]) cube([8.2, 6.8, 6.4], center = true);
            // Mid & front gun housing stays 6.8 mm wide
            translate([0, 2.2, 0]) cube([6.8, 7.6, 6.4], center = true);
            translate([0, 6.2, 0]) cube([6.0, 2.6, 5.4], center = true);
        }
        translate([0, 5.8, 0.2])
            mk5_barrel(r = 2.45, len = 11.8, muzzle = true);
    }
}

module ogre_mk5() {
    union() {
        // --- 1. WALKING-STRIDE LEGS & PELVIS (narrowed 2 mm) ---
        mk5_squat_leg(-1, stride_y =  3.6);
        mk5_squat_leg( 1, stride_y = -3.2);

        translate([0, 0.2, 20.2])
            rotate([0, 90, 0])
                cylinder(h = 17.8, r = 3.8, center = true, $fn = 16);

        translate([0, 0.4, 21.2])
            cube([11.2, 11.4, 6.0], center = true);
        hull() {
            translate([0, 6.2, 21.8]) cube([8.2, 3.0, 5.2], center = true);
            translate([0, 7.4, 19.0]) cube([5.8, 2.2, 3.0], center = true);
        }

        // --- 2. REINFORCED WAIST CORE (narrowed 2 mm: 22.4 -> 20.4 mm wide) ---
        translate([0, 0.0, 22.8])
            hull() {
                translate([-3.0, 0, 0]) rotate([0, 0, 22.5]) cylinder(h = 5.4, r = 7.2, $fn = 8);
                translate([ 3.0, 0, 0]) rotate([0, 0, 22.5]) cylinder(h = 5.4, r = 7.2, $fn = 8);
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

        // Massive twin rear fusion reactor backpack + central spine
        for (sx = [-8.0, 8.0]) {
            hull() {
                translate([sx, -8.0, 29.2]) cube([6.2, 5.0, 3.4], center = true);
                translate([sx, -11.4, 34.8]) cube([6.8, 6.6, 9.6], center = true);
                translate([sx, -9.8, 40.6]) cube([5.8, 5.2, 3.0], center = true);
            }
            translate([sx, -9.8, 41.2])
                cylinder(h = 3.0, r1 = 2.2, r2 = 1.7, $fn = 8);
        }
        translate([0, -10.2, 35.0])
            cube([7.4, 5.6, 10.6], center = true);

        // --- 4. CHEST FLANK SECONDARY BATTERIES (Fused Enlarged Muzzle Brakes!) ---
        for (sx = [-10.8, 10.8]) {
            translate([sx, 9.4, 35.6]) {
                cube([4.6, 4.4, 6.2], center = true);
                for (dz = [-1.45, 1.55]) {
                    translate([0, 1.2, dz])
                        mk5_barrel(r = 1.25, len = 6.2, muzzle = true, muzzle_scale = 1.52);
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
