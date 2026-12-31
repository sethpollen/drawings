// ============================================================================
// Construction-Site Chain-Link Fence Segment (3D Printable, FDM PLA, 0.4mm)
// ============================================================================
// Exact default panel size: 5.00" wide x 3.10" tall (127.00 mm x 78.74 mm)
// Approximate scale: ~1:24 toy construction trucks (10 ft x 6.2 ft panel)
//
// Exports selectable via `-D 'part="..."'`:
//   "plate"             - 1 panel + 2 ballast feet arranged flat on Z=0
//   "panel"             - Single 5.0" x 3.1" fence panel flat on Z=0
//   "foot"              - Single symmetric construction ballast foot on Z=0
//   "clamp"             - Optional H-channel top coupler flat on Z=0
//   "assembly"          - Upright panel seated into 2 feet (colored preview)
//   "two_panels"        - Two standing panels linked with top H-clamp
//   "interference_test" - Empty output confirms zero 3D assembly collision
// ============================================================================

/* [Export Selection] */
part = "plate"; // [plate, panel, foot, clamp, assembly, two_panels, interference_test]

/* [Panel Dimensions (inches)] */
panel_width_in  = 5.0;  // 127.00 mm
panel_height_in = 3.1;  // 78.74 mm

/* [Chain-Link Mesh (0.4mm nozzle tuned)] */
mesh_style        = "woven"; // [woven, flat]
mesh_strand_width = 1.00;    // 2.5x 0.4mm nozzle -> 2 clean perimeter loops
mesh_pitch        = 4.60;    // Perpendicular strand pitch (3.60mm clear gap)
mesh_shared_h     = 0.80;    // Shared Z height covering BOTH slat directions (4 layers @ 0.20mm)
mesh_relief_h     = 0.40;    // Woven relief height on bottom (+45) and top (-45) (2 layers @ 0.20mm)

/* [Tubular Frame] */
frame_pipe_w           = 3.40; // In-plane pipe width
frame_pipe_h           = 3.20; // Flat-on-bed panel thickness (Z)
frame_bot_chamfer      = 0.30; // Elephant's-foot relief on bed side
frame_top_chamfer      = 0.75; // Top edge bevel for round-pipe look
elbow_r_mid            = 2.80; // Centerline bend radius (outer R = 4.50mm)
dt_runner_h            = 3.20; // Bottom sliding double-dovetail runner height (Y=0..3.20)
include_center_brace   = true;
include_corner_gussets = true;

/* [Ballast Foot & Dovetail Joint] */
foot_length   = 52.0;  // Length perpendicular to fence (anti-tip span)
foot_width    = 20.0;  // Width along fence direction
foot_inset    = 10.0;  // Inset from panel ends to outer edge of feet (1.0 cm)
fit_clearance = 0.30;  // Nominal glide clearance (0.15mm/side; lock zone tightens to 0.07mm/side)

/* [Quality] */
$fn = 32; // Divisible by 4 so cardinal elbow/circle extents are exact

// ============================================================================
// Derived Dimensions
// ============================================================================
W           = panel_width_in * 25.4;          // 127.00 mm
H           = panel_height_in * 25.4;         // 78.74 mm
x_post_ctr  = W/2 - frame_pipe_w/2;           // ±61.80 mm
R_outer     = elbow_r_mid + frame_pipe_w/2;   // 4.50 mm
y_bot_rail  = dt_runner_h + frame_pipe_w/2;   // 4.90 mm (bottom pipe Y = 3.20..6.60)
y_top_rail  = H - frame_pipe_w/2;             // 77.04 mm

// Center brace sizing
brace_w  = 2.60;
brace_h  = 2.80;
brace_bc = 0.25;
brace_tc = 0.60;

// Gusset sizing
gusset_h   = 2.20;
gusset_leg = 6.00;

