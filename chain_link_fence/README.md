# 3D-Printable Construction-Site Chain-Link Fence Segment

Parametric OpenSCAD model and ready-to-print STL files for a portable temporary construction-site chain-link fence scaled for toy trucks and construction equipment (roughly **1:24 scale**, representing a ~10 ft × 6.2 ft site fence panel), tuned specifically for **FDM PLA with a 0.4 mm nozzle** and **zero supports**.

![Assembled fence segment preview](previews/assembly_perspective.png)

## Files

| File | Description | Dimensions (W × D × H) | Est. Solid PLA |
| :--- | :--- | :--- | :--- |
| `fence_plate_set.stl` | Complete segment print plate (1 panel + 2 ballast feet, flat on `Z = 0`) | `127.00 × 104.00 × 10.10 mm` | ~27.8 g (~22.0 g printed) |
| `fence_panel.stl` | Single chain-link panel with 4 rounded corners, sliding double-dovetail runners & Dead-Stop Keys | `127.00 × 78.74 × 3.20 mm` (**5.00" × 3.10"**) | ~11.0 g |
| `fence_foot.stl` | 4-way symmetric female double-dovetail ballast foot (print **2 per panel**; cannot be installed backwards) | `20.00 × 52.00 × 10.10 mm` | ~8.4 g each (~5.5 g @ 35% infill) |
| `fence_top_clamp.stl` | *(Legacy optional coupler — not needed for inset-foot angled runs)* | `13.60 × 7.10 × 8.00 mm` | ~0.6 g |
| `chain_link_fence.scad` | Parametric OpenSCAD source file | — | — |

Preview renders live in `previews/`:
- `previews/assembly_perspective.png` — single standing segment (`10.0 mm` inset feet)
- `previews/two_panels_linked.png` — two segments adjoining at a `45°` turn (`135°` corner)
- `previews/print_plate_flat.png` — bed layout of `fence_plate_set.stl`
- `previews/foot_joint_closeup.png` — close-up of the doubly-symmetric ballast foot pocket and full-through rail channel

---

## Design Highlights (0.4 mm Nozzle Optimized)

- **Interlocked `"woven"` chain-link mesh (`1.00 mm` wide strands, `4.60 mm` pitch, 4 shared XY layers)**:
  - Each `1.00 mm` strand is `2.5×` a `0.4 mm` nozzle width, slicing cleanly into **2 continuous perimeter loops** in both Arachne and Classic wall engines with no dropped thin walls or gap-fill blobs.
  - At `0.20 mm` layer height, **4 full layers print both slat directions together** so intersections fuse monolithically in XY and resist delamination:
    - **Layers 1–2 (`Z = 0.00–0.40 mm`)**: `+45°` slats only (continuous lines on the bed for clean adhesion)
    - **Layers 3–6 (`Z = 0.40–1.20 mm`)**: **Both `+45°` and `-45°` slats** (monolithic fused XY lattice; every diamond corner anchors directly onto Layer-2 `+45°` bars)
    - **Layers 7–8 (`Z = 1.20–1.60 mm`)**: `-45°` slats only (top woven chain-link relief)
  - Leaves `3.60 × 3.60 mm` see-through square openings (~61% open area).
