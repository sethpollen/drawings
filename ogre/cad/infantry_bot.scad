// Alternative Infantry Squad Token Prototype — Chunky Spider-Bot Drone (11.8 x 11.6 x 9.8 mm)
// Keeps infantry_cube.scad untouched. Designed to fit 3 units comfortably inside a
// single 44.45 mm Heroscape hex and print cleanly in PLA (0.4 mm nozzle, 0.2 mm layers, support-free!).
// Features:
//   - Large chamfered central armored cube chassis with recessed cybernetic visor
//   - 1-layer (0.20 mm) recessed square bridging pocket underneath (z=2.0..2.2 mm) so the first
//     bridging layer prints a clean 1.3 mm (~3-line) square perimeter linking all 4 legs
//   - 4 short, chunky corner spider-leg prisms (flat on z = 0, self-supporting angles)
//   - 2 upper shoulder-mounted gun-arm prisms with slightly concave muzzle bores pointing +Y

$fn = 24;

// 45-deg chamfered box helper (all 12 edges beveled)
module bot_chamfer_box(s, c = 0.65) {
    hull() {
        cube([s[0] - 2*c, s[1] - 2*c, s[2]], center = true);
        cube([s[0] - 2*c, s[1], s[2] - 2*c], center = true);
        cube([s[0], s[1] - 2*c, s[2] - 2*c], center = true);
    }
}

// Flat-bottom chamfered box helper (dead-flat underside at z = -s[2]/2 for crisp bridging;
// 45-deg chamfers on all 4 vertical corners and all 4 top edges)
module bot_flat_bottom_box(s, c = 0.85) {
    hull() {
        translate([0, 0, -c/2]) cube([s[0] - 2*c, s[1], s[2] - c], center = true);
        translate([0, 0, -c/2]) cube([s[0], s[1] - 2*c, s[2] - c], center = true);
        cube([s[0] - 2*c, s[1] - 2*c, s[2]], center = true);
    }
}

// Short, chunky corner spider-leg prism (+50% thicker: 3.9 x 3.9 mm foot pads, drawn inward -0.465 mm
// per axis to reduce XY ground footprint by 8% -> 11.52 x 11.52 mm post-scale while keeping guns & height unchanged!)
module spider_leg(sx = 1, sy = 1) {
    // Upper hip-to-knee angled armored prism (tucked clear of visor/vents!)
    hull() {
        translate([sx * 1.90, sy * 1.90, 4.1]) bot_chamfer_box([3.4, 3.4, 2.6], c = 0.55);
        translate([sx * 3.085, sy * 3.085, 3.2]) bot_chamfer_box([3.7, 3.7, 2.4], c = 0.55);
    }
    // Lower chunky armored shin & 50%-thicker flat foot pad (3.9 x 3.9 mm seated flush on z = 0!)
    hull() {
        translate([sx * 3.085, sy * 3.085, 3.1]) bot_chamfer_box([3.7, 3.7, 2.2], c = 0.55);
        translate([sx * 3.385, sy * 3.385, 0.9]) bot_flat_bottom_box([3.9, 3.9, 1.8], c = 0.45);
    }
}

// Sculpted upper shoulder gun-arm prism (pointing +Y, self-supporting angled pylon + concave muzzle!)
module gun_arm(side = 1) {
    difference() {
        union() {
            // Self-supporting shoulder mount + armored breech housing near top of central cube
            hull() {
                // Tapered inner root fused cleanly into upper torso flank
                translate([side * 3.3, -0.4, 6.4]) cube([1.4, 3.8, 2.6], center = true);
                // Chunky sculpted rectangular-prism breech block
                translate([side * 4.7, -0.2, 7.2]) bot_chamfer_box([2.4, 4.4, 2.5], c = 0.40);
            }
            // Forward-sculpted tapered blaster barrel prism + chunky muzzle collar (pointing +Y)
            hull() {
                translate([side * 4.7, 1.6, 7.3]) bot_chamfer_box([2.0, 1.4, 2.0], c = 0.35);
                translate([side * 4.7, 4.4, 7.3]) bot_chamfer_box([1.55, 1.4, 1.55], c = 0.28);
            }
            // Flat-faced octagonal/beveled muzzle collar at barrel tip (outer face at y = 5.5)
            translate([side * 4.7, 4.9, 7.3])
                rotate([-90, 0, 0])
                    translate([0, 0, -0.6])
                        rotate([0, 0, 22.5])
                            cylinder(h = 1.2, r1 = 1.05, r2 = 1.02, $fn = 8);
        }

        // Slightly concave gun muzzle bore dish (0.60 mm deep conical dimple into front face y = 5.5)
        translate([side * 4.7, 4.92, 7.3])
            rotate([-90, 0, 0])
                cylinder(h = 0.68, r1 = 0.22, r2 = 0.62, $fn = 16);
    }
}

module infantry_bot() {
    body_dz = -0.4; // Ground clearance 2.2 mm, height 10.2 mm pre-scale (scaled 1.08x uniformly -> 12.7 x 12.5 x 11.0 mm)

    scale([1.08, 1.08, 1.08])
    difference() {
        union() {
            // --- 1. LARGE CENTRAL ARMORED CUBE CHASSIS (bottom rim at z = 2.20 mm) ---
            translate([0, 0, body_dz]) {
                // Main chunky flat-bottom chamfered cube core with 1-layer (0.20 mm) underside bridging
                // recess subtracted ONLY from the chassis so the 4 legs stay 100% solid and un-notched!
                difference() {
                    translate([0, 0, 6.1])
                        bot_flat_bottom_box([7.6, 7.6, 7.0], c = 0.85);
                    // World z = 2.20..2.40 mm (local z = 2.60..2.80 mm): ~1.3 mm (~3-line) perimeter bridge
                    translate([0, 0, 2.65])
                        cube([5.0, 5.0, 0.30], center = true);
                }

                // Low armored dorsal sensor crown / hatch cap on top (world z = 9.0..10.2 mm)
                hull() {
                    translate([0, -0.2, 9.6]) bot_chamfer_box([5.2, 5.2, 0.8], c = 0.30);
                    translate([0, -0.4, 10.3]) bot_chamfer_box([3.6, 3.6, 0.6], c = 0.25);
                }

                // --- 3. TWO UPPER SHOULDER GUN-ARM PRISMS (pointing +Y, raised with body top) ---
                translate([0, 0, 0.2]) {
                    gun_arm(-1);
                    gun_arm(1);
                }
            }

            // --- 2. FOUR CHUNKY CORNER SPIDER-LEG PRISMS (+50% thicker, flat on z = 0) ---
            for (sx = [-1, 1]) {
                for (sy = [-1, 1]) {
                    spider_leg(sx, sy);
                }
            }
        }

        // Clean body recesses (subtracted after union so leg roots stay completely clear!)
        translate([0, 0, body_dz + 0.1]) {
            // Bold recessed cybernetic front visor slit (+Y face)
            translate([0, 3.45, 6.7])
                hull() {
                    translate([0, 0.4, 0]) cube([5.0, 0.4, 1.8], center = true);
                    translate([0, -0.5, 0]) cube([4.2, 0.2, 1.2], center = true);
                }

            // Subtle lower front intake grill notch below visor (narrowed cleanly inside front knee gap)
            translate([0, 3.55, 4.3])
                cube([2.1, 1.2, 1.0], center = true);

            // Subtle rear reactor vent recess (-Y face, cleanly above thicker rear hips)
            translate([0, -3.60, 6.7])
                cube([3.8, 0.9, 2.0], center = true);
        }
    }
}

infantry_bot();