// Ballast foot & sliding double-dovetail geometry (4-way symmetric in X and Y)
foot_base_h    = 6.85;
foot_skirt_h   = 1.60;
foot_collar_h  = 10.10;
foot_collar_l  = 10.40;                                  // Thick cheek walls around dovetail chamber
slot_y         = frame_pipe_h + fit_clearance;           // 3.50 mm upper pipe cradle
foot_channel_z = 7.00;                                   // Bottom-rail cradle floor Z
dt_undercut    = 0.75;                                   // 45-deg bevel depth each side (neck = 1.70mm)
dt_head_glide  = 3.04;                                   // Glide zone head Z-thickness (0.30mm total clear)
dt_hw_pipe     = slot_y / 2;                             // 1.75 mm
dt_hw_head     = frame_pipe_h / 2 + 0.07;                // 1.67 mm (0.07mm/side lock on 3.20mm head)
dt_hw_neck     = (frame_pipe_h - 2*dt_undercut)/2 + 0.13;// 0.98 mm (1.96mm throat; blocks 3.20mm Stop Key)

// Assembly coordinates (feet inset `foot_inset` = 10.0 mm from ±W/2 panel ends)
asm_panel_z     = foot_channel_z - dt_runner_h;          // 3.80 mm (bottom pipe rests on 7.00mm)
asm_foot_x      = W/2 - foot_inset - foot_width/2;       // 43.50 mm
asm_outer_x     = asm_foot_x + foot_width/2;             // 53.50 mm (10.0mm inside ±63.50)
dt_x_stop       = asm_foot_x - foot_width/2;             // 33.50 mm (Stop Key shoulder)
dt_x_taper      = dt_x_stop + 5.0;                       // 38.50 mm (5mm friction-lock wedge zone)
dt_x_tip        = W/2 - R_outer;                         // 59.00 mm (entry tip inside bottom elbow)
two_panel_shift = 2 * asm_outer_x;                       // 107.00 mm
corner_angle    = 45;                                    // Two-panel angled preview turn (deg)

// Optional H-channel top coupler sizing
post_gap     = two_panel_shift - W;                      // 4.40 mm clear gap between posts
clamp_len    = 8.00;                                     // Vertical span along posts (Z flat)
clamp_web_w  = post_gap - fit_clearance;                 // 4.10 mm center spacer web
clamp_wall_y = 1.80;                                     // Front/back jaw wall thickness
clamp_jaw_y  = slot_y + 2 * clamp_wall_y;                // 7.10 mm total Y depth
clamp_w      = 13.60;                                    // Total X width (wraps onto posts)
clamp_z_asm  = 64.00;                                    // Seated height on straight posts

// ============================================================================
// Helper Modules
// ============================================================================
module rounded_rect_2d(w, l, r) {
    offset(r = r)
        square([w - 2*r, l - 2*r], center = true);
}

// 8-vertex flat-bottom, chamfered-top octagonal pipe cross-section
module pipe_profile(w = frame_pipe_w, h = frame_pipe_h,
                    bc = frame_bot_chamfer, tc = frame_top_chamfer) {
    polygon([
        [-w/2 + bc, 0],
        [ w/2 - bc, 0],
        [ w/2,      bc],
        [ w/2,      h - tc],
        [ w/2 - tc, h],
        [-w/2 + tc, h],
        [-w/2,      h - tc],
        [-w/2,      bc]
    ]);
}

// Linear pipe segment between 2D points p1 and p2
// Note: rotate([90,0,0]) maps +Z -> -Y, so Z rotation uses ang + 90.
module pipe_seg(p1, p2, w = frame_pipe_w, h = frame_pipe_h,
                bc = frame_bot_chamfer, tc = frame_top_chamfer) {
    dx  = p2[0] - p1[0];
    dy  = p2[1] - p1[1];
    len = sqrt(dx*dx + dy*dy);
    ang = atan2(dy, dx);
    translate([p1[0], p1[1], 0])
        rotate([0, 0, ang + 90])
            rotate([90, 0, 0])
                linear_extrude(height = len)
                    pipe_profile(w = w, h = h, bc = bc, tc = tc);
}

// 90-degree rounded pipe elbow sweeping counter-clockwise from start_ang
module pipe_elbow(cx, cy, r_mid = elbow_r_mid, start_ang = 0,
                  w = frame_pipe_w, h = frame_pipe_h,
                  bc = frame_bot_chamfer, tc = frame_top_chamfer) {
    translate([cx, cy, 0])
        rotate([0, 0, start_ang])
            rotate_extrude(angle = 90, $fn = $fn)
                translate([r_mid, 0, 0])
                    pipe_profile(w = w, h = h, bc = bc, tc = tc);
}

