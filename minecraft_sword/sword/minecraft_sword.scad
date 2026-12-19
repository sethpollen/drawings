// Parametric Multi-Color 3D-Printable Vanilla Minecraft Sword (16x16 Pixel Grid)
// Engineered for 0.4 mm nozzle FDM printing + glue assembly:
//   - Print 1x `sword_black_frame.stl`        (Black filament, single solid piece; enable
//                                              build-plate supports for bottom pocket ceilings)
//   - Print 2x `sword_light_blue_inserts.stl` (Light Blue filament, zero supports: 1 blade + 5 tiles)
//   - Print 2x `sword_brown_inserts.stl`      (Brown filament, zero supports: 3 handle tiles)
//
// Assembly:
//   Glue the light blue and brown inserts into the top & bottom pockets of the single-piece
//   black frame. Every insert seats flat against the 3.0 mm central black web with 0.20 mm
//   per-side XY clearance and protrudes +3.00 mm proud of the black border on both sides.

// --- Selector (override when exporting individual print plates) ---
// Options: "assembly", "black_frame", "light_blue_inserts", "brown_inserts", "solid_one_piece"
part = "assembly";

// --- Primary Parametric Dimensions ---
length_inches    = 8.0;                   // Nominal unchamfered tip-to-pommel length (inches)
length_mm        = length_inches * 25.4;  // 203.2 mm nominal
chamfer_depth_mm = 0.75;                  // 45-deg edge chamfer & matching V-groove depth (mm)

// Derived exact cube size: 16x16 diagonal = 16 * sqrt(2) pixels = length_mm
pixel_mm     = length_mm / (16.0 * sqrt(2.0)); // ~8.9803 mm
thickness_mm = pixel_mm;                       // Cubic black perimeter pixels (~8.9803 mm)
grid_span    = 16.0 * pixel_mm;

// --- Multi-Color Split & 0.4 mm FDM Tolerance Parameters ---
web_thickness_mm = 3.00;                  // Solid central black core web between top & bottom pockets
clearance_mm     = 0.20;                  // Per-side XY glue-in clearance for 0.4 mm nozzle (mm)
protrusion_mm    = 2.60;                  // Insert protrusion above black border on each face (mm)

pocket_depth_mm  = (thickness_mm - web_thickness_mm) / 2.0; // ~2.9901 mm deep on top & bottom
web_z_bot        = pocket_depth_mm;                          // ~2.9901 mm (bottom pocket ceiling)
web_z_top        = thickness_mm - pocket_depth_mm;           // ~5.9901 mm (top pocket floor)
insert_height_mm = pocket_depth_mm + protrusion_mm;          // ~5.9901 mm total insert height

// Color-coded 16x16 canonical vanilla Minecraft Diamond Sword map (row 0 = top, col 0 = left)
//   '.' = empty
//   'K' = Black perimeter (46 pixels)
//   'B' = Light Blue diamond blade + crossguard + pommel jewel (33 pixels: 28 blade + 5 singles)
//   'W' = Brown wood handle (3 pixels: 3 singles)
color_grid = [
    ".............KKK", // row  0 (blade tip)
    "............KBBK", // row  1
    "...........KBBBK", // row  2
    "..........KBBBK.", // row  3
    ".........KBBBK..", // row  4
    "........KBBBK...", // row  5
    "..KK...KBBBK....", // row  6 (crossguard upper wing tip + blade)
    "..KBK.KBBBK.....", // row  7
    "...KBKBBBK......", // row  8
    "....KBBBK.......", // row  9
    "....KBBK........", // row 10 (crossguard center)
    "...KWKKBK.......", // row 11 (handle + crossguard lower wing)
    "..KWK..KBK......", // row 12
    "KKWK....KK......", // row 13 (pommel/handle + crossguard lower wing tip)
    "KBK.............", // row 14 (pommel jewel)
    "KKK............."  // row 15 (pommel corner)
];

