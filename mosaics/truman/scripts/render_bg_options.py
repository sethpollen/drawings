#!/usr/bin/env python3
"""
Render a 4-option 3D raking-light comparison sheet for Truman's Gray-Blue background tile.
Uses real physical mm heightfields + Phong/Lambert raking studio shading so the user
can preview how each FDM-printable texture catches light beside Truman's curly silhouette.
"""

from __future__ import annotations

from pathlib import Path
import sys
import numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter
from shapely import contains_xy

sys.path.insert(0, str(Path(__file__).parent))
import mosaic_layout as ml


def shade_heightfield(
    Z: np.ndarray,
    dx: float,
    base_rgb: np.ndarray,
    light_dir: np.ndarray = np.array([-0.52, 0.58, 0.63]),
    spec_strength: float = 0.22,
    shininess: float = 28.0,
) -> np.ndarray:
    """Compute realistic PLA raking-light shading from a physical heightfield Z (mm)."""
    gy, gx = np.gradient(Z, dx)
    nx, ny, nz = -gx, -gy, np.ones_like(Z)
    norm = np.sqrt(nx * nx + ny * ny + nz * nz)
    nx /= norm
    ny /= norm
    nz /= norm

    L = light_dir / np.linalg.norm(light_dir)
    V = np.array([0.0, 0.0, 1.0])
    H = (L + V) / np.linalg.norm(L + V)

    ndotl = np.clip(nx * L[0] + ny * L[1] + nz * L[2], 0.0, 1.0)
    ndoth = np.clip(nx * H[0] + ny * H[1] + nz * H[2], 0.0, 1.0)

    # Subtle cavity/crevice ambient occlusion from local mean height
    z_smooth = gaussian_filter(Z, sigma=6.0)
    ao = np.clip(1.0 + 0.55 * (Z - z_smooth), 0.78, 1.08)

    ambient = 0.34
    diffuse = 0.72 * ndotl
    spec = spec_strength * (ndoth ** shininess)

    rgb = base_rgb[None, None, :] * ((ambient + diffuse) * ao)[:, :, None] + spec[:, :, None]
    return np.clip(rgb, 0.0, 1.0)


def make_bg_heightfield(option: str, X: np.ndarray, Y: np.ndarray) -> np.ndarray:
    """Generate physical relief heightfield (mm) for each background texture option."""
    if option == "A":
        # Flat Matte PEI build plate micro-sparkle (printed face-down)
        rng = np.random.default_rng(42)
        noise = rng.normal(0.0, 0.022, size=X.shape)
        return gaussian_filter(noise, sigma=0.7)

    elif option == "B":
        # Cathedral Water Ripple: sweeping gentle organic horizontal stained-glass waves
        # ~0.50 mm peak-to-valley relief, ~13 mm wavelength
        phase = 0.48 * Y + 1.35 * np.sin(0.048 * X + 0.022 * Y) + 0.55 * np.cos(0.085 * X - 0.03 * Y)
        z = 0.24 * np.sin(phase) + 0.09 * np.sin(2.0 * phase + 0.7)
        # Subtle secondary slow undulation
        z += 0.07 * np.sin(0.11 * X + 0.06 * Y)
        return z

    elif option == "C":
        # Hammered Antique Glass: soft organic Voronoi pillowed dimples (~10 mm cell pitch, ~0.50 mm relief)
        rng = np.random.default_rng(108)
        xmin, xmax = float(X.min()) - 15.0, float(X.max()) + 15.0
        ymin, ymax = float(Y.min()) - 15.0, float(Y.max()) + 15.0
        pitch = 10.5
        gx = np.arange(xmin, xmax, pitch)
        gy = np.arange(ymin, ymax, pitch)
        pts = []
        for row, yv in enumerate(gy):
            for col, xv in enumerate(gx):
                jx = xv + (pitch * 0.5 if row % 2 else 0.0) + rng.uniform(-0.34 * pitch, 0.34 * pitch)
                jy = yv + rng.uniform(-0.34 * pitch, 0.34 * pitch)
                pts.append((jx, jy))
        pts = np.asarray(pts)
        tree = cKDTree(pts)
        q = np.column_stack([X.ravel(), Y.ravel()])
        dists, _ = tree.query(q, k=2)
        d1 = dists[:, 0].reshape(X.shape)
        d2 = dists[:, 1].reshape(X.shape)
        # Smooth cupped dimple: lowest at cell center, gently raised soft ridge between cells
        ridge = np.clip((d2 - d1) / (0.42 * pitch), 0.0, 1.0)
        z = 0.48 * (1.0 - np.sqrt(ridge))
        return gaussian_filter(z, sigma=2.2)

    elif option == "D":
        # Diagonal Reeded / Fluted Art Glass (~5.8 mm pitch, 28 deg angle, ~0.46 mm rounded flutes)
        ang = np.deg2rad(28.0)
        u = X * np.cos(ang) + Y * np.sin(ang)
        period = 5.8
        frac = (u % period) / period  # 0..1
        # Smooth semicircular convex glass reed profile
        s = np.clip(1.0 - (2.0 * frac - 1.0) ** 2, 0.0, 1.0)
        z = 0.44 * np.sqrt(s)
        return gaussian_filter(z, sigma=0.8)

    raise ValueError(option)