// 4-corner rounded 2D clip mask keeping mesh buried inside frame pipes
module mesh_clip_2d() {
    hull() {
        for (sx = [-1, 1]) {
            translate([sx * (W/2 - R_outer), H - R_outer])
                circle(r = elbow_r_mid - 0.4, $fn = $fn);
            translate([sx * (W/2 - R_outer), dt_runner_h + R_outer])
                circle(r = elbow_r_mid - 0.4, $fn = $fn);
        }
    }
}

// Diagonal parallel strand array for a single direction (+45 or -45)
module diagonal_strands_2d(angle_deg) {
    dx_pitch = mesh_pitch * sqrt(2);
    y_mid    = (y_bot_rail + y_top_rail) / 2;
    span_x   = W + H;
    n_half   = ceil(span_x / (2 * dx_pitch)) + 2;
    bar_len  = sqrt(W*W + H*H) + 40;

    intersection() {
        mesh_clip_2d();
        union() {
            for (i = [-n_half : n_half]) {
                translate([i * dx_pitch, y_mid])
                    rotate([0, 0, angle_deg])
                        square([mesh_strand_width, bar_len], center = true);
            }
        }
    }
}

module chain_link_mesh() {
    if (mesh_style == "woven") {
        // Interlocked woven lattice:
        //   Z = 0.00..0.40mm (L1-2 @ 0.20mm): +45 deg only (continuous first layers)
        //   Z = 0.40..1.20mm (L3-6 @ 0.20mm): BOTH +45 & -45 deg (4 shared fused XY layers)
        //   Z = 1.20..1.60mm (L7-8 @ 0.20mm): -45 deg only (top woven relief)
        linear_extrude(height = mesh_relief_h + mesh_shared_h)
            diagonal_strands_2d(45);
        translate([0, 0, mesh_relief_h])
            linear_extrude(height = mesh_shared_h + mesh_relief_h)
                diagonal_strands_2d(-45);
    } else {
        // Single flat coplanar lattice (all layers share both directions from Z = 0)
        flat_h = mesh_shared_h + mesh_relief_h;
        linear_extrude(height = flat_h)
            union() {
                diagonal_strands_2d(45);
                diagonal_strands_2d(-45);
            }
    }
}

module corner_gussets() {
    x_in  = x_post_ctr - frame_pipe_w/2; // 60.10 mm
    y_bin = y_bot_rail + frame_pipe_w/2; // 8.40 mm
    y_tin = y_top_rail - frame_pipe_w/2; // 75.34 mm
    ov    = 1.10;                        // Overlap cleanly into frame pipes

    linear_extrude(height = gusset_h) {
        for (sx = [-1, 1]) {
            scale([sx, 1]) {
                // Bottom corner gusset
                polygon([
                    [x_in + ov,          y_bin - ov],
                    [x_in + ov,          y_bin + gusset_leg],
                    [x_in - gusset_leg,  y_bin - ov]
                ]);
                // Top corner gusset (stays well inside elbow outer radius 4.50mm)
                polygon([
                    [x_in + ov,          y_tin + ov],
                    [x_in + ov,          y_tin - gusset_leg],
                    [x_in - gusset_leg,  y_tin + ov]
                ]);
            }
        }
    }
}

// ============================================================================
// Part 1: Fence Panel (flat on Z=0, exact 5.0" x 3.1" x 3.2mm)
// ============================================================================
// Symmetric double-bevel male dovetail runner profile in (Y_panel, Z_panel)
module dovetail_glide_profile_2d() {
    bc         = 0.25;
    z_neck_top = frame_pipe_h - dt_undercut; // 2.45 mm
    polygon([
        [bc,                                0],
        [1.25,                              0],
        [1.25 + dt_undercut,                dt_undercut],
        [2.45,                              dt_undercut],
        [dt_runner_h,                       0],
        [dt_runner_h + 0.35,                0],
        [dt_runner_h + 0.35,                frame_pipe_h],
        [dt_runner_h,                       frame_pipe_h],
        [2.45,                              z_neck_top],
        [1.25 + (dt_head_glide - z_neck_top), z_neck_top],
        [1.25,                              dt_head_glide],
        [bc,                                dt_head_glide],
        [0,                                 dt_head_glide - bc],
        [0,                                 bc]
    ]);
}