function cell_char(px, py) =
    (px >= 0 && px < 16 && py >= 0 && py < 16) ? color_grid[15 - py][px] : ".";

function is_solid(px, py) = cell_char(px, py) != ".";
function is_black(px, py) = cell_char(px, py) == "K";
function is_blue(px, py)  = cell_char(px, py) == "B";
function is_brown(px, py) = cell_char(px, py) == "W";

function is_single_blue(px, py) =
    is_blue(px, py) && !is_blue(px-1, py) && !is_blue(px+1, py) &&
    !is_blue(px, py-1) && !is_blue(px, py+1);

function is_blade_blue(px, py) = is_blue(px, py) && !is_single_blue(px, py);

// Exact CCW boundary corners of the 28-pixel blade+crossguard-center region (pixel-grid units)
blade_outline_px = [
    [5, 5], [7, 5], [7, 6], [8, 6], [8, 7], [9, 7], [9, 8], [10, 8],
    [10, 9], [11, 9], [11, 10], [12, 10], [12, 11], [13, 11], [13, 12], [14, 12],
    [14, 13], [15, 13], [15, 15], [13, 15], [13, 14], [12, 14], [12, 13], [11, 13],
    [11, 12], [10, 12], [10, 11], [9, 11], [9, 10], [8, 10], [8, 9], [7, 9],
    [7, 8], [6, 8], [6, 7], [5, 7]
];

function unit_vec(v) = v / norm(v);

// Convert an orthogonal pixel-grid loop into a chamfered 2D polygon (every 90-deg corner beveled by c)
function chamfer_ortho_loop(pts_px, c) =
    let(n = len(pts_px))
    [
        for (i = [0 : n - 1])
            let(
                p_prev = pts_px[(i + n - 1) % n] * pixel_mm,
                p_curr = pts_px[i] * pixel_mm,
                p_next = pts_px[(i + 1) % n] * pixel_mm,
                d_in   = unit_vec(p_curr - p_prev),
                d_out  = unit_vec(p_next - p_curr)
            )
            each [p_curr - d_in * c, p_curr + d_out * c]
    ];

// Analytical uniform offset of a 2D polygon whose edges are orthogonal or 45-deg chamfers
function offset_chamfered_loop(pts, delta) =
    let(n = len(pts))
    [
        for (i = [0 : n - 1])
            let(
                p0 = pts[(i + n - 1) % n],
                p1 = pts[i],
                p2 = pts[(i + 1) % n],
                e1 = unit_vec(p1 - p0),
                e2 = unit_vec(p2 - p1),
                n1 = [e1[1], -e1[0]],
                n2 = [e2[1], -e2[0]],
                det = n1[0] * n2[1] - n1[1] * n2[0],
                vx  = (n2[1] - n1[1]) * delta / det,
                vy  = (n1[0] - n2[0]) * delta / det
            )
            [p1[0] + vx, p1[1] + vy]
    ];

function single_pixel_loop(px, py) = [
    [px, py], [px + 1, py], [px + 1, py + 1], [px, py + 1]
];

// Rotate -45 deg around centered 16x16 grid so sword length lies along X
module sword_world_transform() {
    rotate([0, 0, -45])
        translate([-grid_span / 2.0, -grid_span / 2.0, 0])
            children();
}

// ============================================================================
// Reusable exact watertight polyhedron builder for any 4-connected pixel subset
// ============================================================================
module pixel_region_beveled(pixel_list, mask_fn_mode, z_bot, z_top, bevel_bottom) {
    // mask_fn_mode: 0 = full sword, 1 = 28-px blade, 2 = black perimeter, 3 = single (0,0) tile
    function in_set(px, py) =
        (mask_fn_mode == 0) ? is_solid(px, py) :
        (mask_fn_mode == 1) ? is_blade_blue(px, py) :
        (mask_fn_mode == 2) ? is_black(px, py) :
                              (px == 0 && py == 0);

