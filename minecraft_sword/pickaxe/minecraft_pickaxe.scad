// Parametric Multi-Color 3D-Printable Vanilla Minecraft Pickaxe (16x16 Pixel Grid)
// Exact companion piece to `minecraft_sword.scad` — identical pixel cube scale, chamfers,
// grooves, clearances, and +2.60 mm insert protrusion for 0.4 mm nozzle FDM printing:
//   - Print 1x `pickaxe_black_frame.stl`        (Black filament, single solid piece; enable
//                                                build-plate supports for bottom pocket ceilings)
//   - Print 2x `pickaxe_light_blue_inserts.stl` (Light Blue filament, zero supports: 1x 17-px head)
//   - Print 2x `pickaxe_brown_inserts.stl`      (Brown filament, zero supports: 9x handle tiles)

// --- Selector (override when exporting individual print plates) ---
// Options: "assembly", "black_frame", "light_blue_inserts", "brown_inserts", "solid_one_piece"
part = "assembly";

// --- Primary Parametric Dimensions (matched 1:1 with the Minecraft sword) ---
sword_length_inches = 8.0;                         // Reference 16x16 item diagonal (inches)
sword_length_mm     = sword_length_inches * 25.4;  // 203.2 mm reference
chamfer_depth_mm    = 0.75;                        // 45-deg edge chamfer & matching V-groove depth (mm)

// Exact matching cubic pixel size (~8.9803 mm on every axis)
pixel_mm     = sword_length_mm / (16.0 * sqrt(2.0));
thickness_mm = pixel_mm;                           // Cubic black perimeter pixels (~8.9803 mm)
grid_span    = 16.0 * pixel_mm;

// --- Multi-Color Split & 0.4 mm FDM Tolerance Parameters ---
web_thickness_mm = 3.00;                           // Solid central black core web
clearance_mm     = 0.20;                           // Per-side XY glue-in clearance for 0.4 mm nozzle
protrusion_mm    = 2.60;                           // Insert protrusion above black border on each face

pocket_depth_mm  = (thickness_mm - web_thickness_mm) / 2.0; // ~2.9901 mm deep on top & bottom
web_z_bot        = pocket_depth_mm;                          // ~2.9901 mm (bottom pocket ceiling)
web_z_top        = thickness_mm - pocket_depth_mm;           // ~5.9901 mm (top pocket floor)
insert_height_mm = pocket_depth_mm + protrusion_mm;          // ~5.5901 mm total insert height

// Exact canonical 16x16 vanilla Minecraft Diamond Pickaxe (13x13 active bounds: cols 2..14, rows 2..14)
//   '.' = empty
//   'K' = Black perimeter (44 pixels — exact 4-connected perimeter!)
//   'B' = Light Blue diamond pickaxe head (15 pixels — 1 single connected piece per side!)
//   'W' = Brown wood handle (8 pixels) + top-right wooden peg (1 pixel) = 9 identical 1x1 tiles per side
color_grid = [
    "................", // row  0
    "................", // row  1
    "......KKKKK.....", // row  2
    ".....KBBBBBKKK..", // row  3
    "......KKKKBBWK..", // row  4
    "..........KBBK..", // row  5
    ".........KWKBBK.", // row  6
    "........KWK.KBK.", // row  7
    ".......KWK..KBK.", // row  8
    "......KWK...KBK.", // row  9
    ".....KWK....KBK.", // row 10
    "....KWK......K..", // row 11
    "...KWK..........", // row 12
    "..KWK...........", // row 13
    "..KK............", // row 14
    "................"  // row 15
];

function cell_char(px, py) =
    (px >= 0 && px < 16 && py >= 0 && py < 16) ? color_grid[15 - py][px] : ".";

function is_solid(px, py) = cell_char(px, py) != ".";
function is_black(px, py) = cell_char(px, py) == "K";
function is_blue(px, py)  = cell_char(px, py) == "B";
function is_brown(px, py) = cell_char(px, py) == "W";

// Exact CCW boundary corners of the 15-pixel light blue pickaxe head (Y-up pixel-grid units)
head_outline_px = [
    [6, 12], [10, 12], [10, 11], [11, 11], [11, 10], [12, 10], [12, 9], [13, 9],
    [13, 5], [14, 5], [14, 10], [13, 10], [13, 11], [12, 11], [12, 12], [11, 12],
    [11, 13], [6, 13]
];

// Exact CCW boundary corners of the full 68-pixel pickaxe silhouette (Y-up pixel-grid units)
pickaxe_outline_px = [
    [2, 1], [4, 1], [4, 2], [5, 2], [5, 3], [6, 3], [6, 4], [7, 4],
    [7, 5], [8, 5], [8, 6], [9, 6], [9, 7], [10, 7], [10, 8], [11, 8],
    [11, 9], [12, 9], [12, 5], [13, 5], [13, 4], [14, 4], [14, 5], [15, 5],
    [15, 10], [14, 10], [14, 13], [11, 13], [11, 14], [6, 14], [6, 13], [5, 13],
    [5, 12], [6, 12], [6, 11], [10, 11], [10, 10], [9, 10], [9, 9], [8, 9],
    [8, 8], [7, 8], [7, 7], [6, 7], [6, 6], [5, 6], [5, 5], [4, 5],
    [4, 4], [3, 4], [3, 3], [2, 3]
];

function unit_vec(v) = v / norm(v);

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

// Rotate -45 deg around the exact symmetry axis (py - px = -1, centered at (8.5, 7.5))
// so handle runs symmetrically along Y = 0 toward -X and head faces +X
module pickaxe_world_transform() {
    rotate([0, 0, -45])
        translate([-8.5 * pixel_mm, -7.5 * pixel_mm, 0])
            children();
}