module dovetail_head_pad_2d(h_top) {
    bc = 0.25;
    polygon([
        [bc,   0],
        [1.25, 0],
        [1.25, h_top],
        [bc,   h_top],
        [0,    h_top - bc],
        [0,    bc]
    ]);
}

module dovetail_stop_profile_2d() {
    bc = 0.25;
    polygon([
        [bc,                 0],
        [dt_runner_h + 0.35, 0],
        [dt_runner_h + 0.35, frame_pipe_h],
        [bc,                 frame_pipe_h],
        [0,                  frame_pipe_h - bc],
        [0,                  bc]
    ]);
}

// Right-side sliding double-dovetail runner with 5mm friction wedge + solid Stop Key
module right_dovetail_runner() {
    stop_w = 3.00;
    union() {
        // 1. Main glide runner (dt_x_stop .. dt_x_tip) with 45-deg lead-in nose bevel
        difference() {
            translate([dt_x_stop, 0, 0])
                rotate([0, 0, 90]) rotate([90, 0, 0])
                    linear_extrude(height = dt_x_tip - dt_x_stop)
                        dovetail_glide_profile_2d();
            translate([dt_x_tip - 1.0, -0.1, -0.1])
                rotate([0, 0, -45])
                    cube([3.0, 3.0, frame_pipe_h + 0.2]);
        }

        // 2. Smooth 5mm friction-lock wedge ramping head thickness 3.04 -> 3.20mm
        hull() {
            translate([dt_x_taper, 0, 0])
                rotate([0, 0, 90]) rotate([90, 0, 0])
                    linear_extrude(height = 0.05)
                        dovetail_head_pad_2d(dt_head_glide);
            translate([dt_x_stop, 0, 0])
                rotate([0, 0, 90]) rotate([90, 0, 0])
                    linear_extrude(height = 2.00)
                        dovetail_head_pad_2d(frame_pipe_h);
        }

        // 3. Solid positive Stop Key block (single clean extrusion stops foot jaws at X=±33.50)
        translate([dt_x_stop - stop_w, 0, 0])
            rotate([0, 0, 90]) rotate([90, 0, 0])
                linear_extrude(height = stop_w)
                    dovetail_stop_profile_2d();
    }
}

module fence_panel() {
    y_bot_elbow = dt_runner_h + R_outer; // 7.70 mm

    union() {
        // Left vertical post + top-left & bottom-left rounded elbows
        pipe_seg([-x_post_ctr, y_bot_elbow], [-x_post_ctr, H - R_outer]);
        pipe_elbow(-(W/2 - R_outer), H - R_outer, elbow_r_mid, 90);
        pipe_elbow(-(W/2 - R_outer), y_bot_elbow, elbow_r_mid, 180);

        // Top horizontal rail
        pipe_seg([-(W/2 - R_outer), y_top_rail], [W/2 - R_outer, y_top_rail]);

        // Top-right & bottom-right rounded elbows + right vertical post
        pipe_elbow(W/2 - R_outer, H - R_outer, elbow_r_mid, 0);
        pipe_elbow(W/2 - R_outer, y_bot_elbow, elbow_r_mid, 270);
        pipe_seg([x_post_ctr, y_bot_elbow], [x_post_ctr, H - R_outer]);

        // Bottom horizontal rail
        pipe_seg([-(W/2 - R_outer), y_bot_rail], [W/2 - R_outer, y_bot_rail]);

        // Left & right sliding double-dovetail runners + Stop Keys
        for (mx = [0, 1]) mirror([mx, 0, 0]) right_dovetail_runner();

        // Optional center vertical stiffener brace
        if (include_center_brace) {
            pipe_seg([0, y_bot_rail], [0, y_top_rail],
                     w = brace_w, h = brace_h, bc = brace_bc, tc = brace_tc);
        }

        // Optional inner welded corner gusset plates
        if (include_corner_gussets) {
            corner_gussets();
        }

        // Chain-link wire mesh
        chain_link_mesh();
    }
}