def render_options_sheet(out_path: Path):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    import matplotlib.patches as mpatches

    frame_rect, pieces, _ = ml.compute_mosaic_geometry()
    by_id = {p.piece_id: p for p in pieces}

    # Crop upper-left portrait quadrant so user sees frame rim, hanging hole, background,
    # AND Truman's charcoal/silver curly ear + head for real visual context!
    x0, x1 = 0.0, 96.0
    y0, y1 = 92.0, 203.2
    dx = 0.25  # mm/pixel
    xs = np.arange(x0, x1, dx)
    ys = np.arange(y0, y1, dx)
    X, Y = np.meshgrid(xs, ys)

    # Precompute masks for Truman tiles in this preview window
    bg_mask = contains_xy(by_id["BG_MAIN"].tile_poly, X, Y)
    frame_mask = contains_xy(frame_rect, X, Y)
    hole_mask = ((X - ml.HANG_HOLE_X_MM) ** 2 + (Y - ml.HANG_HOLE_Y_MM) ** 2) <= (ml.HANG_HOLE_DIAMETER_MM / 2.0) ** 2

    def hex_to_rgb(h: str) -> np.ndarray:
        h = h.lstrip("#")
        return np.array([int(h[i:i+2], 16) / 255.0 for i in (0, 2, 4)], dtype=float)

    # Build a representative sculpted Truman preview layer for the cropped ear/head/eye
    truman_rgb = np.zeros((*X.shape, 3), dtype=float)
    truman_z = np.zeros_like(X, dtype=float)
    truman_any = np.zeros_like(bg_mask, dtype=bool)

    for pid in [
        "EAR_L_MAIN", "EAR_L_FROST_TOP", "EAR_L_FROST_LOW",
        "HEAD_FACE", "CROWN_FROST_L", "CROWN_FROST_R", "BLAZE",
        "EYE_L_IRIS", "EYE_L_CATCH", "MUZZLE", "NOSE",
    ]:
        p = by_id[pid]
        m = contains_xy(p.tile_poly, X, Y)
        if not np.any(m):
            continue
        truman_any |= m
        truman_rgb[m] = hex_to_rgb(ml.PALETTE[p.color_key]["hex"])
        # Quick realistic fur relief preview so background contrasts naturally with sculpted fur
        if p.texture == "poodle_ear_curls":
            fz = 0.60 * np.sin(0.55 * X + 0.7 * np.sin(0.32 * Y)) * np.cos(0.45 * Y)
        elif p.texture == "directional_face_fur":
            fz = 0.35 * np.sin(0.65 * (X - 86.0) * 0.6 + 0.55 * Y)
        elif p.texture in ("muzzle_radial_tufts", "soft_radial_fur"):
            fz = 0.30 * np.sin(0.70 * X) * np.cos(0.65 * Y)
        else:
            fz = 0.15
        truman_z[m] = p.z_tier + fz[m] if isinstance(fz, np.ndarray) else p.z_tier + fz

    # Shade Truman tiles once
    # Smooth Z within each tile slightly for nicer preview
    truman_shaded = np.zeros((*X.shape, 3), dtype=float)
    for pid in [
        "EAR_L_MAIN", "EAR_L_FROST_TOP", "EAR_L_FROST_LOW",
        "HEAD_FACE", "CROWN_FROST_L", "CROWN_FROST_R", "BLAZE",
        "EYE_L_IRIS", "EYE_L_CATCH", "MUZZLE", "NOSE",
    ]:
        p = by_id[pid]
        m = contains_xy(p.tile_poly, X, Y)
        if not np.any(m):
            continue
        col = hex_to_rgb(ml.PALETTE[p.color_key]["hex"])
        z_local = np.where(m, truman_z, p.z_tier)
        sh = shade_heightfield(z_local, dx, col, spec_strength=0.18)
        truman_shaded[m] = sh[m]

    bg_color = hex_to_rgb(ml.PALETTE["gray_blue"]["hex"])
    frame_color = hex_to_rgb("#222429")
    canvas_color = hex_to_rgb("#F5F3EE")

    options = [
        (
            "A",
            "Option A: Flat Matte (PEI Plate)",
            "Printed face-down on textured PEI bed.\nUltra-clean matte backdrop — zero distraction\nfrom Truman's sculpted curly fur.",
        ),
        (
            "B",
            "Option B: Cathedral Water Ripple",
            "Organic sweeping horizontal glass waves\n(~0.5 mm smooth relief). Classic stained-glass\nshimmer under raking room light.",
        ),
        (
            "C",
            "Option C: Hammered Antique Glass",
            "Soft organic pillowed dimples (~10 mm cells,\n~0.5 mm relief). Warm artisanal leaded-glass\nfeel with non-directional sparkle.",
        ),
        (
            "D",
            "Option D: Diagonal Reeded Glass",
            "Crisp architectural stained-glass flutes\n(~5.8 mm pitch at 28°). Clean geometric rhythm\nthat contrasts with Truman's soft curls.",
        ),
    ]

    fig, axes = plt.subplots(2, 2, figsize=(11.5, 11.8), dpi=170, facecolor="#F5F3EE")
    fig.suptitle(
        "Gray-Blue Background Texture Options — Simulated 3D Raking Studio Light",
        fontsize=13.5, fontweight="bold", color="#1D1E22", y=0.975
    )

    for ax, (opt_key, title, subtitle) in zip(axes.flat, options):
        Z_bg = make_bg_heightfield(opt_key, X, Y)
        spec_s = 0.12 if opt_key == "A" else 0.28
        bg_shaded = shade_heightfield(Z_bg, dx, bg_color, spec_strength=spec_s, shininess=26.0)

        img = np.zeros((*X.shape, 3), dtype=float)
        img[:, :] = canvas_color
        img[frame_mask] = frame_color
        img[bg_mask] = bg_shaded[bg_mask]
        img[truman_any] = truman_shaded[truman_any]
        img[hole_mask] = canvas_color

        # Flip vertically because Y increases upward in mm
        ax.imshow(img[::-1, :, :], interpolation="bilinear")
        ax.set_title(title, fontsize=11.0, fontweight="bold", color="#1D1E22", pad=8)
        ax.set_xlabel(subtitle, fontsize=8.8, color="#3A3C42", labelpad=8)
        ax.set_xticks([])
        ax.set_yticks([])
        for sp in ax.spines.values():
            sp.set_edgecolor("#C9C5BA")
            sp.set_linewidth(1.2)

    plt.tight_layout(rect=[0.01, 0.01, 0.99, 0.945], h_pad=2.2, w_pad=1.6)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    plt.savefig(out_path, dpi=170, facecolor="#F5F3EE")
    plt.close()
    print(f"Saved {out_path}")


if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent
    render_options_sheet(root / "preview" / "bg_texture_options.png")
