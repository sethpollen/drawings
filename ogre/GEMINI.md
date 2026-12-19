# Workspace Rules

See `PLAN.md` for the full project roadmap, unit dimensions table, and game-state design.

## Reference Documents (Google Drive)
- **OGRE Reference Folder:** https://drive.google.com/drive/folders/1-_4fv-9iD5pfiqcVNFMKeoA8eF42hf5Z (Folder ID: `1-_4fv-9iD5pfiqcVNFMKeoA8eF42hf5Z`)
- Whenever you need to check official *OGRE* rules, scenarios, combat results tables (CRT), unit stats/references, or quick-start material, inspect this Google Drive folder (via `gdrive readonly ls 1-_4fv-9iD5pfiqcVNFMKeoA8eF42hf5Z` and `gdrive readonly download`) in addition to any local copies in the workspace.

## STL Export & Validation
- Always export STL files in **binary STL** format — never ASCII STL.
- When exporting with OpenSCAD (`openscad`), always pass `--export-format binstl` (e.g., `openscad --export-format binstl -o stl/<name>.stl cad/<name>.scad`).
- When exporting with Python / `trimesh`, use binary STL (`mesh.export(path, file_type="stl")`, never `stl_ascii`).
- Validate every exported STL in `stl/*.stl` with `trimesh` for:
  - Binary STL format (`file_size == 84 + 50 * triangle_count`)
  - Watertight manifold geometry (`is_watertight == True`)
  - Single shell (`shells == 1`)
  - Bed contact at `z = 0` and exact millimeter dimensions

## CAD, Scale & FDM Conventions
- **Source & shared constants:** Author parametric OpenSCAD models in `cad/*.scad`, referencing shared terrain/scale constants in `cad/dimensions.scad`. Save inspection renders in `renders/*.png`.
- **Heroscape scale:** Fit every miniature cleanly inside a **44.45 mm** (1.75") flat-to-flat Heroscape hex (`38.65 mm` raised plateau, `5.8 mm` inter-hex trough) with perimeter clearance for ridge tokens.
- **PLA FDM printability:** Target a **0.4 mm nozzle** (`0.20 mm` standard layer height; `0.12–0.16 mm` optional for the OGRE). Keep silhouettes chunky and durable (walls/barrels ≥ 2.0–2.4 mm, no fragile micro-parts).
- **Baseless & facing:** Units stand directly on `z = 0` with no explicit base (paired with plain stackable status disks) and must have an unmistakable front direction for moved/fired tracking. Shallow overhangs / tree supports are acceptable when they improve silhouettes, while keeping supports minimal.