// ============================================================================
// Part 2: Construction Ballast Foot (doubly symmetric across X=0 and Y=0)
// ============================================================================
// Full-through symmetric female double-dovetail channel with funnel entry bevels.
// Slides on from either end of the panel; cannot be installed backwards.
module female_dovetail_cut_2d() {
    polygon([
        [-dt_hw_head, 3.68],
        [ dt_hw_head, 3.68],
        [ dt_hw_head, 5.14],
        [ dt_hw_neck, 5.83],
        [ dt_hw_neck, 6.22],
        [ dt_hw_pipe, 6.99],
        [ dt_hw_pipe, foot_collar_h + 1.0],
        [-dt_hw_pipe, foot_collar_h + 1.0],
        [-dt_hw_pipe, 6.99],
        [-dt_hw_neck, 6.22],
        [-dt_hw_neck, 5.83],
        [-dt_hw_head, 5.14]
    ]);
}

module side_entry_flare_xy(hw, d = 0.45) {
    for (mx = [0, 1]) mirror([mx, 0, 0])
        polygon([
            [foot_width/2 - d,   -(hw - 0.05)],
            [foot_width/2 + 0.5, -(hw + d + 0.5)],
            [foot_width/2 + 0.5,  (hw + d + 0.5)],
            [foot_width/2 - d,    (hw - 0.05)]
        ]);
}

module fence_foot() {
    lead_in_h = 0.40;
    lead_in_w = 0.40;
    chan_w    = foot_width + 2.0;

    difference() {
        union() {
            // 1. Trapezoidal molded ballast block base
            hull() {
                linear_extrude(height = foot_skirt_h)
                    rounded_rect_2d(foot_width, foot_length, 2.0);
                translate([0, 0, foot_base_h - 0.01])
                    linear_extrude(height = 0.01)
                        rounded_rect_2d(foot_width - 1.2, foot_length - 11.0, 1.8);
            }

            // 2. Full-width center saddle collar
            hull() {
                linear_extrude(height = foot_collar_h - 0.5)
                    rounded_rect_2d(foot_width, foot_collar_l, 1.4);
                translate([0, 0, foot_collar_h - 0.01])
                    linear_extrude(height = 0.01)
                        rounded_rect_2d(foot_width - 0.8, foot_collar_l - 0.8, 1.0);
            }

            // 3. Mirror-symmetric lateral stability buttress ribs
            for (my = [0, 1]) mirror([0, my, 0]) {
                for (xr = [-5.0, 5.0]) {
                    hull() {
                        translate([xr - 1.4, foot_collar_l/2 - 0.5, foot_base_h - 0.2])
                            cube([2.8, 1.0, foot_collar_h - foot_base_h - 0.3]);
                        translate([xr - 1.4, 14.0, foot_base_h - 0.5])
                            cube([2.8, 1.0, 0.5]);
                    }
                }
            }
        }

        // Cutout A: Full-through symmetric female double-dovetail + pipe cradle channel
        translate([-chan_w/2, 0, 0])
            rotate([0, 0, 90]) rotate([90, 0, 0])
                linear_extrude(height = chan_w)
                    female_dovetail_cut_2d();

        // Cutout B: Clean vertical-extruded 45-deg side-wall entry flares at X = ±10.0mm
        translate([0, 0, 3.68])
            linear_extrude(height = 5.14 - 3.68)
                side_entry_flare_xy(dt_hw_head, 0.45);
        translate([0, 0, 5.83])
            linear_extrude(height = 6.22 - 5.83)
                side_entry_flare_xy(dt_hw_neck, 0.45);
        translate([0, 0, 6.99])
            linear_extrude(height = foot_collar_h + 1.0 - 6.99)
                side_entry_flare_xy(dt_hw_pipe, 0.45);

        // Cutout C: Full-width top mouth chamfer along the upper pipe cradle
        hull() {
            translate([0, 0, foot_collar_h - lead_in_h])
                linear_extrude(height = 0.01)
                    square([chan_w, slot_y], center = true);
            translate([0, 0, foot_collar_h + 0.05])
                linear_extrude(height = 0.01)
                    square([chan_w + 2*lead_in_w, slot_y + 2*lead_in_w], center = true);
        }

        // Cutout D: Mirror-symmetric molded industrial recesses on front/back decks
        for (my = [0, 1]) mirror([0, my, 0]) {
            translate([0, 17.2, foot_base_h - 0.55])
                linear_extrude(height = 1.0)
                    rounded_rect_2d(12.0, 3.6, 0.8);
        }
    }
}

