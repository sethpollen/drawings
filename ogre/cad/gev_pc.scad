// Baseless GEV-PC — 3-Squad Hover Personnel Carrier (1/2 D2 M3-2, carries 3 Infantry, 1 AU)
// Wide LCAC-style armored hover-barge (~34.6 x 34.4 x 11.2 mm) engineered to PHYSICALLY CARRY
// ALL THREE actual infantry_bot.stl spider-bots (11.52 x 11.52 mm leg stance, 12.74 x 11.70 mm
// overall) simultaneously on its open troop deck while still fitting cleanly inside a 44.45 mm
// Heroscape hex (38.65 mm raised plateau) with perimeter clearance for ridge tokens!
//
// 3-Bot Troop Bay Layout (2 + 1 triangle deck, direct 1:1 mm):
//   - Front-Left bay  : (-6.9, +5.4)  — legs clear low perimeter rails; shoulder guns clear skirts!
//   - Front-Right bay : (+6.9, +5.4)  — 1.06 mm clear gap between Bot 1 & Bot 2 shoulder guns
//   - Rear-Center bay : ( 0.0, -7.2)  — nestled cleanly between twin rear ducted lift-fans!
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"           : Original one-piece model (default)
//   - "split_body"     : Gold armored 3-bay troop deck + forward cab + defense gun + rear fans (z=0)
//   - "split_sponsons" : Gray lateral hover-skirt pontoons joined by flat under-hull bridge (z=0)
//   - "assembled"      : Two-color assembled preview (gold body + gray sponsons)
//   - "exploded"       : Two-color exploded assembly preview
//   - "print_plate"    : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_sponsons" | "assembled" | "exploded" | "print_plate"

// Direct 1:1 mm dimensions so the 3 infantry_bot.stl bays have exact real-world clearances!
GEVPC_DECK_W       = 27.6;  // Central deck width (|x| <= 13.8; inner clear well between rails = 25.4 mm!)
GEVPC_DECK_Z       = 4.6;   // Flat troop deck floor height (z = 4.6 mm)
GEVPC_FIT_CLEAR    = 0.20;  // 0.20 mm exact XY glue clearance per side
GEVPC_Z_CLEAR      = 0.30;  // 0.30 mm exact Z headroom for underside bridge
GEVPC_BRIDGE_Y1    = -5.5;
GEVPC_BRIDGE_Y2    =  5.5;  // 11.0 mm wide flat under-hull bridge
GEVPC_BRIDGE_H     =  2.2;  // Sturdy bridge height on z=0
GEVPC_SPONSON_IN_X = 14.00; // Inner clearance plane (deck hull max |x|=13.80 -> 0.20 mm exact gap)

module gevpc_side_pontoon(side = 1, include_junction = true) {
    // Sleek compact LCAC lateral hover-skirt pontoon (x = 14.0..17.3 -> 34.6 mm total width!)
    // Tapered fore & aft (y = -12.6..+12.0) so all 4 corners stay well inside Heroscape hex!
    hull() {
        translate([side * 15.5, -0.3, 0.45]) cube([2.9, 21.4, 0.9], center = true);
        translate([side * 15.7, -0.3, 2.4])  cube([3.3, 24.4, 2.0], center = true);
        translate([side * 15.5, -0.3, 4.2])  cube([2.7, 22.2, 1.0], center = true);
    }
    if (include_junction) {
        translate([side * 14.0, -0.3, 2.3])
            cube([3.0, 20.6, 2.6], center = true);
    }
    // Low hover-skirt bumper ribs (kept below z=5.2 so front infantry shoulder guns float clear!)
    for (iy = [-8.4, -2.8, 2.8, 8.4]) {
        translate([side * 15.5, iy, 4.9])
            cube([2.2, 1.6, 0.65], center = true);
    }
}

