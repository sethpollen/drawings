// Shared parametric dimensions for OGRE on Heroscape terrain (PLA FDM)
// All units in millimeters. Target nozzle: 0.4 mm, layer height: 0.20 mm.

// --- Heroscape Terrain Reference ---
HEROSCAPE_HEX_FTF = 44.45;  // 1.75 in flat-to-flat pitch

// --- Conventional Armor Scale Factor ---
ARMOR_SCALE       = 0.95;   // Uniform 5% reduction for Heavy Tank, Missile Tank, GEV, Howitzer

// --- Infantry Squad Cube (10.0 mm true cube) ---
INF_CUBE_SIZE     = 10.0;   // True 10.0 x 10.0 x 10.0 mm cube
INF_EDGE_CHAMFER  = 0.50;   // Durable chamfered outer edges
INF_GREEBLE_DEPTH = 0.55;   // Side recess depth (crisp on 0.4 mm nozzle)
INF_INSERT_DEPTH  = 2.0;    // Top pocket depth for glued contrasting-color facing insert
INF_INSERT_CLEAR  = 0.22;   // Per-side glue clearance for the top facing insert
INF_INSERT_PROUD  = 0.0;    // 0.0 = flush 10.0 mm top (stackable); set 0.3 for raised tactile chevron
INF_CHEV_W        = 6.2;    // Top facing chevron width (scaled for 10.0 mm cube)
INF_CHEV_L        = 6.2;    // Top facing chevron length
INF_CHEV_ARM      = 2.85;   // Top facing chevron arm thickness

// --- Geometry Helpers ---
// Circumradius of a regular hexagon from its flat-to-flat width.
// With $fn=6, circle(r=hex_r(ftf), $fn=6) has flat edges at +Y (North/Front) and -Y.
function hex_r(ftf) = ftf / sqrt(3);

module hex2d(ftf) {
    circle(r = hex_r(ftf), $fn = 6);
}

// Directional sci-fi chevron polygon centered around origin, pointing +Y
// Parallel-arm chunky chevron: l = total length, w = total width, arm_dy = vertical arm thickness
module chevron_2d(w = 6.8, l = 6.8, arm_dy = 3.1, inset = 0.0) {
    slope_dy = l - arm_dy;
    offset(delta = -inset)
        polygon([
            [ 0,     l/2],
            [ w/2,   l/2 - slope_dy],
            [ w/2,  -l/2],
            [ 0,     l/2 - arm_dy],
            [-w/2,  -l/2],
            [-w/2,   l/2 - slope_dy]
        ]);
}
