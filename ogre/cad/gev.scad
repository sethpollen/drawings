// Baseless GEV — Ground Effect Vehicle (2/2 D2 M4-3) — A-10 Warthog Fast-Attack Edition
// Sleek, low-slung hovercraft with bed-seated front & rear sponsons, solid rear hull,
// prominent circular rear lift-fan, compact hover-rudder fins, offset fighter-style
// armored cockpit canopy on the left, and an unmistakable OFF-CENTER 6-barrel rotary
// GATLING CANNON (with rotary barrel clamps & drum receiver) mounted on top!

$fn = 36;

module gev_side_nacelle(side = 1) {
    // Seated flat on z=0 (zero build-plate support needed!) with sleek beveled lower skirt
    hull() {
        translate([side * 8.2, 4.4, 0.5]) cube([4.0, 9.2, 1.0], center = true);
        translate([side * 8.6, 4.6, 3.4]) cube([5.2, 11.2, 2.4], center = true);
        translate([side * 8.3, 4.4, 5.8]) cube([4.2, 9.8, 1.2], center = true);
    }
    translate([side * 6.8, 4.4, 1.8])
        cube([3.6, 8.6, 2.4], center = true);
    for (iy = [0.8, 4.4, 8.0]) {
        translate([side * 8.3, iy, 6.6])
            cube([3.4, 1.7, 0.9], center = true);
    }
}

module gev_rear_rudder(side = 1) {
    // Seated flat on z=0 (zero build-plate support needed!) + low compact hovercraft rudder
    hull() {
        translate([side * 4.9, -11.1, 0.5]) cube([3.2, 6.2, 1.0], center = true);
        translate([side * 5.4, -11.1, 4.0]) cube([4.0, 7.8, 2.6], center = true);
        translate([side * 5.2, -10.9, 6.8]) cube([3.2, 6.2, 1.8], center = true);
    }
    // Low, chunky hovercraft rudder fin (+0.6 mm taller -> 11.5 mm)
    hull() {
        translate([side * 5.2, -10.4, 7.4]) cube([2.4, 5.8, 1.6], center = true);
        translate([side * 5.2, -12.6, 10.8]) cube([2.0, 3.8, 1.4], center = true);
    }
}

// Chunky PLA-durable 6-barrel rotary Gatling cannon (pointing +Y from origin)
// 6 fluted barrels fused around a solid central core + 2 iconic rotary barrel clamp rings!
module gatling_cannon(len = 11.6) {
    rotate([-90, 0, 0]) {
        // Solid central structural core (guarantees zero snapped barrels in PLA!)
        cylinder(h = len - 0.6, r = 0.95, $fn = 18);

        // 6 rotary barrels arrayed around core (crisp 6-lobe Gatling fluting!)
        for (a = [0 : 60 : 300]) {
            rotate([0, 0, a])
                translate([1.12, 0, 0])
                    cylinder(h = len, r = 0.68, $fn = 12);
        }

        // Rear rotary breech collar
        cylinder(h = 2.0, r = 2.0, $fn = 24);
        // Mid-barrel rotary clamp ring (signature Gatling look!)
        translate([0, 0, len * 0.48])
            cylinder(h = 1.3, r = 1.95, $fn = 24);
        // Forward muzzle clamp ring
        translate([0, 0, len - 1.9])
            cylinder(h = 1.3, r = 1.95, $fn = 24);
    }
}

module gev() {
    union() {
        // 1. Sleek Hover-Skirt Cushion
        hull() {
            translate([0, 10.2, 0.0]) cylinder(h = 1.0, r1 = 3.8, r2 = 4.6);
            translate([0,  2.0, 0.0]) scale([1.15, 0.9, 1.0]) cylinder(h = 1.0, r1 = 5.6, r2 = 6.5);
            translate([0, -7.6, 0.0]) scale([1.1, 0.85, 1.0]) cylinder(h = 1.0, r1 = 5.4, r2 = 6.3);
            translate([0, 10.8, 1.4]) cylinder(h = 1.2, r = 5.2);
            translate([0,  2.0, 1.4]) scale([1.15, 0.9, 1.0]) cylinder(h = 1.2, r = 7.1);
            translate([0, -7.8, 1.4]) scale([1.1, 0.85, 1.0]) cylinder(h = 1.2, r = 6.8);
        }

