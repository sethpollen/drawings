// OGRE Status Disk — Flat Coin-Reeded Stackable Token (PLA FDM, 0.4 mm nozzle, support-free)
//
// Sizing rationale (measured directly from stl/*.stl & Heroscape terrain):
//   - Armor z=0 contact circles: Missile Tank 28.37 mm, Howitzer 29.45 mm,
//     Heavy Tank 29.57 mm, GEV 29.67 mm.
//   - Flat top/bottom face diameter: 31.28 mm (every armor unit sits 100%
//     flat on the top face with 0.81-1.46 mm radial margin).
//   - Outer reeded diameter: 32.48 mm — compact, low-footprint coin with
//     3.09 mm clear margin inside the 38.65 mm Heroscape raised hex plateau.
//   - Thickness: 2.40 mm (12 layers @ 0.20 mm) — sleek coin profile; a 2-disk
//     enemy-turn stack is 4.80 mm tall with a crisp 1.20 mm shadow V-groove
//     between the chamfered edges so 1 vs. 2 disks reads at a glance.
//
// Tactile & visual details (100% support-free, completely symmetric/reversible):
//   1. 54-flute dime-style edge reeding (0.55 mm depth, 1.89 mm pitch).
//   2. 0.60 mm 45-deg top & bottom coin chamfers (> REED_DEPTH -> pure smooth
//      Ø31.28 mm flat faces on both sides, effortless fingernail pickup, no
//      elephant's foot, and a sharp V-groove seam when stacked).

include <dimensions.scad>

// --- Tunable Parameters (mm) ---
DISK_DIAMETER  = 32.48;  // Outer peak diameter across reeds (+1.5% from 32.0 mm)
DISK_HEIGHT    = 2.4;    // Total disk thickness (12 layers @ 0.20 mm)

REED_COUNT     = 54;     // Divisible by 6 (hex-symmetric); ~1.89 mm pitch
REED_DEPTH     = 0.55;   // Radial peak-to-valley depth (crisp on 0.4 mm nozzle)
REED_SAMPLES   = 8;      // Polygon samples per flute (432 perimeter vertices)

EDGE_CHAMFER   = 0.60;   // 45-deg top & bottom bevel (> REED_DEPTH -> smooth flat faces)

// --- 2D Reeded Perimeter ---
module reeded_disk_2d(d = DISK_DIAMETER, n = REED_COUNT, depth = REED_DEPTH, sp = REED_SAMPLES) {
    r_mid = d / 2 - depth / 2;
    amp   = depth / 2;
    total = n * sp;
    pts = [
        for (i = [0 : total - 1])
            let (
                a = 360 * i / total,
                r = r_mid + amp * cos(n * a)
            )
            [r * cos(a), r * sin(a)]
    ];
    polygon(points = pts);
}

// --- Chamfered Coin Envelope (revolved 45-deg top & bottom bevels) ---
module coin_envelope(d = DISK_DIAMETER, h = DISK_HEIGHT, c = EDGE_CHAMFER) {
    r_out = d / 2;
    r_ch  = r_out - c;
    rotate_extrude($fn = 120)
        polygon(points = [
            [0,     0],
            [r_ch,  0],
            [r_out, c],
            [r_out, h - c],
            [r_ch,  h],
            [0,     h]
        ]);
}

// --- Complete Status Disk ---
module status_disk() {
    intersection() {
        linear_extrude(height = DISK_HEIGHT)
            reeded_disk_2d();
        coin_envelope();
    }
}

// Render single disk sitting flat on z = 0
status_disk();
