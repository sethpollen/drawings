#!/usr/bin/env python3
"""
Render a 4-option 3D raking-light comparison sheet for Truman's Gray-Blue background tile,
featuring Truman's Rev 3 all-black sculpted curly-fur relief right next to each background!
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
    light_dir: np.ndarray = np.array([-0.50, 0.58, 0.64]),
    spec_strength: float = 0.24,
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

    z_smooth = gaussian_filter(Z, sigma=6.0)
    ao = np.clip(1.0 + 0.55 * (Z - z_smooth), 0.76, 1.08)

    ambient = 0.34
    diffuse = 0.72 * ndotl
    spec = spec_strength * (ndoth ** shininess)

    rgb = base_rgb[None, None, :] * ((ambient + diffuse) * ao)[:, :, None] + spec[:, :, None]
    return np.clip(rgb, 0.0, 1.0)


def make_bg_heightfield(option: str, X: np.ndarray, Y: np.ndarray) -> np.ndarray:
    if option == "A":
        rng = np.random.default_rng(42)
        noise = rng.normal(0.0, 0.022, size=X.shape)
        return gaussian_filter(noise, sigma=0.7)

    elif option == "B":
        phase = 0.48 * Y + 1.35 * np.sin(0.048 * X + 0.022 * Y) + 0.55 * np.cos(0.085 * X - 0.03 * Y)
        z = 0.24 * np.sin(phase) + 0.09 * np.sin(2.0 * phase + 0.7) + 0.07 * np.sin(0.11 * X + 0.06 * Y)
        return z

    elif option == "C":
        rng = np.random.default_rng(108)
        xmin, xmax = float(X.min()) - 15.0, float(X.max()) + 15.0
        ymin, ymax = float(Y.min()) - 15.0, float(Y.max()) + 15.0
        pitch = 10.5
        gx = np.arange(xmin, xmax, pitch)
        gy = np.arange(ymin, ymax, pitch)
        pts = []
        for row, yv in enumerate(gy):
            for xv in gx:
                jx = xv + (pitch * 0.5 if row % 2 else 0.0) + rng.uniform(-0.34 * pitch, 0.34 * pitch)
                jy = yv + rng.uniform(-0.34 * pitch, 0.34 * pitch)
                pts.append((jx, jy))
        pts = np.asarray(pts)
        tree = cKDTree(pts)
        q = np.column_stack([X.ravel(), Y.ravel()])
        dists, _ = tree.query(q, k=2)
        d1 = dists[:, 0].reshape(X.shape)
        d2 = dists[:, 1].reshape(X.shape)
        ridge = np.clip((d2 - d1) / (0.42 * pitch), 0.0, 1.0)
        z = 0.48 * (1.0 - np.sqrt(ridge))
        return gaussian_filter(z, sigma=2.2)

    elif option == "D":
        ang = np.deg2rad(28.0)
        u = X * np.cos(ang) + Y * np.sin(ang)
        period = 5.8
        frac = (u % period) / period
        s = np.clip(1.0 - (2.0 * frac - 1.0) ** 2, 0.0, 1.0)
        z = 0.44 * np.sqrt(s)
        return gaussian_filter(z, sigma=0.8)

    raise ValueError(option)


def render_options_sheet(out_path: Path):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    frame_rect, pieces, _ = ml.compute_mosaic_geometry()
    by_id = {p.piece_id: p for p in pieces}

    # Upper-left portrait crop showing frame rim, hanging hole, background,
    # AND Truman's sculpted all-black curly ear, grizzled brow, warm-brown eye & white muzzle!
    x0, x1 = 0.0, 96.0
    y0, y1 = 92.0, 203.2
    dx = 0.25
    xs = np.arange(x0, x1, dx)
    ys = np.arange(y0, y1, dx)
    X, Y = np.meshgrid(xs, ys)

    bg_mask = contains_xy(by_id["BG_MAIN"].tile_poly, X, Y)
    frame_mask = contains_xy(frame_rect, X, Y)
    hole_mask = ((X - ml.HANG_HOLE_X_MM) ** 2 + (Y - ml.HANG_HOLE_Y_MM) ** 2) <= (ml.HANG_HOLE_DIAMETER_MM / 2.0) ** 2

    def hex_to_rgb(h: str) -> np.ndarray:
        h = h.lstrip("#")
        return np.array([int(h[i:i+2], 16) / 255.0 for i in (0, 2, 4)], dtype=float)

    truman_shaded = np.zeros((*X.shape, 3), dtype=float)
    truman_any = np.zeros_like(bg_mask, dtype=bool)
    nose_cx, nose_cy = ml.px_to_mm([(346, 394)])[0]

    for pid in ["EAR_L", "HEAD_FACE", "BLAZE", "EYE_L_IRIS", "EYE_L_CATCH", "MUZZLE", "NOSE"]:
        p = by_id[pid]
        m = contains_xy(p.tile_poly, X, Y)
        if not np.any(m):
            continue
        truman_any |= m
        base_hex = "#23252B" if p.color_key == "black" else ml.PALETTE[p.color_key]["hex"]
        col = hex_to_rgb(base_hex)

        if p.texture == "poodle_ear_curls":
            # Organic sculpted curly-fur waves that catch raking light (natural grizzled sheen!)
            u = 0.52 * X + 0.30 * Y + 1.4 * np.sin(0.18 * Y - 0.12 * X)
            v = -0.30 * X + 0.52 * Y + 1.2 * np.cos(0.22 * X + 0.15 * Y)
            fz = 0.55 * np.sin(u) * np.cos(0.75 * v) + 0.25 * np.sin(1.4 * u - 0.8 * v)
            spec_s = 0.30
        elif p.texture == "directional_face_fur":
            # Finer grizzled directional fur sweeping out from nose/brow
            ang = np.arctan2(Y - (nose_cy + 32.0), X - nose_cx)
            rad = np.hypot(X - nose_cx, Y - (nose_cy + 32.0))
            fz = 0.32 * np.sin(ang * 14.0 + 0.28 * rad) + 0.18 * np.sin(0.55 * rad + 2.0 * np.sin(ang * 5.0))
            spec_s = 0.28
        elif p.texture in ("muzzle_radial_tufts", "soft_radial_fur"):
            ang = np.arctan2(Y - nose_cy, X - nose_cx)
            rad = np.hypot(X - nose_cx, Y - nose_cy)
            fz = 0.14 * np.sin(ang * 18.0 + 0.12 * rad) + 0.45 * np.exp(-((rad - 12.0) / 14.0) ** 2)
            spec_s = 0.14
        elif p.texture == "leather_pebble_nose":
            rad = np.hypot(X - nose_cx, (Y - nose_cy) * 1.3)
            fz = 0.9 * np.clip(1.0 - (rad / 12.0) ** 2, 0.0, 1.0)
            spec_s = 0.35
        else:
            fz = np.zeros_like(X)
            spec_s = 0.22

        z_local = np.where(m, p.z_tier + fz, p.z_tier)
        sh = shade_heightfield(z_local, dx, col, spec_strength=spec_s, shininess=24.0)
        truman_shaded[m] = sh[m]

    bg_color = hex_to_rgb(ml.PALETTE["gray_blue"]["hex"])
    frame_color = hex_to_rgb("#1B1C20")
    canvas_color = hex_to_rgb("#F5F3EE")

    options = [
        (
            "A",
            "Option A: Flat Matte (PEI Plate)",
            "Printed face-down on textured PEI bed.\nUltra-clean matte backdrop — puts 100% focus\non Truman's sculpted black & white fur.",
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
        "Gray-Blue Background Texture Options — With Sculpted All-Black Fur Relief",
        fontsize=13.2, fontweight="bold", color="#1D1E22", y=0.975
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