module gevpc_rear_fan(side = 1) {
    // Twin rear ducted lift-fan shrouds tucked cleanly at x = ±10.4, y = -9.4
    // (inner rim |x| = 7.2 clears rear-center infantry bot shoulder guns at |x| = 6.37 by 0.83 mm!)
    translate([side * 10.4, -9.4, GEVPC_DECK_Z - 0.1]) {
        difference() {
            cylinder(h = 2.6, r1 = 3.1, r2 = 3.2);
            translate([0, 0, 0.9])
                cylinder(h = 2.1, r = 2.2);
        }
        cylinder(h = 2.0, r = 0.95);
        for (a = [0, 60, 120]) {
            rotate([0, 0, a])
                translate([0, 0, 1.45])
                    cube([4.4, 0.72, 1.3], center = true);
        }
    }
    // Stubby outboard hover-rudder fin (kept cleanly outboard at x = ±12.6)
    hull() {
        translate([side * 12.6, -9.6, GEVPC_DECK_Z + 1.0]) cube([1.8, 4.8, 2.0], center = true);
        translate([side * 12.6, -11.4, GEVPC_DECK_Z + 4.2]) cube([1.6, 3.0, 1.3], center = true);
    }
}

module gevpc_core_body_raw() {
    deck_z = GEVPC_DECK_Z;

    union() {
        // 1. Wide Flat-Deck 3-Squad Hover-Barge Main Hull (|x| <= 13.8, y = -14.8..+17.6, flat on z=0)
        //    Beveled prow & stern keep all corners cleanly inside the 44.45 mm Heroscape hex!
        hull() {
            // Lower hover-skirt belly footprint on z=0
            translate([0,  0.4, 0.45]) cube([26.0, 28.4, 0.9], center = true);
            translate([0, 15.0, 0.45]) cube([17.6,  3.2, 0.9], center = true);
            translate([0, -13.6, 0.45]) cube([18.6, 2.4, 0.9], center = true);
            // Mid widest armored chine (|x| = 13.8)
            translate([0,  0.4, 2.4])  cube([27.6, 30.0, 2.0], center = true);
            translate([0, 16.0, 2.4])  cube([18.4,  3.2, 2.0], center = true);
            translate([0, -14.2, 2.4]) cube([19.4,  2.4, 2.0], center = true);
            // Flat armored 3-bot troop deck top at z = deck_z (4.6 mm)
            translate([0,  0.4, deck_z - 0.5]) cube([27.4, 29.2, 1.0], center = true);
            translate([0, 15.6, deck_z - 0.5]) cube([17.8,  3.0, 1.0], center = true);
            translate([0, -13.8, deck_z - 0.5]) cube([18.6, 2.2, 1.0], center = true);
        }

        // 2. Compact Forward Armored Command Bridge Cab (y = +12.2..+17.2, clears front bots at +11.34!)
        difference() {
            hull() {
                translate([0, 14.5, deck_z + 1.0]) cube([18.8, 4.6, 2.2], center = true);
                translate([0, 14.8, deck_z + 3.6]) cube([15.2, 3.6, 1.6], center = true);
            }
            // Recessed forward armored windshield visor slit (+Y prow!)
            translate([0, 16.6, deck_z + 2.6])
                cube([10.6, 1.8, 1.4], center = true);
        }
        // Center windshield armored mullion
        translate([0, 16.1, deck_z + 2.6])
            cube([1.1, 1.3, 1.6], center = true);

        // Compact roof-mounted remote defense autocannon (1/2 light gun, right side of cab)
        translate([3.8, 14.7, deck_z + 4.1]) {
            cylinder(h = 1.6, r1 = 1.85, r2 = 1.55, $fn = 16);
            translate([0, 1.2, 0.9])
                rotate([-90, 0, 0])
                    rotate([0, 0, 22.5])
                        cylinder(h = 4.2, r1 = 1.20, r2 = 1.10, $fn = 8);
        }
        // Low commander hatch cupola on left side of cab roof
        translate([-3.8, 14.5, deck_z + 4.1])
            cylinder(h = 1.2, r1 = 1.75, r2 = 1.45, $fn = 18);