    function is_4way(gx, gy) =
        in_set(gx - 1, gy - 1) && in_set(gx, gy - 1) &&
        in_set(gx,     gy    ) && in_set(gx - 1, gy);

    c = chamfer_depth_mm;
    z_lo = bevel_bottom ? (z_bot + c) : z_bot;
    z_hi = z_top - c;

    X_BASE = 0;
    Y_BASE = 17 * 16 * 2 * 2;
    P_BASE = Y_BASE + 16 * 17 * 2 * 2;

    function x_idx(gx, py, y_end, zl) = X_BASE + (((gx * 16 + py) * 2 + y_end) * 2 + zl);
    function y_idx(px, gy, x_end, zl) = Y_BASE + (((px * 17 + gy) * 2 + x_end) * 2 + zl);

    x_pts = [
        for (gx = [0 : 16], py = [0 : 15], y_end = [0 : 1], zl = [0 : 1])
            [
                gx * pixel_mm,
                y_end == 0 ? (py * pixel_mm + c) : ((py + 1) * pixel_mm - c),
                zl == 0 ? z_lo : z_hi
            ]
    ];
    y_pts = [
        for (px = [0 : 15], gy = [0 : 16], x_end = [0 : 1], zl = [0 : 1])
            [
                x_end == 0 ? (px * pixel_mm + c) : ((px + 1) * pixel_mm - c),
                gy * pixel_mm,
                zl == 0 ? z_lo : z_hi
            ]
    ];
    p_pts = [
        for (p = pixel_list)
            let(
                x0 = p[0] * pixel_mm + c,
                x1 = (p[0] + 1) * pixel_mm - c,
                y0 = p[1] * pixel_mm + c,
                y1 = (p[1] + 1) * pixel_mm - c
            )
            each [
                [x0, y0, z_bot], [x1, y0, z_bot], [x1, y1, z_bot], [x0, y1, z_bot],
                [x0, y0, z_top], [x1, y0, z_top], [x1, y1, z_top], [x0, y1, z_top]
            ]
    ];

    juncs = [
        for (gy = [1 : 15], gx = [1 : 15])
            if (is_4way(gx, gy)) [gx, gy]
    ];

    p_faces = [
        for (k = [0 : len(pixel_list) - 1])
            let(
                px = pixel_list[k][0],
                py = pixel_list[k][1],
                base = P_BASE + 8 * k,
                pb00 = base + 0, pb10 = base + 1, pb11 = base + 2, pb01 = base + 3,
                pt00 = base + 4, pt10 = base + 5, pt11 = base + 6, pt01 = base + 7,
                sb0 = y_idx(px, py,     0, 0), sb1 = y_idx(px, py,     1, 0),
                st0 = y_idx(px, py,     0, 1), st1 = y_idx(px, py,     1, 1),
                nb0 = y_idx(px, py + 1, 0, 0), nb1 = y_idx(px, py + 1, 1, 0),
                nt0 = y_idx(px, py + 1, 0, 1), nt1 = y_idx(px, py + 1, 1, 1),
                wb0 = x_idx(px,     py, 0, 0), wb1 = x_idx(px,     py, 1, 0),
                wt0 = x_idx(px,     py, 0, 1), wt1 = x_idx(px,     py, 1, 1),
                eb0 = x_idx(px + 1, py, 0, 0), eb1 = x_idx(px + 1, py, 1, 0),
                et0 = x_idx(px + 1, py, 0, 1), et1 = x_idx(px + 1, py, 1, 1)
            )
            each concat(
                [
                    [pt00, pt01, pt11], [pt00, pt11, pt10],
                    [st0, pt00, pt10], [st0, pt10, st1],
                    [nt1, pt11, pt01], [nt1, pt01, nt0],
                    [wt1, pt01, pt00], [wt1, pt00, wt0],
                    [et0, pt10, pt11], [et0, pt11, et1],
                    [wt0, pt00, st0], [st1, pt10, et0], [et1, pt11, nt1], [nt0, pt01, wt1]
                ],
                [
                    [pb00, pb10, pb11], [pb00, pb11, pb01],
                    [sb0, sb1, pb10], [sb0, pb10, pb00],
                    [nb1, nb0, pb01], [nb1, pb01, pb11],
                    [wb1, wb0, pb00], [wb1, pb00, pb01],
                    [eb0, eb1, pb11], [eb0, pb11, pb10],
                    [wb0, sb0, pb00], [sb1, eb0, pb10], [eb1, nb1, pb11], [nb0, wb1, pb01]
                ],
                !in_set(px, py - 1) ? [ [sb0, st0, st1], [sb0, st1, sb1] ] : [],
                !in_set(px, py + 1) ? [ [nb1, nt1, nt0], [nb1, nt0, nb0] ] : [],
                !in_set(px - 1, py) ? [ [wb1, wt1, wt0], [wb1, wt0, wb0] ] : [],
                !in_set(px + 1, py) ? [ [eb0, et0, et1], [eb0, et1, eb1] ] : [],
                !is_4way(px,     py    ) ? [ [wb0, wt0, st0], [wb0, st0, sb0] ] : [],
                !is_4way(px + 1, py    ) ? [ [sb1, st1, et0], [sb1, et0, eb0] ] : [],
                !is_4way(px + 1, py + 1) ? [ [eb1, et1, nt1], [eb1, nt1, nb1] ] : [],
                !is_4way(px,     py + 1) ? [ [nb0, nt0, wt1], [nb0, wt1, wb1] ] : []
            )
    ];

