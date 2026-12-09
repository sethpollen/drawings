// Inter-Hex Rubble Ridge for OGRE on Heroscape Terrain (PLA FDM, support-free)
// Clean geometric prism designed to sit inside the measured 5.8 mm rectangular channel
// between adjacent Heroscape hex plateaus.
//
// Geometry:
//   - Rectangular channel keel (5.2 mm wide -> 0.30 mm drop-in clearance per side inside 5.8 mm trough,
//     with a 0.35 mm bottom elephant's-foot chamfer on z = 0)
//   - Clean ~59-deg hipped triangular prism above the trough (1.0 mm flat crest at z = 5.0 mm,
//     ~3.45 mm proud above the hex plateau)
//   - 120-deg Voronoi-mitred ends (~24.55 mm vs 25.66 mm hex edge) so 2-way corners,
//     crater rings, and 3-way Y-junctions meet cleanly without colliding.

include <dimensions.scad>

// --- Tunable Channel & Prism Parameters (mm) ---
RIDGE_CHANNEL_CLEAR = 0.30; // Per-side drop-in clearance inside the 5.8 mm rectangular channel
RIDGE_BASE_W        = HEROSCAPE_TROUGH_W - 2 * RIDGE_CHANNEL_CLEAR; // 5.2 mm rectangular keel width
RIDGE_BED_CHAMFER   = 0.35; // 45-deg elephant's-foot relief chamfer at z = 0
RIDGE_TROUGH_D      = HEROSCAPE_TROUGH_D; // 1.55 mm rectangular keel wall height
RIDGE_CREST_W       = 1.0;  // Narrow flat top crest width (durable on 0.4 mm nozzle)
RIDGE_HEIGHT        = 5.0;  // Total height from z = 0 (~3.45 mm proud above hex plateau)
RIDGE_VERTEX_CLEAR  = 0.48; // Perpendicular clearance from each 120-deg vertex Voronoi bisector

// Effective tip half-length along the hexside (vertex is at +/- HEROSCAPE_HEX_EDGE / 2 = +/- 12.832 mm)
RIDGE_TIP_X = HEROSCAPE_HEX_EDGE / 2 - RIDGE_VERTEX_CLEAR / sin(60); // ~12.28 mm -> total length ~24.55 mm

// Elongated 120-deg pointed hexagon 2D profile of width `w` whose angled ends
// run parallel to the 120-deg hex-vertex bisectors (guaranteed Y-junction clearance).
module ridge_voronoi_2d(w, tip_x = RIDGE_TIP_X) {
    hw = w / 2;
    shoulder_x = max(0.1, tip_x - hw / tan(60));
    polygon([
        [-tip_x,       0],
        [-shoulder_x, -hw],
        [ shoulder_x, -hw],
        [ tip_x,       0],
        [ shoulder_x,  hw],
        [-shoulder_x,  hw]
    ]);
}

module rubble_ridge() {
    // End-hip setback matched to side-face slope so all prism faces meet cleanly at ~59 deg
    side_run = (RIDGE_BASE_W - RIDGE_CREST_W) / 2;
    crest_tip_x = RIDGE_TIP_X - side_run;

    union() {
        // 1. Subtle 45-deg bottom elephant's-foot relief chamfer (z = 0 .. RIDGE_BED_CHAMFER)
        hull() {
            linear_extrude(height = 0.01)
                ridge_voronoi_2d(RIDGE_BASE_W - 2 * RIDGE_BED_CHAMFER, tip_x = RIDGE_TIP_X - RIDGE_BED_CHAMFER);
            translate([0, 0, RIDGE_BED_CHAMFER])
                linear_extrude(height = 0.01)
                    ridge_voronoi_2d(RIDGE_BASE_W);
        }

        // 2. Vertical rectangular channel keel (z = RIDGE_BED_CHAMFER .. RIDGE_TROUGH_D)
        translate([0, 0, RIDGE_BED_CHAMFER])
            linear_extrude(height = RIDGE_TROUGH_D - RIDGE_BED_CHAMFER + 0.01)
                ridge_voronoi_2d(RIDGE_BASE_W);

        // 3. Clean hipped triangular prism above channel (z = RIDGE_TROUGH_D .. RIDGE_HEIGHT)
        hull() {
            translate([0, 0, RIDGE_TROUGH_D])
                linear_extrude(height = 0.01)
                    ridge_voronoi_2d(RIDGE_BASE_W);
            translate([0, 0, RIDGE_HEIGHT - 0.01])
                linear_extrude(height = 0.01)
                    ridge_voronoi_2d(RIDGE_CREST_W, tip_x = crest_tip_x);
        }
    }
}

rubble_ridge();
