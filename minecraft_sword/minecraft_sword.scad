// Parametric 3D-Printable Vanilla Minecraft Sword (16x16 Pixel Grid)
// Exact watertight 2-manifold beveled-pixel mesh:
//   - 45-degree perimeter chamfers on top & bottom edges (depth = chamfer_depth_mm)
//   - Matching 90-degree V-grooves separating every pixel on both top & bottom faces

// --- Primary Parametric Dimensions ---
length_inches    = 8.0;                   // Overall tip-to-pommel length (inches)
length_mm        = length_inches * 25.4;  // 203.2 mm
chamfer_depth_mm = 1.0;                   // Top/bottom edge chamfer & matching pixel groove depth (mm)

// Derived exact pixel size: 16x16 diagonal = 16 * sqrt(2) pixels = length_mm
// Set thickness_mm = pixel_mm so each pixel is a true cube (~8.980 mm on every edge).
pixel_mm     = length_mm / (16.0 * sqrt(2.0));
thickness_mm = pixel_mm;
grid_span    = 16.0 * pixel_mm;

// Canonical vanilla Minecraft 16x16 sword silhouette (row 0 = top, col 0 = left)
sword_grid = [
    ".............###", // row  0 (blade tip)
    "............####", // row  1
    "...........#####", // row  2
    "..........#####.", // row  3
    ".........#####..", // row  4
    "........#####...", // row  5
    "..##...#####....", // row  6 (crossguard upper wing tip + blade)
    "..###.#####.....", // row  7
    "...#######......", // row  8
    "....#####.......", // row  9
    "....####........", // row 10 (crossguard center)
    "...######.......", // row 11 (handle + crossguard lower wing)
    "..###..###......", // row 12
    "####....##......", // row 13 (pommel/handle + crossguard lower wing tip)
    "###.............", // row 14 (pommel)
    "###............."  // row 15 (pommel corner)
];

function is_solid(px, py) =
    (px >= 0 && px < 16 && py >= 0 && py < 16)
    ? (sword_grid[15 - py][px] == "#")
    : false;

// Rotate -45 deg around centered grid so sword length lies along X ([-101.6, +101.6] mm)
function to_world(ux, uy, z) =
    let(
        cx = ux - grid_span / 2.0,
        cy = uy - grid_span / 2.0,
        s  = sqrt(0.5)
    )
    [(cx + cy) * s, (cy - cx) * s, z];

// Shared grid corner vertices on the bottom chamfer line (z = chamfer_depth_mm)
// and top chamfer line (z = thickness_mm - chamfer_depth_mm): 17 x 17 = 289 vertices per layer.
function g_idx(gx, gy, layer) = layer * 289 + gy * 17 + gx;

solid_pixels = [
    for (py = [0 : 15], px = [0 : 15])
        if (is_solid(px, py)) [px, py]
];

// Vertex layout:
//   0 .. 288         : shared grid corners at z = chamfer_depth_mm (layer 0)
//   289 .. 577       : shared grid corners at z = thickness_mm - chamfer_depth_mm (layer 1)
//   578 + 8*k + 0..3 : bottom plateau corners (z = 0) for pixel k
//   578 + 8*k + 4..7 : top plateau corners (z = thickness_mm) for pixel k
grid_pts_bot = [
    for (gy = [0 : 16], gx = [0 : 16])
        to_world(gx * pixel_mm, gy * pixel_mm, chamfer_depth_mm)
];
grid_pts_top = [
    for (gy = [0 : 16], gx = [0 : 16])
        to_world(gx * pixel_mm, gy * pixel_mm, thickness_mm - chamfer_depth_mm)
];

plateau_pts = [
    for (p = solid_pixels)
        let(
            x0 = p[0] * pixel_mm + chamfer_depth_mm,
            x1 = (p[0] + 1) * pixel_mm - chamfer_depth_mm,
            y0 = p[1] * pixel_mm + chamfer_depth_mm,
            y1 = (p[1] + 1) * pixel_mm - chamfer_depth_mm
        )
        each [
            to_world(x0, y0, 0.0),
            to_world(x1, y0, 0.0),
            to_world(x1, y1, 0.0),
            to_world(x0, y1, 0.0),
            to_world(x0, y0, thickness_mm),
            to_world(x1, y0, thickness_mm),
            to_world(x1, y1, thickness_mm),
            to_world(x0, y1, thickness_mm)
        ]
];

all_points = concat(grid_pts_bot, grid_pts_top, plateau_pts);

// Note: OpenSCAD polyhedron faces use clockwise winding when viewed from outside.
// (Looking from +Z, CW in XY is b00 -> b01 -> b11 -> b10; looking from -Z, CW is b00 -> b10 -> b11 -> b01.)
pixel_faces = [
    for (k = [0 : len(solid_pixels) - 1])
        let(
            px = solid_pixels[k][0],
            py = solid_pixels[k][1],
            // Shared chamfer-line ring (layer 0 = z_bot, layer 1 = z_top)
            gb00 = g_idx(px,     py,     0),
            gb10 = g_idx(px + 1, py,     0),
            gb11 = g_idx(px + 1, py + 1, 0),
            gb01 = g_idx(px,     py + 1, 0),
            gt00 = g_idx(px,     py,     1),
            gt10 = g_idx(px + 1, py,     1),
            gt11 = g_idx(px + 1, py + 1, 1),
            gt01 = g_idx(px,     py + 1, 1),
            // Pixel bottom/top plateau vertices
            base = 578 + 8 * k,
            pb00 = base + 0, pb10 = base + 1, pb11 = base + 2, pb01 = base + 3,
            pt00 = base + 4, pt10 = base + 5, pt11 = base + 6, pt01 = base + 7
        )
        each concat(
            // Bottom flat plateau (z = 0, normal -Z)
            [ [pb00, pb10, pb11], [pb00, pb11, pb01] ],
            // Bottom 45-degree bevels (4 sides)
            [
                [gb00, gb10, pb10], [gb00, pb10, pb00],
                [gb10, gb11, pb11], [gb10, pb11, pb10],
                [gb11, gb01, pb01], [gb11, pb01, pb11],
                [gb01, gb00, pb00], [gb01, pb00, pb01]
            ],
            // Top flat plateau (z = thickness_mm, normal +Z)
            [ [pt00, pt01, pt11], [pt00, pt11, pt10] ],
            // Top 45-degree bevels (4 sides)
            [
                [gt00, pt00, pt10], [gt00, pt10, gt10],
                [gt10, pt10, pt11], [gt10, pt11, gt11],
                [gt11, pt11, pt01], [gt11, pt01, gt01],
                [gt01, pt01, pt00], [gt01, pt00, gt00]
            ],
            // Outer vertical perimeter walls (only where neighbor is empty)
            !is_solid(px, py - 1) ? [ [gb00, gt00, gt10], [gb00, gt10, gb10] ] : [],
            !is_solid(px + 1, py) ? [ [gb10, gt10, gt11], [gb10, gt11, gb11] ] : [],
            !is_solid(px, py + 1) ? [ [gb11, gt11, gt01], [gb11, gt01, gb01] ] : [],
            !is_solid(px - 1, py) ? [ [gb01, gt01, gt00], [gb01, gt00, gb00] ] : []
        )
];

polyhedron(points = all_points, faces = pixel_faces, convexity = 10);