    j_faces = [
        for (j = juncs)
            let(
                gx = j[0], gy = j[1],
                te = y_idx(gx,     gy,     0, 1), tn = x_idx(gx,     gy,     0, 1),
                tw = y_idx(gx - 1, gy,     1, 1), ts = x_idx(gx,     gy - 1, 1, 1),
                be = y_idx(gx,     gy,     0, 0), bn = x_idx(gx,     gy,     0, 0),
                bw = y_idx(gx - 1, gy,     1, 0), bs = x_idx(gx,     gy - 1, 1, 0)
            )
            each [
                [tw, tn, te], [tw, te, ts],
                [bw, bs, be], [bw, be, bn]
            ]
    ];

    polyhedron(points = concat(x_pts, y_pts, p_pts), faces = concat(p_faces, j_faces), convexity = 10);
}

// ============================================================================
// Pixel Lists
// ============================================================================
all_solid_pixels   = [for (py = [0:15], px = [0:15]) if (is_solid(px, py))       [px, py]];
blade_blue_pixels  = [for (py = [0:15], px = [0:15]) if (is_blade_blue(px, py))  [px, py]];
single_blue_pixels = [for (py = [0:15], px = [0:15]) if (is_single_blue(px, py)) [px, py]];
brown_pixels       = [for (py = [0:15], px = [0:15]) if (is_brown(px, py))       [px, py]];

// ============================================================================
// Part 1: Single 1x1 Colored Insert Tile (height = pocket_depth + 3.0 mm protrusion)
// ============================================================================
module single_tile_insert_local() {
    c  = chamfer_depth_mm;
    cl = clearance_mm;
    h  = insert_height_mm;
    oct_pts = offset_chamfered_loop(chamfer_ortho_loop(single_pixel_loop(0, 0), c), -cl);
    intersection() {
        pixel_region_beveled([[0, 0]], 3, 0.0, h, false);
        translate([0, 0, -0.5])
            linear_extrude(height = h + 1.0, convexity = 4)
                polygon(points = oct_pts);
    }
}