        // 3. Low Retaining Perimeter Coaming Rails & 3-Bot Bay Dividers (height 1.3 mm above deck!)
        //    Holds all 3 infantry_bot.stl feet securely while leaving shoulder guns 100% unobstructed!
        //    - Front-Left bay  : (-6.9, +5.4) -> legs x = -12.66..-1.14, y = -0.36..+11.16
        //    - Front-Right bay : (+6.9, +5.4) -> legs x = +1.14..+12.66, y = -0.36..+11.16
        //    - Rear-Center bay : ( 0.0, -7.2) -> legs x = -5.76..+5.76,  y = -12.96..-1.44
        for (side = [-1, 1]) {
            // Outer side retaining kerbs along front 2-bot bay (inner face |x| = 12.95 > 12.66!)
            translate([side * 13.45, 5.2, deck_z + 0.65])
                cube([1.0, 12.8, 1.4], center = true);
            // Diagonal armored step-in rail cleanly behind front bot feet (y = -1.2 -> -2.4, zero nick!)
            hull() {
                translate([side * 13.45, -1.2, deck_z + 0.65]) cube([1.0, 1.0, 1.4], center = true);
                translate([side *  6.55, -2.4, deck_z + 0.65]) cube([1.0, 1.0, 1.4], center = true);
            }
            // Rear-center bay side retaining kerbs (inner face |x| = 6.05 > 5.76!)
            translate([side * 6.55, -7.5, deck_z + 0.65])
                cube([1.0, 11.8, 1.4], center = true);
        }
        // Low center divider strip separating Front-Left and Front-Right bot legs (|x| <= 0.60 < 1.14!)
        translate([0, 5.4, deck_z + 0.50])
            cube([1.1, 11.4, 1.1], center = true);
        // Low rear boarding threshold lip at stern (-Y) behind Rear-Center bot (y = -13.75 < -12.96!)
        translate([0, -13.75, deck_z + 0.55])
            cube([13.2, 1.0, 1.2], center = true);

        // Sloped armored rear infantry boarding ramp apron behind threshold
        hull() {
            translate([0, -14.2, deck_z - 0.3]) cube([12.4, 1.2, 1.4], center = true);
            translate([0, -15.6, deck_z - 1.4]) cube([11.8, 1.0, 1.4], center = true);
        }

        // 4. Twin Rear Ducted Lift-Fans & Stubby Rudders flanking the Rear-Center bot bay
        gevpc_rear_fan(-1);
        gevpc_rear_fan(1);
    }
}

module gev_pc() {
    union() {
        gevpc_core_body_raw();
        gevpc_side_pontoon(1, include_junction = true);
        gevpc_side_pontoon(-1, include_junction = true);
    }
}

module gevpc_split_body() {
    slot_yc  = (GEVPC_BRIDGE_Y1 + GEVPC_BRIDGE_Y2) / 2;
    slot_len = (GEVPC_BRIDGE_Y2 - GEVPC_BRIDGE_Y1) + 2 * GEVPC_FIT_CLEAR;
    slot_h   = GEVPC_BRIDGE_H + GEVPC_Z_CLEAR;
    entry_c  = 0.35;

    difference() {
        gevpc_core_body_raw();

        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([30, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([30, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([30, slot_len, 0.02], center = true);
            }
        }
    }
}

module gevpc_split_sponsons() {
    bridge_yc  = (GEVPC_BRIDGE_Y1 + GEVPC_BRIDGE_Y2) / 2;
    bridge_len = GEVPC_BRIDGE_Y2 - GEVPC_BRIDGE_Y1;
    chamfer    = 0.35;

    union() {
        difference() {
            union() {
                gevpc_side_pontoon(1, include_junction = false);
                gevpc_side_pontoon(-1, include_junction = false);
            }
            translate([0, -0.3, 3.5])
                cube([GEVPC_SPONSON_IN_X * 2, 28.0, 9.0], center = true);
        }

        hull() {
            translate([0, bridge_yc, (GEVPC_BRIDGE_H - chamfer) / 2])
                cube([31.2, bridge_len, GEVPC_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, GEVPC_BRIDGE_H - 0.01])
                cube([31.2, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    gev_pc();
} else if (PART == "split_body") {
    gevpc_split_body();
} else if (PART == "split_sponsons") {
    gevpc_split_sponsons();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) gevpc_split_body();
    color(PREVIEW_GRAY) gevpc_split_sponsons();
} else if (PART == "exploded") {
    translate([0, 0, 9])
        color(PREVIEW_GOLD) gevpc_split_body();
    color(PREVIEW_GRAY) gevpc_split_sponsons();
} else if (PART == "print_plate") {
    translate([-20, 0, 0])
        color(PREVIEW_GOLD) gevpc_split_body();
    translate([20, 0, 0])
        color(PREVIEW_GRAY) gevpc_split_sponsons();
}
