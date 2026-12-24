// Baseless Mobile Command Post (MCP: 0/0 D0-D3 M1) — Tracked Command Crawler Edition
// Heavy tracked crawler chassis (~21.9 x 29.5 x 19.8 mm post-scale) carrying a sloped armored
// mobile command bunker with recessed forward observation bridge visor, ribbed rear blast door,
// low front armored roof hatch protrusion, twin armored comm/sensor domes, and a roof-seated
// forward-facing parabolic radar dish (bottom rim touching the roof, matching command_post.scad).
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Gold command crawler hull + fenders + roof hatch + domes + radar dish (z=0)
//   - "split_treads" : Gray heavy crawler track sponsons joined by flat under-hull bridge (z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Mobile CP dimensions (pre-scale)
MCP_HULL_LEN   = 31.0;
MCP_SPONSON_W  = 5.8;
MCP_SPONSON_X  = 8.6;   // 23.0 mm total width pre-scale (~21.9 mm post-scale)
MCP_SPONSON_H  = 7.4;

// Split-assembly tolerances (pre-scale so post-scale is exact)
MCP_FIT_CLEAR  = 0.20 / ARMOR_SCALE;
MCP_Z_CLEAR    = 0.30 / ARMOR_SCALE;
MCP_SPLIT_X    = 6.20;
MCP_FENDER_Z   = 5.20;
MCP_TREAD_Z    = 5.08;
MCP_BRIDGE_Y1  = -7.5;
MCP_BRIDGE_Y2  =  7.5;
MCP_BRIDGE_H   =  2.0;

module mcp_track_sponson(side = 1, w = MCP_SPONSON_W, len = MCP_HULL_LEN, h = MCP_SPONSON_H) {
    difference() {
        union() {
            hull() {
                translate([0, 0, 0.45])
                    cube([w - 0.8, len - 5.4, 0.9], center = true);
                translate([0, 0, 3.5])
                    cube([w, len, 2.4], center = true);
                translate([0, 0, h - 0.6])
                    cube([w - 1.2, len - 2.6, 1.2], center = true);
            }
            for (iy = [-11.2 : 3.73 : 11.3]) {
                translate([0, iy, h + 0.1])
                    cube([w - 1.5, 1.8, 1.0], center = true);
            }
        }
        // 5 heavy crawler track pockets along outer flank
        for (iy = [-10.0 : 5.0 : 10.0]) {
            translate([side * (w/2 - 0.15), iy, 3.3])
                cube([1.4, 2.6, 2.0], center = true);
        }
    }
}

// Command crawler central hull + armored bunker deck + bridge + comm domes + parabolic radar dish
module mcp_core_raw(max_lower_x = 13.0) {
    hull_len  = MCP_HULL_LEN;
    sponson_x = MCP_SPONSON_X;
    sponson_h = MCP_SPONSON_H;

    union() {
        // 1. Heavy Tracked Crawler Lower Hull
        difference() {
            hull() {
                translate([0, 0, 0.45])
                    cube([sponson_x * 2 - 2.2, hull_len - 5.4, 0.9], center = true);
                translate([0, 0, 3.8])
                    cube([sponson_x * 2 - 1.6, hull_len - 1.0, 2.4], center = true);
                translate([0, 0, sponson_h - 0.6])
                    cube([sponson_x * 2 - 1.8, hull_len - 3.4, 1.2], center = true);
            }
            if (max_lower_x < 11.5) {
                for (side = [-1, 1]) {
                    translate([side * (max_lower_x + 5.5), 0, MCP_FENDER_Z / 2 - 0.05])
                        cube([11.0, hull_len + 4.0, MCP_FENDER_Z + 0.1], center = true);
                }
            }
        }