// ============================================================================
// Part 2: 28-Pixel Light Blue Blade + Crossguard-Center Insert (height = pocket_depth + 3.0 mm)
// ============================================================================
module blade_insert_local() {
    c  = chamfer_depth_mm;
    cl = clearance_mm;
    h  = insert_height_mm;
    blade_inset_pts = offset_chamfered_loop(chamfer_ortho_loop(blade_outline_px, c), -cl);
    intersection() {
        pixel_region_beveled(blade_blue_pixels, 1, 0.0, h, false);
        translate([0, 0, -0.5])
            linear_extrude(height = h + 1.0, convexity = 10)
                polygon(points = blade_inset_pts);
    }
}

// Exact CCW boundary corners of the full 82-pixel sword silhouette (for inset solid central web)
sword_outline_px = [
    [0, 0], [3, 0], [3, 2], [4, 2], [4, 3], [5, 3], [5, 4], [7, 4],
    [7, 3], [8, 3], [8, 2], [10, 2], [10, 4], [9, 4], [9, 5], [8, 5],
    [8, 6], [9, 6], [9, 7], [10, 7], [10, 8], [11, 8], [11, 9], [12, 9],
    [12, 10], [13, 10], [13, 11], [14, 11], [14, 12], [15, 12], [15, 13], [16, 13],
    [16, 16], [13, 16], [13, 15], [12, 15], [12, 14], [11, 14], [11, 13], [10, 13],
    [10, 12], [9, 12], [9, 11], [8, 11], [8, 10], [7, 10], [7, 9], [6, 9],
    [6, 8], [5, 8], [5, 9], [4, 9], [4, 10], [2, 10], [2, 8], [3, 8],
    [3, 7], [4, 7], [4, 5], [3, 5], [3, 4], [2, 4], [2, 3], [0, 3]
];

black_pixels = [for (py = [0:15], px = [0:15]) if (is_black(px, py)) [px, py]];

// Grid corners where two black pixels meet diagonally (either between two pockets, or along
// the stepped diagonal outer perimeter where one side is a colored pocket and the other is empty)
function is_diag_black_bridge_nw_se(gx, gy) =
    is_black(gx - 1, gy) && is_black(gx, gy - 1) &&
    !is_black(gx - 1, gy - 1) && !is_black(gx, gy) &&
    (is_solid(gx - 1, gy - 1) || is_solid(gx, gy));

function is_diag_black_bridge_sw_ne(gx, gy) =
    is_black(gx - 1, gy - 1) && is_black(gx, gy) &&
    !is_black(gx - 1, gy) && !is_black(gx, gy - 1) &&
    (is_solid(gx - 1, gy) || is_solid(gx, gy - 1));

// ============================================================================
// Part 3: Single-Piece Monolithic Black Frame (print 1x, full thickness 8.98 mm)
// Built additively (zero coplanar boolean tangencies):
//   1. All 46 black perimeter cubes with full 12-edge 0.75 mm chamfers
//   2. Solid 3.00 mm central black backing web spanning all 82 pixels (z = 2.99..5.99)
//   3. Clean 1.06 mm vertical diagonal bridges sealing all diagonal black-to-black joints
// ============================================================================
module black_frame_part() {
    c = chamfer_depth_mm;
    // Central web strictly buried 0.80 mm inside the outer perimeter walls (zero poke-through)
    web_pts = offset_chamfered_loop(chamfer_ortho_loop(sword_outline_px, c), -0.80);
    // Bridge width across pocket-to-pocket diagonal = c * sqrt(2) (~1.061 mm);
    // extends 0.60 mm into each of the two diagonally adjacent black cubes so union is strictly overlapping
    bridge_w = c * sqrt(2.0);
    bridge_l = c * sqrt(2.0) + 1.20;