        // Hover-skirt pleats around lower belt
        for (iy = [-7.0 : 3.2 : 9.0]) {
            translate([0, iy, 2.0])
                cube([14.4, 1.2, 1.4], center = true);
        }

        // 2. Sleek Armored Hovercraft Hull & Rounded Prow (solid rear hull -> no rear slot!)
        hull() {
            translate([0, 11.4, 2.4]) cylinder(h = 2.6, r1 = 4.8, r2 = 3.6);
            translate([0,  9.6, 5.0]) cylinder(h = 1.6, r1 = 3.8, r2 = 2.6);
            translate([0,  2.0, 3.6]) cube([12.0, 12.0, 2.6], center = true);
            translate([0,  1.0, 6.2]) cube([10.4, 11.2, 2.0], center = true);
            translate([0, -7.6, 2.2]) cylinder(h = 5.2, r1 = 6.6, r2 = 5.5);
        }

        // 3. Bed-Seated Twin Lateral Air-Intake Nacelles
        gev_side_nacelle(1);
        gev_side_nacelle(-1);

        // 4. Bed-Seated Compact Rear Hover-Rudder Pods (+0.6 mm taller fins)
        gev_rear_rudder(1);
        gev_rear_rudder(-1);

        // 5. Prominent Rear Circular Lift-Fan Shroud & Turbofan Blades
        translate([0, -7.2, 7.0]) {
            difference() {
                cylinder(h = 3.0, r1 = 4.3, r2 = 4.6);
                translate([0, 0, 0.9])
                    cylinder(h = 2.5, r = 3.2);
            }
            cylinder(h = 2.5, r = 1.4);
            for (a = [0, 60, 120]) {
                rotate([0, 0, a])
                    translate([0, 0, 1.9])
                        cube([6.6, 0.85, 1.2], center = true);
            }
        }

        // 6. Fast-Attack A-10 Warthog Superstructure:
        //    Low beveled dorsal armor deck + offset fighter canopy (left) + offset Gatling cannon (right)!
        translate([0, 2.0, 6.8]) {
            // Low, sleek, aerodynamic upper fuselage fairing hugging the hull deck
            hull() {
                translate([0, -0.4, 0.4]) cube([10.4, 11.4, 1.4], center = true);
                translate([0, -0.8, 2.2]) cube([8.8,   9.4, 1.2], center = true);
                translate([0,  5.0, 0.8]) cube([7.6,   2.8, 1.4], center = true);
            }

            // LEFT OFFSET (-X): Sleek A-10 fighter-style armored canopy bubble & sensor spine!
            translate([-2.0, 0.4, 2.6]) {
                hull() {
                    translate([0, -1.6, 0.4]) cube([4.0, 6.2, 1.6], center = true);
                    translate([0,  2.6, 0.2]) cube([3.2, 2.6, 1.2], center = true);
                    translate([0, -0.6, 1.8]) cube([2.8, 4.4, 1.2], center = true);
                    translate([0,  1.6, 1.3]) cube([2.2, 1.8, 0.9], center = true);
                }
            }

            // RIGHT OFFSET (+X): Heavy Armored Rotary Drum Receiver & A-10 Gatling Cannon!
            translate([2.0, 0.2, 2.8]) {
                // Chunky cylindrical/faceted rotary ammo drum & feed housing behind the gun
                hull() {
                    translate([0, -1.2, 0.6]) cube([4.6, 7.6, 3.0], center = true);
                    translate([0, -1.8, 2.2]) cube([3.8, 6.2, 1.2], center = true);
                    translate([0,  3.2, 0.5]) cube([4.0, 2.4, 2.8], center = true);
                }
                // Sturdy underside gun cradle resting straight onto the sloped forward deck
                hull() {
                    translate([0, 3.8, -0.4]) cube([3.2, 3.6, 2.2], center = true);
                    translate([0, 7.6, -1.6]) cube([2.4, 3.6, 1.4], center = true);
                }
                // Iconic 6-barrel rotary Gatling cannon projecting aggressively forward (+3 deg!)
                translate([0, 3.8, 1.0])
                    rotate([3, 0, 0])
                        gatling_cannon(len = 11.2);
            }
        }
    }
}

gev();
