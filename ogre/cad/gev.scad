// Baseless GEV — Ground Effect Vehicle (2/2 D2 M4-3) — StuG-Style Casemate Edition
// Sleek, low-slung hovercraft with undercut floating hover-skirt, lowered lateral
// air-intake nacelles, NO tall turret — instead a low sloped StuG III-style armored
// casemate housing TWIN hull-mounted guns tilted slightly upward (+10 deg) with
// sturdy underside fillets, plus compact lowered rear hover-rudder fins framing
// the prominent circular rear lift-fan!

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
    // Low, chunky hovercraft rudder fin (+0.6 mm taller -> 11.5 mm!)
    hull() {
        translate([side * 5.2, -10.4, 7.4]) cube([2.4, 5.8, 1.6], center = true);
        translate([side * 5.2, -12.6, 10.8]) cube([2.0, 3.8, 1.4], center = true);
    }
}

module gev() {
    union() {
        // 1. Sleek Undercut Hover-Skirt Cushion (floating shadow lip around z=0)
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

        // 2. Sleek Armored Hovercraft Hull & Rounded Prow (rear cylinder seats seamlessly into skirt — no slot!)
        hull() {
            translate([0, 11.4, 2.4]) cylinder(h = 2.6, r1 = 4.8, r2 = 3.6);
            translate([0,  9.6, 5.0]) cylinder(h = 1.6, r1 = 3.8, r2 = 2.6);
            translate([0,  2.0, 3.6]) cube([12.0, 12.0, 2.6], center = true);
            translate([0,  1.0, 6.2]) cube([10.4, 11.2, 2.0], center = true);
            translate([0, -7.6, 2.2]) cylinder(h = 5.2, r1 = 6.6, r2 = 5.5);
        }

        // 3. Lowered Twin Lateral Air-Intake Nacelles
        gev_side_nacelle(1);
        gev_side_nacelle(-1);

        // 4. Lowered Compact Rear Hover-Rudder Pods
        gev_rear_rudder(1);
        gev_rear_rudder(-1);

        // 5. Prominent Rear Circular Lift-Fan Shroud & Turbofan Blades (iconic Paneurope GEV!)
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

        // 6. Low, Broad StuG III-Style Armored Casemate Superstructure (NO tall turret!)
        //    Sits integrated directly onto the hull deck (~11.4 mm total roof height!)
        translate([0, 2.2, 6.8]) {
            // Sloped faceted armored casemate (wide, low, aggressive assault-gun profile!)
            hull() {
                translate([0, -0.4, 0.4]) cube([10.6, 11.2, 1.4], center = true);
                translate([0, -1.0, 3.4]) cube([8.6, 8.4, 1.4], center = true);
                // Sloped forward armored glacis shield
                translate([0, 5.2, 1.2]) cube([8.2, 2.8, 2.2], center = true);
            }
            // Low recessed commander hatch & periscope strip on casemate roof
            translate([0, -1.8, 4.4])
                cube([5.8, 4.2, 1.0], center = true);
            translate([0, 1.2, 4.3])
                cube([6.6, 1.4, 1.1], center = true);

            // TWIN Hull-Mounted StuG-Style Guns (side-by-side, tilted slightly upward +11 deg!)
            for (gx = [-2.4, 2.4]) {
                translate([gx, 4.8, 2.0]) {
                    // Chunky StuG-style armored Saukopf gun mantlet blister
                    hull() {
                        cube([2.8, 3.0, 2.6], center = true);
                        translate([0, 1.6, -0.3]) cube([2.0, 2.0, 1.8], center = true);
                    }
                    // Gun barrel tilted slightly up (+11 deg) with sleek underside fillet!
                    rotate([11, 0, 0]) {
                        // Underside recoil cradle fillet for PLA durability
                        hull() {
                            translate([0, 1.2, -0.4]) cube([1.8, 2.4, 1.4], center = true);
                            translate([0, 4.2, -0.5]) cube([1.3, 3.0, 0.9], center = true);
                        }
                        // Chunky octagonal twin gun barrel + muzzle collar
                        translate([0, 0.4, 0.1])
                            rotate([-90, 0, 0])
                                rotate([0, 0, 22.5]) {
                                    cylinder(h = 7.4, r1 = 1.15, r2 = 1.0, $fn = 8);
                                    translate([0, 0, 6.2])
                                        cylinder(h = 1.5, r1 = 1.45, r2 = 1.30, $fn = 8);
                                }
                    }
                }
            }
        }
    }
}

gev();
