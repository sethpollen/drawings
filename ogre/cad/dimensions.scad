// Shared parametric dimensions for OGRE on Heroscape terrain (PLA FDM)
// All units in millimeters. Target nozzle: 0.4 mm, layer height: 0.20 mm.

// --- Heroscape Terrain Reference ---
HEROSCAPE_HEX_FTF     = 44.45;  // 1.75 in flat-to-flat pitch
HEROSCAPE_HEX_EDGE    = HEROSCAPE_HEX_FTF / sqrt(3); // ~25.663 mm vertex-to-vertex hexside
HEROSCAPE_TROUGH_W    = 5.8;    // Measured rectangular channel width between adjacent hex plateaus
HEROSCAPE_PLATEAU_FTF = HEROSCAPE_HEX_FTF - HEROSCAPE_TROUGH_W; // ~38.65 mm raised hex plateau flat-to-flat
HEROSCAPE_TROUGH_D    = 1.55;   // Raised plateau height / channel depth (~1.5-1.6 mm)

// --- Conventional Armor Scale Factor ---
ARMOR_SCALE       = 0.95;   // Uniform 5% reduction for Heavy Tank, Missile Tank, GEV, Howitzer

// --- Two-Color Split Preview Palette ---
PREVIEW_GOLD      = [0.85, 0.66, 0.18]; // Main upper vehicle body
PREVIEW_GRAY      = [0.48, 0.50, 0.54]; // Lower cradle / base / accent parts

// --- Geometry Helpers ---
// Circumradius of a regular hexagon from its flat-to-flat width.
// With $fn=6, circle(r=hex_r(ftf), $fn=6) has flat edges at +Y (North/Front) and -Y.
function hex_r(ftf) = ftf / sqrt(3);

module hex2d(ftf) {
    circle(r = hex_r(ftf), $fn = 6);
}