    sword_world_transform() {
        union() {
            // 1. All 46 black perimeter cubes (exact 12-edge chamfered polyhedron)
            pixel_region_beveled(black_pixels, 2, 0.0, thickness_mm, true);

            // 2. Solid 3.00 mm central core web (pocket floor on top, pocket ceiling on bottom)
            translate([0, 0, web_z_bot])
                linear_extrude(height = web_thickness_mm, convexity = 10)
                    polygon(points = web_pts);

            // 3. Vertical diagonal bridges between diagonally touching black cubes (z = c .. thickness - c)
            for (gy = [1 : 15], gx = [1 : 15]) {
                if (is_diag_black_bridge_nw_se(gx, gy)) {
                    translate([gx * pixel_mm, gy * pixel_mm, c])
                        rotate([0, 0, -45])
                            translate([-bridge_l / 2.0, -bridge_w / 2.0, 0])
                                cube([bridge_l, bridge_w, thickness_mm - 2.0 * c]);
                }
                if (is_diag_black_bridge_sw_ne(gx, gy)) {
                    translate([gx * pixel_mm, gy * pixel_mm, c])
                        rotate([0, 0, 45])
                            translate([-bridge_l / 2.0, -bridge_w / 2.0, 0])
                                cube([bridge_l, bridge_w, thickness_mm - 2.0 * c]);
                }
            }
        }
    }
}

// ============================================================================
// Print-Ready Plate Layouts (flat on Z = 0, zero supports)
// ============================================================================
module light_blue_inserts_plate() {
    sword_world_transform()
        blade_insert_local();

    spacing = pixel_mm + 4.0;
    for (i = [0 : 4]) {
        translate([-2.0 * spacing + i * spacing - pixel_mm / 2.0, -34.0 - pixel_mm / 2.0, 0])
            single_tile_insert_local();
    }
}

module brown_inserts_plate() {
    spacing = pixel_mm + 4.0;
    for (i = [0 : 2]) {
        translate([-1.0 * spacing + i * spacing - pixel_mm / 2.0, -pixel_mm / 2.0, 0])
            single_tile_insert_local();
    }
}

// ============================================================================
// Full Color-Coded Assembled Preview (1-piece black frame + top & bottom +3mm inserts)
// ============================================================================
module assembled_sword_preview() {
    color([0.14, 0.15, 0.17])
        black_frame_part();

    // Top inserts (seated on z = web_z_top, protruding +3.0 mm to z = thickness_mm + 3.0 mm)
    sword_world_transform() {
        translate([0, 0, web_z_top]) {
            color([0.28, 0.86, 0.82]) {
                blade_insert_local();
                for (p = single_blue_pixels)
                    translate([p[0] * pixel_mm, p[1] * pixel_mm, 0])
                        single_tile_insert_local();
            }
            color([0.56, 0.36, 0.21]) {
                for (p = brown_pixels)
                    translate([p[0] * pixel_mm, p[1] * pixel_mm, 0])
                        single_tile_insert_local();
            }
        }
    }

    // Bottom inserts (seated against z = web_z_bot, protruding -3.0 mm to z = -3.0 mm)
    translate([0, 0, thickness_mm])
        rotate([180, 0, 0])
            sword_world_transform() {
                translate([0, 0, web_z_top]) {
                    color([0.28, 0.86, 0.82]) {
                        blade_insert_local();
                        for (p = single_blue_pixels)
                            translate([p[0] * pixel_mm, p[1] * pixel_mm, 0])
                                single_tile_insert_local();
                    }
                    color([0.56, 0.36, 0.21]) {
                        for (p = brown_pixels)
                            translate([p[0] * pixel_mm, p[1] * pixel_mm, 0])
                                single_tile_insert_local();
                    }
                }
            }
}

// ============================================================================
// Dispatch
// ============================================================================
if (part == "assembly") {
    assembled_sword_preview();
} else if (part == "black_frame") {
    black_frame_part();
} else if (part == "light_blue_inserts") {
    light_blue_inserts_plate();
} else if (part == "brown_inserts") {
    brown_inserts_plate();
} else if (part == "solid_one_piece") {
    sword_world_transform()
        pixel_region_beveled(all_solid_pixels, 0, 0.0, thickness_mm, true);
}