// ============================================================================
// Reusable exact watertight polyhedron builder for any 4-connected pixel subset
// ============================================================================
module pixel_region_beveled(pixel_list, mask_fn_mode, z_bot, z_top, bevel_bottom) {
    // mask_fn_mode: 0 = full pickaxe, 1 = 17-px blue head, 2 = black frame, 3 = single (0,0) tile
    function in_set(px, py) =
        (mask_fn_mode == 0) ? is_solid(px, py) :
        (mask_fn_mode == 1) ? is_blue(px, py) :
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
all_solid_pixels = [for (py = [0:15], px = [0:15]) if (is_solid(px, py)) [px, py]];
black_pixels     = [for (py = [0:15], px = [0:15]) if (is_black(px, py)) [px, py]];
blue_pixels      = [for (py = [0:15], px = [0:15]) if (is_blue(px, py))  [px, py]];
brown_pixels     = [for (py = [0:15], px = [0:15]) if (is_brown(px, py)) [px, py]];

// Diagonal black-to-black corners (between pockets or along stepped outer perimeter)
function is_diag_black_bridge_nw_se(gx, gy) =
    is_black(gx - 1, gy) && is_black(gx, gy - 1) &&
    !is_black(gx - 1, gy - 1) && !is_black(gx, gy) &&
    (is_solid(gx - 1, gy - 1) || is_solid(gx, gy));

function is_diag_black_bridge_sw_ne(gx, gy) =
    is_black(gx - 1, gy - 1) && is_black(gx, gy) &&
    !is_black(gx - 1, gy) && !is_black(gx, gy - 1) &&
    (is_solid(gx - 1, gy) || is_solid(gx, gy - 1));

// ============================================================================
// Part 1: Single 1x1 Brown Handle Tile Insert (height = pocket_depth + 2.60 mm)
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
// Part 2: 17-Pixel Light Blue Pickaxe Head Insert (1 single connected piece!)
// ============================================================================
module head_insert_local() {
    c  = chamfer_depth_mm;
    cl = clearance_mm;
    h  = insert_height_mm;
    head_inset_pts = offset_chamfered_loop(chamfer_ortho_loop(head_outline_px, c), -cl);
    intersection() {
        pixel_region_beveled(blue_pixels, 1, 0.0, h, false);
        translate([0, 0, -0.5])
            linear_extrude(height = h + 1.0, convexity = 10)
                polygon(points = head_inset_pts);
    }
}

// ============================================================================
// Part 3: Single-Piece Monolithic Black Frame (print 1x, full thickness 8.98 mm)
// ============================================================================
module black_frame_part() {
    c = chamfer_depth_mm;
    web_pts  = offset_chamfered_loop(chamfer_ortho_loop(pickaxe_outline_px, c), -0.80);
    bridge_w = c * sqrt(2.0);
    bridge_l = c * sqrt(2.0) + 1.20;

    pickaxe_world_transform() {
        union() {
            // 1. All 52 black perimeter & collar cubes (exact 12-edge chamfered polyhedron)
            pixel_region_beveled(black_pixels, 2, 0.0, thickness_mm, true);

            // 2. Solid 3.00 mm central core web (pocket floor on top, pocket ceiling on bottom)
            translate([0, 0, web_z_bot])
                linear_extrude(height = web_thickness_mm, convexity = 10)
                    polygon(points = web_pts);

            // 3. Clean 1.06 mm vertical diagonal bridges sealing all diagonal black-to-black joints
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
    // Center the single 17-pixel pickaxe head insert cleanly on the build plate
    translate([-35.0, 0, 0])
        pickaxe_world_transform()
            head_insert_local();
}

module brown_inserts_plate() {
    // 9 identical 1x1 brown handle tiles neatly arrayed in a 3x3 grid on the build plate
    spacing = pixel_mm + 4.0;
    for (row = [0 : 2], col = [0 : 2]) {
        translate([(col - 1) * spacing - pixel_mm / 2.0, (row - 1) * spacing - pixel_mm / 2.0, 0])
            single_tile_insert_local();
    }
}

// ============================================================================
// Full Color-Coded Assembled Preview (1-piece black frame + top & bottom +2.6mm inserts)
// ============================================================================
module assembled_pickaxe_preview() {
    color([0.14, 0.15, 0.17])
        black_frame_part();

    // Top inserts (seated on z = web_z_top, protruding +2.60 mm above black border)
    pickaxe_world_transform() {
        translate([0, 0, web_z_top]) {
            color([0.28, 0.86, 0.82])
                head_insert_local();
            color([0.56, 0.36, 0.21]) {
                for (p = brown_pixels)
                    translate([p[0] * pixel_mm, p[1] * pixel_mm, 0])
                        single_tile_insert_local();
            }
        }
    }

    // Bottom inserts (seated against z = web_z_bot, protruding -2.60 mm below black border)
    translate([0, 0, thickness_mm])
        rotate([180, 0, 0])
            pickaxe_world_transform() {
                translate([0, 0, web_z_top]) {
                    color([0.28, 0.86, 0.82])
                        head_insert_local();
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
    assembled_pickaxe_preview();
} else if (part == "black_frame") {
    black_frame_part();
} else if (part == "light_blue_inserts") {
    light_blue_inserts_plate();
} else if (part == "brown_inserts") {
    brown_inserts_plate();
} else if (part == "solid_one_piece") {
    pickaxe_world_transform()
        pixel_region_beveled(all_solid_pixels, 0, 0.0, thickness_mm, true);
}
