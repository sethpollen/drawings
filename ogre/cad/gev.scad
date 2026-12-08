// Baseless GEV — Ground Effect Vehicle (2/2 D2 M4-3) — Sleek A-10 Gatling Edition
// Clean torpedo main hull (no awkward side belt protrusions!) + 4 bed-seated sponsons
// (front intake nacelles & rear hover-rudders), solid rear hull, circular rear lift-fan,
// and a simple low-slung superstructure: offset 5-barrel rotary Gatling cannon seated
// directly onto the top of the torpedo hull alongside a sleek low cockpit canopy!

include <dimensions.scad>

$fn = 36;

module gev_side_nacelle(side = 1) {
    // Bed-seated front intake sponson (flat on z=0)
    hull() {
        translate([side * 8.2, 4.4, 0.5]) cube([4.0, 9.2, 1.0], center = true);
        translate([side * 8.6, 4.6, 3.4]) cube([5.2, 11.2, 2.4], center = true);
        translate([side * 8.3, 4.4, 5.8]) cube([4.2, 9.8, 1.2], center = true);
    }
    // Clean structural bridge tucked inside sponson/hull junction
    translate([side * 6.4, 4.4, 2.8])
        cube([4.4, 8.2, 3.2], center = true);
    for (iy = [0.8, 4.4, 8.0]) {
        translate([side * 8.3, iy, 6.6])
            cube([3.4, 1.7, 0.9], center = true);
    }
}

module gev_rear_rudder(side = 1) {
    // Bed-seated rear thruster sponson (flat on z=0) + compact hover-rudder fin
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

// Chunky PLA-durable 5-barrel rotary Gatling cannon (pointing +Y from origin)
module gatling_cannon(len = 11.2) {
    rotate([-90, 0, 0]) {
        // Solid central structural core (zero snapped barrels in PLA!)
        cylinder(h = len - 0.6, r = 0.95, $fn = 18);

        // 5 thicker rotary barrels arrayed around core (r=0.80 mm -> Ø1.60 mm each, deep 5-lobe fluting!)
        for (i = [0 : 4]) {
            rotate([0, 0, 90 + i * 72])
                translate([1.15, 0, 0])
                    cylinder(h = len, r = 0.80, $fn = 14);
        }

        // Rear rotary breech collar + twin iconic rotary barrel clamp rings
        cylinder(h = 2.0, r = 2.12, $fn = 24);
        translate([0, 0, len * 0.48])
            cylinder(h = 1.3, r = 2.08, $fn = 24);
        translate([0, 0, len - 1.9])
            cylinder(h = 1.3, r = 2.08, $fn = 24);
    }
}

module gev() {
    scale(ARMOR_SCALE)
    union() {
        // 1. Clean Sleek Torpedo Main Hull (sits flat on z=0, no flat side protrusions!)
        //    Smooth rounded torpedo profile from front nose cone to rear lift-fan tail!
        hull() {
            // Lower beveled hover-skirt bottom (z = 0..1.0)
            translate([0, 10.4, 0.0]) cylinder(h = 1.0, r1 = 3.8, r2 = 4.6);
            translate([0,  2.0, 0.0]) scale([1.0, 0.9, 1.0]) cylinder(h = 1.0, r1 = 5.0, r2 = 5.8);
            translate([0, -7.6, 0.0]) scale([1.0, 0.85, 1.0]) cylinder(h = 1.0, r1 = 5.0, r2 = 5.8);
            // Mid torpedo widest belt (z = 1.4..4.4, ~12.0 mm sleek width — zero side tabs!)
            translate([0, 11.2, 1.6]) cylinder(h = 2.8, r1 = 5.0, r2 = 4.6);
            translate([0,  2.0, 1.6]) cylinder(h = 3.2, r1 = 6.1, r2 = 5.9);
            translate([0, -7.6, 1.6]) cylinder(h = 3.2, r1 = 6.1, r2 = 5.9);
            // Upper torpedo deck tapering smoothly to z = 7.2 mm
            translate([0,  9.6, 4.8]) cylinder(h = 1.8, r1 = 3.9, r2 = 2.8);
            translate([0,  1.2, 5.4]) cube([10.0, 11.4, 1.8], center = true);
            translate([0, -7.6, 4.6]) cylinder(h = 2.6, r1 = 5.8, r2 = 5.3);
        }

        // 2. Bed-Seated Front Lateral Intake Sponsons
        gev_side_nacelle(1);
        gev_side_nacelle(-1);

        // 3. Bed-Seated Rear Hover-Rudder Sponsons
        gev_rear_rudder(1);
        gev_rear_rudder(-1);

        // 4. Prominent Rear Circular Lift-Fan Shroud & Turbofan Blades (lowered 0.8 mm -> rim at z=9.2 mm)
        translate([0, -7.2, 6.2]) {
            difference() {
                cylinder(h = 3.0, r1 = 4.3, r2 = 4.6);
                translate([0, 0, 0.9])
                    cylinder(h = 2.5, r = 3.2);
            }
            cylinder(h = 2.5, r = 1.4);
            for (a = [0, 60, 120]) {
                rotate([0, 0, a])
                    translate([0, 0, 1.65])
                        cube([6.6, 0.85, 1.7], center = true);
            }
        }

        // 5. Simple Low-Slung Superstructure Seated Directly on the Torpedo Hull (z = 7.0..7.2 mm):
        //    - RIGHT OFFSET (+X): Gatling rotary drum housing & cannon lowered ~1.6 mm right onto hull!
        //    - LEFT OFFSET (-X): Clean, simple low armored fighter canopy blister beside the gun!
        translate([2.0, 2.2, 7.9]) {
            // Simple beveled rotary drum receiver seated directly into the torpedo hull top
            hull() {
                translate([0, -1.4, 0.0]) cube([4.4, 7.8, 2.4], center = true);
                translate([0, -2.0, 1.7]) cube([3.6, 6.2, 1.2], center = true);
                translate([0,  3.0, 0.0]) cube([4.2, 2.2, 2.4], center = true);
            }
            // Compact underside cradle meeting the sloped torpedo nose cleanly
            hull() {
                translate([0, 3.8, -0.6]) cube([3.0, 3.6, 1.6], center = true);
                translate([0, 7.4, -1.6]) cube([2.2, 3.4, 1.2], center = true);
            }
            // Iconic 5-barrel rotary Gatling cannon projecting forward (+3 deg)
            translate([0, 3.6, 0.6])
                rotate([3, 0, 0])
                    gatling_cannon(len = 11.2);
        }

        // Simple low offset cockpit canopy sitting flush on the left side of the torpedo hull
        translate([-2.0, 2.0, 7.2]) {
            hull() {
                translate([0, -1.6, 0.4]) cube([4.2, 6.8, 1.4], center = true);
                translate([0,  2.8, 0.2]) cube([3.2, 2.6, 1.0], center = true);
                translate([0, -0.8, 1.8]) cube([2.8, 4.6, 1.0], center = true);
                translate([0,  1.6, 1.3]) cube([2.0, 1.8, 0.8], center = true);
            }
        }
    }
}

gev();