        // 2. Sloped Armored Command Bunker Superstructure (zero gun barrels!)
        difference() {
            union() {
                // Main sloped armored command hull
                hull() {
                    translate([0, 0.0, sponson_h + 0.4])
                        cube([16.8, 25.0, 1.4], center = true);
                    translate([0, -0.4, sponson_h + 5.8])
                        cube([14.2, 21.0, 1.4], center = true);
                }
                // Overhanging armored roof eave cap (echoes command_post.scad!)
                translate([0, -0.4, sponson_h + 6.7])
                    cube([15.2, 22.0, 1.1], center = true);
            }

            // Recessed forward armored observation bridge window slit (+Y prow!)
            translate([0, 11.4, sponson_h + 3.6])
                cube([11.2, 3.2, 2.4], center = true);

            // Recessed armored side comm-bay viewport louvers
            for (side = [-1, 1]) {
                for (iy = [-4.2, 2.8]) {
                    translate([side * 7.8, iy, sponson_h + 3.4])
                        cube([2.4, 4.4, 1.8], center = true);
                }
            }

            // Recessed rear armored blast-door alcove (-Y tail)
            translate([0, -11.4, sponson_h + 3.0])
                cube([7.0, 3.2, 4.4], center = true);
        }

        // Forward bridge window vertical armored mullions (adds crisp front detail + support!)
        for (mx = [-3.2, 0, 3.2]) {
            translate([mx, 10.6, sponson_h + 3.6])
                cube([1.0, 1.6, 2.6], center = true);
        }

        // Ribbed armored rear blast door seated cleanly into the back wall of the alcove!
        translate([0, -10.4, sponson_h + 2.9]) {
            cube([6.6, 2.2, 4.4], center = true);
            for (dx = [-2.0, 0, 2.0])
                translate([dx, -1.1, 0])
                    cube([0.8, 0.8, 4.0], center = true);
        }

        // 3. Slight Low-Profile Square Armored Protrusion on Front Roof Deck (above bridge visor)
        translate([0, 6.4, sponson_h + 7.25]) {
            hull() {
                translate([0, 0, -0.1])
                    cube([6.6, 6.6, 0.2], center = true);
                translate([0, 0, 1.25])
                    cube([5.8, 5.8, 0.2], center = true);
            }
        }

        // 4. Twin Armored Comm / Sensor Domes on Right Roof Deck (family match to CP!)
        translate([4.6, -0.2, sponson_h + 7.1]) {
            cylinder(h = 2.0, r1 = 2.45, r2 = 2.15, $fn = 28);
            translate([0, 0, 2.0])
                scale([1, 1, 0.75])
                    sphere(r = 2.15, $fn = 28);
        }
        translate([5.0, -5.4, sponson_h + 7.1]) {
            cylinder(h = 1.5, r1 = 1.85, r2 = 1.60, $fn = 24);
            translate([0, 0, 1.5])
                scale([1, 1, 0.75])
                    sphere(r = 1.60, $fn = 24);
        }

        // 5. Low-Mounted Gimbal Parabolic Radar Dish (bottom rim seats directly on roof, matching command_post.scad!)
        translate([-2.2, -5.8, sponson_h + 6.6]) {
            // Compact sturdy octagonal armored pedestal & gimbal axle
            cylinder(h = 1.8, r1 = 2.5, r2 = 1.9, $fn = 8);
            translate([0, 0, 1.55])
                rotate([0, 90, 0])
                    cylinder(h = 4.2, r = 1.2, center = true, $fn = 16);
            // Tilted parabolic radar dish lowered so its bottom lip rests squarely on the roof (z = sponson_h + 7.25)
            translate([0, 0.4, 1.68])
                rotate([-38, 0, 0]) {
                    difference() {
                        cylinder(h = 2.5, r1 = 2.6, r2 = 5.2, $fn = 36);
                        translate([0, 0, 1.1])
                            cylinder(h = 1.8, r1 = 1.8, r2 = 4.1, $fn = 36);
                    }
                    // Rear armored receiver housing
                    translate([0, 0, -0.5])
                        cube([3.2, 3.2, 1.4], center = true);
                    // Chunky central receiver feed horn
                    translate([0, 0, 1.0])
                        cylinder(h = 2.8, r1 = 1.25, r2 = 0.75, $fn = 12);
                }
        }
    }
}

module mobile_cp() {
    scale(ARMOR_SCALE)
    union() {
        for (side = [-1, 1]) {
            translate([side * MCP_SPONSON_X, 0, 0])
                mcp_track_sponson(side = side);
        }
        mcp_core_raw(max_lower_x = 13.0);
    }
}