- **Flat-on-bed beveled tubular frame**:
  - `3.40 mm` wide × `3.20 mm` tall octagonal pipe profile with a `0.30 mm` bottom chamfer (elephant's-foot relief) and `0.75 mm` top chamfers for zero overhangs and crisp rounded-pipe looks.
- **Glue-free tapered sliding double-dovetail + 1.0 cm Dead-Stop Key (`10.0 mm` inset)**:
  - Each end of the bottom rail carries a support-free symmetric `45°` double-bevel male dovetail runner (`Y = 0.00–3.20 mm`, `1.70 mm` neck):
    - **Glide Zone (`X = ±59.00 → ±38.50 mm`)**: `3.04 mm` head inside the foot's `3.34 mm` chamber (`0.30 mm` total clearance) for an easy two-finger slide start.
    - **Tapered Friction-Lock Zone (`X = ±38.50 → ±33.50 mm`)**: smoothly ramps head thickness from `3.04` to `3.20 mm` (`0.07 mm/side` press-fit) so the foot holds firmly **even without glue**.
    - **Positive Dead-Stop Key (`X = ±30.50 → ±33.50 mm`)**: full `3.20 mm` block stops the foot's `1.96 mm` dovetail jaws dead at `X = ±33.50 mm`, positioning the `20.0 mm` foot's outer face at **`±53.50 mm` — exact `10.0 mm` (`1.0 cm`) inset** from the `±63.50 mm` ends every time.
  - **4-way symmetric female double-dovetail foot (`fence_foot.stl`)**: full-through locking channel with `0.45 mm` entry flares at both mouths and zero supports; left and right feet are identical and cannot be installed backwards.
  - **Angled adjoining capability**: panels touch post-to-post with zero gap in straight runs and pivot cleanly up to **`47°` turn (`133°` interior corner)** before rounded foot skirts kiss (`+1.07 mm` clearance at `45°`); `90°` corners also work easily by tucking one panel end slightly alongside the other.
  - `52.0 mm` base span keeps the Center of Mass low (`~19.1 mm` solid / `~23.2 mm` typical printed), giving a **static lateral tip-over angle of `53.6°` (solid) / `~48.0°` (35% infill feet)**.

---

## Recommended FDM Slicer Settings (PLA, 0.4 mm Nozzle)

| Setting | Panel (`fence_panel.stl`) | Ballast Feet (`fence_foot.stl`) |
| :--- | :--- | :--- |
| **Layer height** | `0.20 mm` (or `0.16 mm` for finer bevels) | `0.20 mm` |
| **Line width** | `0.42–0.45 mm` (standard 0.4 mm nozzle) | `0.42–0.45 mm` |
| **Wall generator** | Arachne or Classic (both produce 2 clean loops on mesh) | Arachne or Classic |
| **Perimeters / Walls** | `3` | `3` |
| **Top / Bottom layers** | `4 / 4` (keeps frame pipes crisp) | `4 / 4` |
| **Infill** | `20%` (mostly solid due to perimeters) | `30–50%` (or higher for extra toy ballast weight) |
| **Supports** | **None** | **None** |
| **Brim** | Not required (good flat-bed adhesion; clean bed recommended) | Not required |
| **Color ideas** | Silver / metallic gray PLA (galvanized steel) | Hi-vis orange, safety yellow, or dark gray PLA |

> **Tip:** If printing `fence_plate_set.stl` on a single-color printer, all three parts print cleanly together in ~1 hour. For two-tone fences (silver panel + hi-vis orange feet), print `fence_panel.stl` and two copies of `fence_foot.stl` separately.

---

## Assembly (Glue-Free or Glued)

1. **Glue-free installation**: Align a `fence_foot` with either outer end of the panel's bottom dovetail runner (`X = ±59.0 mm`; the foot is 4-way symmetric so either way works) and slide it inward. It glides smoothly across the first `20 mm`, wedges snugly over the final `5 mm` friction-lock taper, and stops hard against the **Dead-Stop Key** at exact **`10.0 mm` (`1.0 cm`) inset**.
2. **Optional permanent gluing**: Slide the foot halfway on, place 2–3 small drops of **medium CA superglue** (or PLA solvent cement) inside the runner groove and against the Stop Key face, then slide firmly home until it hits the Dead-Stop Key. No measuring or clamping needed while curing.

---

## Customizing in OpenSCAD

Open `chain_link_fence.scad` in OpenSCAD (Customizer pane on the right) or pass `-D` flags from the CLI:

```bash
# Flat coplanar mesh instead of bi-layer woven mesh:
openscad -D 'part="panel"' -D 'mesh_style="flat"' -o fence_panel_flat.stl chain_link_fence.scad

# Wider or taller panel (inches):
openscad -D 'part="panel"' -D 'panel_width_in=6.0' -D 'panel_height_in=3.5' -o fence_panel_6x3p5.stl chain_link_fence.scad

# Adjust glue clearance if your printer runs tight or loose (mm total):
openscad -D 'part="foot"' -D 'fit_clearance=0.40' -o fence_foot_loose.stl chain_link_fence.scad
```

Key Customizer parameters:
- `part`: `"plate"`, `"panel"`, `"foot"`, `"clamp"`, `"assembly"`, `"two_panels"`, `"interference_test"`
- `panel_width_in` (`5.0`), `panel_height_in` (`3.1`)
- `mesh_style` (`"woven"` or `"flat"`), `mesh_strand_width` (`1.00`), `mesh_pitch` (`4.60`), `mesh_shared_h` (`0.80`), `mesh_relief_h` (`0.40`)
- `frame_pipe_w` (`3.40`), `frame_pipe_h` (`3.20`), `post_stub_len` (`5.00`)
- `include_center_brace` (`true`), `include_corner_gussets` (`true`)
- `foot_length` (`52.0`), `foot_width` (`20.0`), `foot_inset` (`10.0`), `fit_clearance` (`0.30`)