// ============================================================================
// Part 3: Optional H-Channel Top Panel Coupler (flat on Z=0)
// ============================================================================
// Slides horizontally across two touching panels' straight vertical posts.
module fence_top_clamp() {
    lead_c = 0.35;
    linear_extrude(height = clamp_len) {
        difference() {
            // Outer rounded-corner block
            rounded_rect_2d(clamp_w, clamp_jaw_y, 0.8);

            // Open left & right post channels leaving 4.10mm center spacer web
            for (sx = [-1, 1]) {
                scale([sx, 1]) {
                    hull() {
                        translate([clamp_web_w/2, -slot_y/2])
                            square([clamp_w/2 - clamp_web_w/2 + 0.5, slot_y]);
                    }
                    // Entry lead-in flare at outer edge
                    polygon([
                        [clamp_w/2 - lead_c, -slot_y/2],
                        [clamp_w/2 + 0.2,    -slot_y/2 - lead_c],
                        [clamp_w/2 + 0.2,     slot_y/2 + lead_c],
                        [clamp_w/2 - lead_c,  slot_y/2]
                    ]);
                }
            }
        }
    }
}

// ============================================================================
// Layouts & Assemblies
// ============================================================================
module print_plate() {
    fence_panel();
    // Place two feet horizontally above the panel for compact bed footprint (127 x 109mm)
    translate([-30.0, H + 15.26, 0])
        rotate([0, 0, 90])
            fence_foot();
    translate([30.0, H + 15.26, 0])
        rotate([0, 0, 90])
            fence_foot();
}

module seated_panel() {
    translate([0, frame_pipe_h/2, asm_panel_z])
        rotate([90, 0, 0])
            fence_panel();
}

module seated_feet() {
    translate([-asm_foot_x, 0, 0])
        rotate([0, 0, 180])
            fence_foot();
    translate([asm_foot_x, 0, 0])
        fence_foot();
}

module assembly_preview() {
    color([0.74, 0.77, 0.80]) seated_panel();
    color([0.96, 0.42, 0.06]) seated_feet();
}

module two_panels_preview(angle_deg = corner_angle) {
    translate([-W/2 - 0.25, 0, 0]) assembly_preview();
    translate([0, -frame_pipe_h/2, 0])
        rotate([0, 0, -angle_deg])
            translate([W/2 + 0.25, frame_pipe_h/2, 0])
                assembly_preview();
}

module interference_test(angle_deg = corner_angle) {
    // 0.02mm outward X shift excludes coplanar contact against the Stop Key face
    // while testing the full 5.0mm friction-lock wedge zone and dovetail jaws.
    union() {
        // Check 1: Single panel vs left and right inset dovetail feet
        intersection() {
            seated_panel();
            union() {
                translate([-(asm_foot_x + 0.02), 0, 0]) rotate([0, 0, 180]) fence_foot();
                translate([ (asm_foot_x + 0.02), 0, 0]) fence_foot();
            }
        }
        // Check 2: Two adjacent segments (panels + inset feet) meeting at corner_angle
        intersection() {
            translate([-W/2 - 0.25, 0, 0])
                union() {
                    seated_panel();
                    seated_feet();
                }
            translate([0, -frame_pipe_h/2, 0])
                rotate([0, 0, -angle_deg])
                    translate([W/2 + 0.25, frame_pipe_h/2, 0])
                        union() {
                            seated_panel();
                            seated_feet();
                        }
        }
    }
}

// ============================================================================
// Entrypoint Dispatch
// ============================================================================
if (part == "plate") {
    print_plate();
} else if (part == "panel") {
    fence_panel();
} else if (part == "foot") {
    fence_foot();
} else if (part == "clamp") {
    fence_top_clamp();
} else if (part == "assembly") {
    assembly_preview();
} else if (part == "two_panels") {
    two_panels_preview();
} else if (part == "interference_test") {
    interference_test();
} else {
    assert(false, str("Unknown part selector: ", part));
}