// Self-supporting 45-deg tapered wedge under each gold top armor fender
module mcp_fender_wedge(side = 1, x_in = 5.4, x_bot = 5.99, x_top = 9.40, y_bot = 10.6, y_top = 13.4, z_bot = MCP_BRIDGE_H, z_top = MCP_FENDER_Z + 0.2) {
    hull() {
        translate([side * (x_in + x_bot) / 2, 0, z_bot + 0.01])
            cube([x_bot - x_in, y_bot * 2, 0.02], center = true);
        translate([side * (x_in + x_top) / 2, 0, z_top - 0.01])
            cube([x_top - x_in, y_top * 2, 0.02], center = true);
    }
}

module mcp_split_body() {
    slot_yc  = (MCP_BRIDGE_Y1 + MCP_BRIDGE_Y2) / 2;
    slot_len = (MCP_BRIDGE_Y2 - MCP_BRIDGE_Y1) + 2 * MCP_FIT_CLEAR;
    slot_h   = MCP_BRIDGE_H + MCP_Z_CLEAR;
    entry_c  = 0.35;

    scale(ARMOR_SCALE)
    difference() {
        union() {
            mcp_core_raw(max_lower_x = MCP_SPLIT_X - MCP_FIT_CLEAR);

            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * MCP_SPONSON_X, 0, 0])
                            mcp_track_sponson(side = side);
                    }
                }
                translate([0, 0, MCP_FENDER_Z + 5.0])
                    cube([32.0, MCP_HULL_LEN + 2.0, 10.0], center = true);
            }

            for (side = [-1, 1]) {
                mcp_fender_wedge(side = side);
            }
        }

        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([26, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([26, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([26, slot_len, 0.02], center = true);
            }
        }
    }
}

module mcp_split_treads() {
    bridge_yc  = (MCP_BRIDGE_Y1 + MCP_BRIDGE_Y2) / 2;
    bridge_len = MCP_BRIDGE_Y2 - MCP_BRIDGE_Y1;
    chamfer    = 0.35;

    scale(ARMOR_SCALE)
    union() {
        difference() {
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * MCP_SPONSON_X, 0, 0])
                            mcp_track_sponson(side = side);
                    }
                }
                translate([0, 0, MCP_TREAD_Z / 2])
                    cube([32.0, MCP_HULL_LEN + 2.0, MCP_TREAD_Z], center = true);
            }

            translate([0, 0, MCP_TREAD_Z / 2 + 0.5])
                cube([MCP_SPLIT_X * 2, MCP_HULL_LEN + 2.0, MCP_TREAD_Z + 2.0], center = true);

            for (side = [-1, 1]) {
                mcp_fender_wedge(
                    side  = side,
                    x_in  = 5.8,
                    x_bot = MCP_SPLIT_X + 0.05,
                    x_top = 9.60,
                    y_bot = 10.9,
                    y_top = 13.7,
                    z_bot = MCP_BRIDGE_H,
                    z_top = MCP_TREAD_Z + 0.15
                );
            }
        }

        hull() {
            translate([0, bridge_yc, (MCP_BRIDGE_H - chamfer) / 2])
                cube([MCP_SPONSON_X * 2 + 1.2, bridge_len, MCP_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, MCP_BRIDGE_H - 0.01])
                cube([MCP_SPONSON_X * 2 + 1.2, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    mobile_cp();
} else if (PART == "split_body") {
    mcp_split_body();
} else if (PART == "split_treads") {
    mcp_split_treads();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) render() mcp_split_body();
    color(PREVIEW_GRAY) render() mcp_split_treads();
} else if (PART == "exploded") {
    translate([0, 0, 10])
        color(PREVIEW_GOLD) mcp_split_body();
    color(PREVIEW_GRAY) mcp_split_treads();
} else if (PART == "print_plate") {
    translate([-16, 0, 0])
        color(PREVIEW_GOLD) mcp_split_body();
    translate([16, 0, 0])
        color(PREVIEW_GRAY) mcp_split_treads();
}
