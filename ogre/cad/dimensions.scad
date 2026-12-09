// Shared parametric dimensions for OGRE on Heroscape terrain (PLA FDM)
// All units in millimeters. Target nozzle: 0.4 mm, layer height: 0.20 mm.

// --- Heroscape Terrain Reference ---
HEROSCAPE_HEX_FTF = 44.45;  // 1.75 in flat-to-flat pitch

// --- Conventional Armor Scale Factor ---
ARMOR_SCALE       = 0.95;   // Uniform 5% reduction for Heavy Tank, Missile Tank, GEV, Howitzer

// --- Geometry Helpers ---
// Circumradius of a regular hexagon from its flat-to-flat width.
// With $fn=6, circle(r=hex_r(ftf), $fn=6) has flat edges at +Y (North/Front) and -Y.
function hex_r(ftf) = ftf / sqrt(3);

module hex2d(ftf) {
    circle(r = hex_r(ftf), $fn = 6);
}
